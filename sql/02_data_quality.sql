-- 02_data_quality.sql
-- One-row data quality summary. Every "bad_*" / "dup_*" column should be 0.

SELECT
    COUNT(*)                                                     AS n_rows,
    COUNT(DISTINCT user_id)                                      AS n_distinct_users,
    COUNT(*) - COUNT(DISTINCT user_id)                           AS dup_user_rows,
    SUM(CASE WHEN user_id IS NULL OR test_group IS NULL OR converted IS NULL
               OR total_ads IS NULL OR most_ads_day IS NULL OR most_ads_hour IS NULL
             THEN 1 ELSE 0 END)                                  AS bad_null_rows,
    SUM(CASE WHEN test_group NOT IN ('ad', 'psa') THEN 1 ELSE 0 END)   AS bad_group_label,
    SUM(CASE WHEN converted NOT IN (0, 1) THEN 1 ELSE 0 END)           AS bad_converted_value,
    SUM(CASE WHEN total_ads < 1 THEN 1 ELSE 0 END)                     AS bad_total_ads,
    SUM(CASE WHEN most_ads_hour NOT BETWEEN 0 AND 23 THEN 1 ELSE 0 END) AS bad_hour,
    SUM(CASE WHEN most_ads_day NOT IN ('Monday','Tuesday','Wednesday','Thursday',
                                       'Friday','Saturday','Sunday')
             THEN 1 ELSE 0 END)                                  AS bad_day,
    MIN(total_ads)                                               AS min_total_ads,
    MAX(total_ads)                                               AS max_total_ads
FROM ab_users;
