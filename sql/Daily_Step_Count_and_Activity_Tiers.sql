WITH RECURSIVE
  date_bounds(min_date, max_date) AS (
    SELECT 
      MIN(SUBSTR(REPLACE(startDate, '"', ''), 1, 10)),
      MAX(SUBSTR(REPLACE(startDate, '"', ''), 1, 10))
    FROM AppleHealthData
    WHERE type LIKE '%StepCount%'
  ),
  all_dates(cal_date) AS (
    SELECT min_date FROM date_bounds
    UNION ALL
    SELECT DATE(cal_date, '+1 day')
    FROM all_dates, date_bounds
    WHERE cal_date < max_date
  ),
  daily_steps AS (
    SELECT 
      SUBSTR(REPLACE(startDate, '"', ''), 1, 10) AS cal_date,
      CAST(ROUND(SUM(CAST(REPLACE(value, '"', '') AS REAL))) AS INTEGER) AS total_steps
    FROM AppleHealthData
    WHERE type LIKE '%StepCount%'
    GROUP BY cal_date
  )
SELECT 
    a.cal_date,
    STRFTIME('%Y', a.cal_date) AS year,
    STRFTIME('%m', a.cal_date) AS month,
    CASE CAST(STRFTIME('%w', a.cal_date) AS INTEGER)
        WHEN 0 THEN 'Sunday'
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
    END AS day_of_week,
    COALESCE(d.total_steps, 0) AS total_steps,
    CASE 
        WHEN COALESCE(d.total_steps, 0) >= 15000 THEN 'Trek / High Output (15k+)'
        WHEN COALESCE(d.total_steps, 0) >= 10000 THEN 'Active Goal (10k-15k)'
        WHEN COALESCE(d.total_steps, 0) >= 5000 THEN 'Moderate (5k-10k)'
        WHEN COALESCE(d.total_steps, 0) > 0 THEN 'Light (<5k)'
        ELSE 'No Data / Zero (0)'
    END AS activity_tier
FROM all_dates a
LEFT JOIN daily_steps d ON a.cal_date = d.cal_date
ORDER BY a.cal_date ASC;