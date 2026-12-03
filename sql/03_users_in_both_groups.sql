-- 03_users_in_both_groups.sql
-- Contamination check: a user should be assigned to exactly ONE group.
-- If anyone appears in both, they saw both versions and must be investigated/excluded.

SELECT COUNT(*) AS users_in_both_groups
FROM (
    SELECT user_id
    FROM ab_users
    GROUP BY user_id
    HAVING COUNT(DISTINCT test_group) > 1
) AS t;
