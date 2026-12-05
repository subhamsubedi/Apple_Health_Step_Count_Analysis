SELECT 
    SUBSTR(REPLACE(startDate, '"', ''), 1, 10) AS calendar_date,
    CAST(ROUND(SUM(CAST(REPLACE(value, '"', '') AS REAL))) AS INTEGER) AS total_steps
FROM AppleHealthData
WHERE type LIKE '%StepCount%'
GROUP BY calendar_date
ORDER BY total_steps DESC
LIMIT 10;