WITH RECURSIVE calendar(day) AS (
    SELECT '2024-05-14'
    UNION ALL
    SELECT date(day, '+1 day')
    FROM calendar
    WHERE day < '2026-11-15'
),
steps AS (
    SELECT DISTINCT
        SUBSTR(REPLACE(TRIM(startDate), '"', ''), 1, 10) AS day
    FROM AppleHealthData
    WHERE type LIKE '%StepCount%'
)
SELECT c.day AS missing_step_date
FROM calendar c
WHERE NOT EXISTS (
    SELECT 1
    FROM steps s
    WHERE s.day = c.day
)
ORDER BY c.day;