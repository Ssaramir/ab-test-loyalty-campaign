-- 07_day_distribution_by_group.sql
-- Balance check: if assignment was random and delivery was the same for both groups,
-- the weekday mix should look the same in ad and psa. Feeds a chi-square test in Python.

SELECT
    most_ads_day,
    SUM(CASE WHEN test_group = 'ad'  THEN 1 ELSE 0 END) AS ad_users,
    SUM(CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END) AS psa_users
FROM ab_users
GROUP BY most_ads_day
ORDER BY most_ads_day;
