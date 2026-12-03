# One-page Power BI report (optional)

The notebook exports four small tables to `reports/powerbi/`. Build one page from them in about 30–45 minutes.

## Load
**Get Data → Text/CSV**, then load all four files:
- `group_summary.csv`: users, conversions and conversion rate per group
- `test_results.csv`: rates, absolute and relative lift, with 95% CIs
- `segment_by_day.csv`: weekday segments with Holm-corrected p-values
- `segment_by_exposure.csv`: exposure-bucket segments

## Page layout
1. **Title:** "Campaign A/B Test: Ad vs PSA"
2. **KPI cards** (from `test_results`): Ad conversion, PSA conversion, absolute lift (pp), relative lift (%).
   Put the CI underneath each card as text, e.g. "95% CI +0.60 to +0.94 pp".
3. **Clustered bar chart:** conversion rate by group (`group_summary`).
4. **Clustered column chart:** `ad_rate_pct` and `psa_rate_pct` by `exposure_bucket`. Sort by bucket order, not alphabetically.
5. **Table:** weekday segments showing `abs_lift_pp`, `ci_low_pp`, `ci_high_pp`, `p_holm` and `significant_after_holm`.
   Use conditional formatting on the significance flag.
6. **Text box:** the three-line recommendation from the README.

Use blue for Ad and orange for PSA, the same as the notebook charts.

## Useful DAX (if asked to show DAX)
```DAX
Conversion Rate = DIVIDE(SUM(group_summary[conversions]), SUM(group_summary[users]))

Abs Lift pp =
VAR ad  = CALCULATE([Conversion Rate], group_summary[test_group] = "ad")
VAR psa = CALCULATE([Conversion Rate], group_summary[test_group] = "psa")
RETURN (ad - psa) * 100
```

Export a screenshot to `reports/figures/powerbi_page.png` and add it to the README.
