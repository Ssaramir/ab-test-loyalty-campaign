-- 06_conversion_by_exposure.sql
-- Segment: exposure level (how many impressions the user saw).
-- Buckets roughly follow the quartiles / tail of total_ads (p25=4, p50=13, p75=27, p90=57).
--
-- CAUTION: total_ads is measured AFTER assignment and reflects how engaged a user is.
-- Comparing ad vs psa WITHIN a bucket is a reasonable exploratory look (both groups had
-- near-identical exposure distributions). Comparing ACROSS buckets ("more ads -> more sales")
-- is confounded: heavy browsers buy more regardless of what they were shown.

WITH bucketed AS (
    SELECT
        *,
        CASE
            WHEN total_ads < 10  THEN 1
            WHEN total_ads < 20  THEN 2
            WHEN total_ads < 50  THEN 3
            WHEN total_ads < 100 THEN 4
            ELSE 5
        END AS bucket_order
    FROM ab_users
)
SELECT
    bucket_order,
    CASE bucket_order WHEN 1 THEN '1-9' WHEN 2 THEN '10-19' WHEN 3 THEN '20-49'
                      WHEN 4 THEN '50-99' ELSE '100+' END                AS exposure_bucket,
    SUM(CASE WHEN test_group = 'ad'  THEN 1 ELSE 0 END)                  AS ad_users,
    SUM(CASE WHEN test_group = 'ad'  THEN converted ELSE 0 END)          AS ad_conversions,
    SUM(CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END)                  AS psa_users,
    SUM(CASE WHEN test_group = 'psa' THEN converted ELSE 0 END)          AS psa_conversions,
    ROUND(AVG(CASE WHEN test_group = 'ad'  THEN converted END) * 100, 2) AS ad_rate_pct,
    ROUND(AVG(CASE WHEN test_group = 'psa' THEN converted END) * 100, 2) AS psa_rate_pct
FROM bucketed
GROUP BY bucket_order
ORDER BY bucket_order;
