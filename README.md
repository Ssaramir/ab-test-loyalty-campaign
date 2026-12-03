# Did the Campaign Ad Make People Buy More? An A/B Test Analysis

This project analyzes an A/B test from an online ad campaign with 588,101 customers to answer one question: did the
campaign ad make customers more likely to buy? The analysis is framed the way a retailer would evaluate a
loyalty-program offer.

Data: [Kaggle – Marketing A/B Testing](https://www.kaggle.com/datasets/faviovaz/marketing-ab-testing). This is ad
campaign data, not grocery data, so I use it as a stand-in for a loyalty campaign.

![Conversion by group](reports/figures/conversion_by_group.png)

## The question

Does showing customers the campaign ad make them more likely to buy, by enough to make the campaign worth running?

## How the test worked

- Customers were randomly split into two groups. About 96% saw the campaign ad. The other 4% saw a neutral public
  service announcement (PSA) instead, so they act as the comparison group.
- Because the split was random, the two groups are alike in every way except the ad. Any difference in buying can be
  credited to the ad.
- I measured the share of customers in each group who made a purchase (the conversion rate).

## The short answer

Yes. Customers who saw the ad bought more often.

| Group | Customers | Bought | Conversion rate |
|---|---|---|---|
| Saw the ad | 564,577 | 14,423 | 2.55% |
| Saw the PSA | 23,524 | 420 | 1.79% |

- That's a difference of 0.77 percentage points, or about 43% more purchases.
- In plain terms, the ad brought in about 8 extra purchases for every 1,000 customers who saw it. The realistic range
  is 6 to 9.
- The chance that a difference this big happened by luck alone is extremely small (p < 0.001).

## What I checked before trusting the result

- **Clean data:** no duplicate customers, missing values or impossible values.
- **No mix-ups:** no customer was in both groups.
- **The split matched the plan:** the groups came out at 96% / 4%, which suggests no customers were lost
  through a tracking problem.
- **Fair groups:** both groups were shown about the same number of messages on average (about 25), so neither group
  got special treatment.

## One thing to be careful about

![Conversion by exposure](reports/figures/conversion_by_exposure.png)

Customers who saw more ads bought much more often. But the same thing happened in the PSA group, even though those
customers never saw the offer. That tells us the most active shoppers simply browse more and buy more anyway. So
"more ads cause more sales" isn't a safe conclusion from this data.

The ad's extra effect does seem strongest among customers who saw it 20 or more times. That's worth testing properly
before changing how often customers see the campaign.

## Recommendation

Roll out the campaign, keep a small comparison group, and test how often to show it.

1. **Roll it out.** The campaign is worth running as long as reaching 1,000 customers costs less than the profit from
   about 6 purchases. That figure uses the cautious end of the range.
2. **Keep about 5% of customers as a comparison group,** so we can keep measuring whether the campaign is still working.
3. **Run a follow-up test on frequency** (for example, showing the ad 10 times vs 30 times) before deciding how often
   to show it.
4. **Track unsubscribes and complaints** alongside sales, so the campaign doesn't annoy loyal customers.

## Limitations

- The dataset has no cost, revenue or unsubscribe data, so I can't say whether the campaign was profitable. I can
  only give the break-even rule above.
- There are no dates, so I can't check whether the effect faded over time once the ad stopped being new.
- The planned 96/4 split isn't documented, so I assumed it.

---

## Technical details

For readers who want the full method. Everything is in the notebook.

- **Hypotheses:** H₀: the ad has no effect on conversion. H₁: it does (two-sided test, α = 0.05).
- **Test planning:** with a 96/4 split and an assumed 2% baseline, the test could reliably detect a lift of about 13%
  or more (80% power). A 50/50 split with the same number of customers could have detected about 5%.
- **Main test:** two-proportion z-test (z = 7.37, p ≈ 1.7 × 10⁻¹³). The 95% confidence interval for the difference
  is +0.60 to +0.94 percentage points.
- **Sample ratio mismatch check:** chi-square test against the planned 96/4 split.
- **Segments:** results by weekday and by number of ads seen, with Holm correction for testing many groups at once.
  These are treated as exploratory, because both were recorded after customers were assigned to groups.
- **Common pitfalls:** a simulation shows that checking results 20 times and stopping early raises false alarms from
  about 5% to about 25%.

### What's in this repository

```
├── sql/                         # SQL queries (DuckDB): loading, data checks, group and segment results
├── src/ab_utils.py              # helper functions for the statistics
├── notebooks/ab_test_analysis.ipynb   # the full analysis, with outputs
├── reports/figures/             # the charts above
├── reports/powerbi/             # summary tables for a Power BI page
├── docs/powerbi_guide.md        # how to build the Power BI page
└── data/                        # put marketing_AB.csv here (not included)
```

### How to run it

```bash
pip install -r requirements.txt
# Download marketing_AB.csv from Kaggle into the data/ folder
jupyter notebook notebooks/ab_test_analysis.ipynb
```

**Tools:** Python (pandas, SciPy, statsmodels, matplotlib), SQL (DuckDB), Jupyter.