WITH RECURSIVE
  date_bounds(min_date, max_date) AS (
    SELECT 
      DATE(MIN(SUBSTR(REPLACE(startDate, '"', ''), 1, 10)), '-6 days', 'weekday 1'),
      MAX(SUBSTR(REPLACE(startDate, '"', ''), 1, 10))
    FROM AppleHealthData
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
      SUM(CAST(REPLACE(value, '"', '') AS REAL)) AS steps
    FROM AppleHealthData 
    WHERE type LIKE '%StepCount%' 
    GROUP BY cal_date
  ),
  daily_distance AS (
    SELECT 
      SUBSTR(REPLACE(startDate, '"', ''), 1, 10) AS cal_date,
      SUM(CAST(REPLACE(value, '"', '') AS REAL)) AS miles
    FROM AppleHealthData 
    WHERE type LIKE '%DistanceWalkingRunning%' 
    GROUP BY cal_date
  ),
 raw_weekly_summary AS (
SELECT 
    DATE(a.cal_date,'-6 days', 'weekday 1') AS raw_group_date,
    DATE(a.cal_date,'-6 days', 'weekday 1') AS week_start_date,
    'Monday' AS start_day_of_week,
	DATE(a.cal_date,'-6 days', 'weekday 1', '+6 days') AS week_end_date,
	'Sunday' AS end_day_of_week,
    -- Total steps for the week
    CAST(ROUND(SUM(COALESCE(s.steps, 0)), 0) AS INTEGER) AS total_steps,
    -- Total distance for the week in miles and kilometers
    ROUND(SUM(COALESCE(d.miles, 0)), 2) AS total_miles,
    ROUND(SUM(COALESCE(d.miles, 0) * 1.60934), 2) AS total_km,
    -- Count only the days in the week where you had > 0 steps
    SUM(CASE WHEN COALESCE(s.steps, 0) > 0 THEN 1 ELSE 0 END) AS active_days_count,
    -- Average daily distance calculated strictly across active days (zero-step days ignored)
    ROUND(
        SUM(CASE WHEN COALESCE(s.steps, 0) > 0 THEN COALESCE(d.miles, 0) ELSE 0 END) / 
        NULLIF(SUM(CASE WHEN COALESCE(s.steps, 0) > 0 THEN 1 ELSE 0 END), 0)
    , 2) AS avg_miles_per_active_day
FROM all_dates a
LEFT JOIN daily_steps s ON a.cal_date = s.cal_date
LEFT JOIN daily_distance d ON a.cal_date = d.cal_date
GROUP BY raw_group_date
)
SELECT
	-- Generates 'week 01', 'week 02', and so on, resetting every year based on the week start date
	strftime('%G-W%V', week_start_date) AS year_week,
	week_start_date,
	start_day_of_week,
	week_end_date,
	end_day_of_week,
    total_steps,
	total_miles,
	total_km,
	active_days_count,
	avg_miles_per_active_day
	FROM raw_weekly_summary
	ORDER BY week_start_date ASC;