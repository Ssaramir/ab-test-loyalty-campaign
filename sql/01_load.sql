-- 01_load.sql
-- Load the raw CSV into a clean, typed DuckDB table.
-- Run from the repo root (path is relative).
--
-- normalize_names=true turns the original Kaggle headers ("user id", "test group", ...)
-- into snake_case, so this works with both the Kaggle file and mirrored copies.
-- CAST(converted AS INTEGER) works whether `converted` is stored as True/False or 1/0.

CREATE OR REPLACE TABLE ab_users AS
SELECT
    CAST(user_id AS BIGINT)        AS user_id,
    LOWER(TRIM(test_group))        AS test_group,     -- 'ad' (treatment) or 'psa' (control)
    CAST(converted AS INTEGER)     AS converted,      -- 1 = purchased, 0 = did not
    CAST(total_ads AS INTEGER)     AS total_ads,      -- number of ads/PSAs the user saw
    TRIM(most_ads_day)             AS most_ads_day,   -- weekday with the most impressions
    CAST(most_ads_hour AS INTEGER) AS most_ads_hour   -- hour (0-23) with the most impressions
FROM read_csv_auto('data/marketing_AB.csv', normalize_names = true);
