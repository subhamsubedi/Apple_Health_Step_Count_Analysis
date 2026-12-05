SELECT 
    activity_tier,
    COUNT(*) AS number_of_days
FROM (
    SELECT 
        SUBSTR(REPLACE(startDate, '"', ''), 1, 10) AS cal_date,
        SUM(CAST(REPLACE(value, '"', '') AS REAL)) AS daily_steps,
        CASE 
            WHEN SUM(CAST(REPLACE(value, '"', '') AS REAL)) >= 10000 THEN 'High Activity (10k+)'
            WHEN SUM(CAST(REPLACE(value, '"', '') AS REAL)) >= 5000 THEN 'Moderate Activity (5k-10k)'
            ELSE 'Light Activity (<5k)'
        END AS activity_tier
    FROM AppleHealthData
    WHERE type LIKE '%StepCount%'
    GROUP BY cal_date
)
GROUP BY activity_tier
ORDER BY number_of_days DESC;