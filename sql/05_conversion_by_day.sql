-- 05_conversion_by_day.sql
-- Segment: weekday on which the user saw the most impressions.
-- EXPLORATORY ONLY: this is recorded after assignment, and there are 7 segments,
-- so the Python side applies a multiple-comparison correction.
-- Pivoted so each weekday is one row with treatment and control side by side.

SELECT
    most_ads_day,
    CASE most_ads_day WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2 WHEN 'Wednesday' THEN 3
                      WHEN 'Thursday' THEN 4 WHEN 'Friday' THEN 5 WHEN 'Saturday' THEN 6
                      ELSE 7 END                                         AS day_order,
    SUM(CASE WHEN test_group = 'ad'  THEN 1 ELSE 0 END)                  AS ad_users,
    SUM(CASE WHEN test_group = 'ad'  THEN converted ELSE 0 END)          AS ad_conversions,
    SUM(CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END)                  AS psa_users,
    SUM(CASE WHEN test_group = 'psa' THEN converted ELSE 0 END)          AS psa_conversions,
    ROUND(AVG(CASE WHEN test_group = 'ad'  THEN converted END) * 100, 2) AS ad_rate_pct,
    ROUND(AVG(CASE WHEN test_group = 'psa' THEN converted END) * 100, 2) AS psa_rate_pct
FROM ab_users
GROUP BY most_ads_day
ORDER BY day_order;
