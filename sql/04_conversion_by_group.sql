-- 04_conversion_by_group.sql
-- Primary metric (intent-to-treat): conversions / ALL users assigned to the group.
-- Also used for the sample ratio mismatch (SRM) check via share_of_users.

SELECT
    test_group,
    COUNT(*)                                        AS users,
    SUM(converted)                                  AS conversions,
    ROUND(AVG(converted) * 100, 3)                  AS conversion_rate_pct,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS share_of_users_pct,
    ROUND(AVG(total_ads), 2)                        AS avg_impressions
FROM ab_users
GROUP BY test_group
ORDER BY test_group;
