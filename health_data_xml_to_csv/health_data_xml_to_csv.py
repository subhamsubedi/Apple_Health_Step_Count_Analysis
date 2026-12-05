import csv
import xml.etree.ElementTree as ET

INPUT_FILE = "../data/apple_health_export/export.xml"
OUTPUT_FILE = "../AppleHealthData.csv"
COLUMNS = ["type", "sourceName", "unit", "startDate", "endDate", "value"]

count = 0

with open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as csvfile:
    writer = csv.writer(csvfile)
    writer.writerow(COLUMNS)

    context = ET.iterparse(INPUT_FILE, events=("end",))
    for _, elem in context:
        if elem.tag == "Record":
            writer.writerow([
                elem.attrib.get("type", ""),
                elem.attrib.get("sourceName", ""),
                elem.attrib.get("unit", ""),
                elem.attrib.get("startDate", ""),
                elem.attrib.get("endDate", ""),
                elem.attrib.get("value", ""),
            ])
            count += 1
            elem.clear()

print(f"Done. Exported {count} records to {OUTPUT_FILE}.")