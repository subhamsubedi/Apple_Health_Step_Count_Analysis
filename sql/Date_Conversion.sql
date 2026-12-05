SELECT
    startDate,
    REPLACE(TRIM(startDate), '"', '') AS cleaned_date,
    SUBSTR(REPLACE(TRIM(startDate), '"', ''), 1, 10) AS extracted_date,
    date(SUBSTR(REPLACE(TRIM(startDate), '"', ''), 1, 10)) AS converted_date
FROM AppleHealthData;