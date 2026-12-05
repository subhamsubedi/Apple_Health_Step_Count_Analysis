SELECT 
    SUBSTR(REPLACE(startDate, '"', ''), 12, 2) AS hour_of_day,
    SUM(CAST(REPLACE(value, '"', '') AS REAL)) AS total_steps
FROM AppleHealthData
WHERE type LIKE '%StepCount%'
GROUP BY hour_of_day
ORDER BY hour_of_day ASC;