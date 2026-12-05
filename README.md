# Apple Health Walking Analysis

## Project Overview
This project analyses walking activity and daily step counts using Apple Health Data.

It uses SQL for data extraction and transformation and R for data analysis and visualization.

## Tools and Technologies

- SQL
- R
- RStudio

## R Packages

- ggplot2 - Data Visualization
- dplyr - Data manipulation and transformation
- lubridate - Date and time manipulation
- ggrepel - Improved text label positioning in visualizations
- scales - Number formatting and axis scaling

## Project Structure

```
Apple_Health_Walking_Analysis/
├── health_data_xml_to_csv/
│   └── health_data_xml_to_csv.py
├── R/
│   ├── Daily_Step_Count_Distribution_by_Week.R
│   └── Daily_Step_Count_Line_Graph.R
├── sql/
│   ├── Aggregated_Hourly_Step_Count.sql
│   ├── Daily_Step_Count_and_Activity_Tiers.sql
│   ├── Date_Conversion.sql
│   ├── Missing_Step_Count_Dates.sql
│   ├── Number_of_Days_by_Daily_Activity_Tier.sql
│   ├── Top10_Most_Walked_Days.sql
│   └── Weekly_Steps_and_Distance_Summary.sql
├── sql_outputs/
│   ├── Aggregated_Hourly_Step_Count.csv
│   ├── Daily_Step_Count_and_Activity_Tiers.csv
│   ├── Missing_Step_Count_Dates.csv
│   ├── Number_of_Days_by_Daily_Activity_Tier.csv
│   ├── Top10_Most_Walked_Days.csv
│   └── Weekly_Steps_and_Distance_Summary.csv
├── visualizations/
│   ├── Daily_Step_Count_Distribution_by_Week.svg
│   ├── Daily_Step_Count_Distribution_by_Week_Refined.png
│   ├── Daily_Step_Count_Line_Graph.svg
│   └── Daily_Step_Count_Line_Graph_Refined.png
├── .gitignore
├── Apple_Health_Walking_Analysis.Rproj
├── Dummy_AppleHealthData.csv
└── README.md
```

## Visualizations

The visualizations/ folder contains two visualizations: a daily step count line graph and a weekly distribution of daily step counts, along with their refined versions created in Adobe Illustrator.

## How to Run

1. **Export from Apple Health:** On your iPhone, open the Apple Health app, tap your profile icon in the top right corner, scroll to the bottom, and tap **Export All Health Data**.
2. **Unzip the exported file:** Extract the downloaded '.zip' file to get the 'apple_health_export' folder containing 'export.xml' and 'export_cda.xml' (step count history is stored in 'export.xml').
3. **Convert 'export.xml'to CSV:** Run health_data_xml_to_csv.py (located inside 'health_data_xml_to_csv/') to generate "AppleHealthData.csv" in the "Apple_Health_Walking_Analysis" project root, replacing the dummy placeholder "Dummy_AppleHealthData.csv".
4. **Import into SQLite:** Download and open **DB Browser for SQLite** (or any other SQL tool). Create a database and go to File > Import > Table from CSV file and load 'AppleHealthData.csv'.
5. **Run the SQL queries:** Execute the '.sql' scripts in 'sql/' against the 'AppleHealthData.csv' table in your database.
6. **Export query outputs:** Export the resulting summary tables as CSV files into 'sql_outputs/'.
7. **Open the R Project:** Launch 'Apple_Health_Walking_Analysis.Rproj' in RStudio so the working directory is set to the project root.
8. **Open and Run the R Scripts:** In the bottom right **Files** panel, open the "R/" folder. Open 'Daily_Step_Count_Line_Graph.R' and 'Daily_Step_Count_Distribution_by_Week.R'. Install any required packages listed at the top of the scripts, and run each script.
9. **View the Outputs:** Check 'visualizations/' for the generated charts.

## Data Source

Apple Health data (May 2024 to Nov 2026)