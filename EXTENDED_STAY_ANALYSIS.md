# Extended Minimum-Stay Analysis

**Group:** TheOutliers – Group 4  
**Contributor:** Julianna Villa-Real

## 1. Research Question and Motivation

How do quoted nightly prices differ between Airbnb listings requiring 7–29 nights and those requiring 30 or more nights in Taipei?

In our original Milestone 4 analysis, we grouped all listings requiring at least seven nights into one category. However, listings intended for shorter extended stays may have different pricing patterns from those intended for monthly stays.

To explore this further, I separated the original 7+ nights category into two groups: 7–29 nights and 30+ nights. This allows us to examine whether the lower nightly prices observed in our original analysis are more pronounced among listings with monthly minimum-stay requirements.

## 2. Data and Methodology

This analysis uses the same processed Taipei Airbnb dataset and filtering criteria as our original Milestone 4 analysis. The final sample contains 5,867 listings.

The listings were divided into four minimum-stay groups:

| Minimum-stay requirement | Number of listings |
|---|---:|
| 1–2 nights | 3,055 |
| 3–6 nights | 1,128 |
| 7–29 nights | 678 |
| 30+ nights | 1,006 |
| **Total** | **5,867** |

The outcome variable is the natural logarithm of the quoted nightly price in TWD. I estimated two regression models:

- An unadjusted model using only the minimum-stay groups.
- An adjusted model controlling for room type, district, guest capacity, and quote month.

The 1–2 nights group was used as the reference category. The regression coefficients were converted into percentage differences, and 95% percentile bootstrap confidence intervals were calculated using 2,000 repetitions.

## 3. Main Results

| Model | Comparison | Difference (%) | 95% CI (%) |
|---|---|---:|---|
| Unadjusted | 3–6 vs. 1–2 nights | -3.44 | [-7.52, 1.01] |
| Unadjusted | 7–29 vs. 1–2 nights | -27.4 | [-31.4, -23.4] |
| Unadjusted | 30+ vs. 1–2 nights | -58.5 | [-60.8, -56.1] |
| Adjusted | 3–6 vs. 1–2 nights | 3.51 | [-0.03, 7.09] |
| Adjusted | 7–29 vs. 1–2 nights | -18.4 | [-22.0, -14.5] |
| Adjusted | 30+ vs. 1–2 nights | -39.6 | [-42.6, -36.5] |
| Adjusted | 30+ vs. 7–29 nights | -26.0 | [-30.1, -21.9] |

*Unit of observation: individual Airbnb listing. Sample size: 5,867 listings for both models. Estimates represent percentage differences in geometric mean quoted nightly prices.*

After controlling for property characteristics and quote month, listings requiring 7–29 nights had approximately 18.4% lower quoted nightly prices than listings requiring 1–2 nights. Meanwhile, listings requiring 30 or more nights had approximately 39.6% lower prices.

The direct comparison also shows that the 30+ nights group had approximately 26.0% lower quoted nightly prices than the 7–29 nights group. The confidence interval ranges from -30.1% to -21.9%.

These results suggest that combining all listings requiring at least seven nights into one category may hide important differences in pricing. This could be useful for travelers planning longer stays and hosts considering their minimum-stay requirements.

## 4. Visualization

![Nightly prices by minimum-stay requirement](output/figures/extended_stay_boxplot.png)

The boxplot shows that listings with longer minimum-stay requirements generally have lower quoted nightly prices. The 1–2 and 3–6 nights groups have relatively similar price distributions, while the 30+ nights group has the lowest median price.

A logarithmic scale was used to make the price distributions easier to compare without removing unusually high prices.

## 5. Sensitivity Analysis

To check whether the results depend on how monthly stays are defined, I changed the minimum-stay threshold from 30 nights to 28 nights while keeping the same sample and control variables.

| Comparison | 30-night threshold (%) | 28-night threshold (%) |
|---|---:|---:|
| Short stays vs. reference | 3.51 | 3.72 |
| Intermediate long stays vs. reference | -18.4 | -12.0 |
| Monthly stays vs. reference | -39.6 | -38.7 |
| Monthly vs. intermediate long stays | -26.0 | -30.3 |

Under the alternative definition, listings requiring at least 28 nights had approximately 38.7% lower quoted nightly prices than listings requiring 1–2 nights, which is close to the original estimate of 39.6%.

Although the estimated price difference for the intermediate long-stay group changed, the overall pattern remained the same. Listings with monthly minimum-stay requirements still had substantially lower nightly prices.

This suggests that the main finding is not heavily dependent on whether monthly stays are defined using a 28-night or 30-night threshold. The sensitivity analysis compares point estimates rather than additional bootstrap confidence intervals.

## 6. Limitations and Next Steps

The results show an association between minimum-stay requirements and quoted nightly prices, but they do not establish a causal relationship. Hosts may choose their prices and minimum-stay requirements together, while other factors such as property quality, booking discounts, and quote duration may also influence prices.

The bootstrap also assumes that individual listings are independent, which may not fully account for similarities between listings managed by the same host.

For further analysis, we could examine whether the relationship differs across room types and districts. We could also investigate how quote duration and long-stay discounts contribute to the observed price differences.

## 7. Reproducing the Analysis

The analysis uses the existing processed dataset:

`data/processed/listings_subset.csv`

To reproduce the results, open the R project and run the following command from the project root directory:

```r
source("scripts/extended_stay_analysis.R")
```

The script uses tidyverse and base R, with a fixed random seed of 20261204 for the bootstrap analysis.

The following output files are generated:

- `output/tables/extended_stay_summary.csv`
- `output/tables/extended_stay_estimates.csv`
- `output/tables/extended_stay_bootstrap.csv`
- `output/tables/extended_stay_sensitivity.csv`
- `output/figures/extended_stay_boxplot.png`

The script includes automatic verification checks for the sample size, regression observations, bootstrap estimates, and saved output files.

## 8. Individual Contribution

This analysis extends our original Milestone 4 results by separating the 7+ nights category into more specific minimum-stay groups, estimating their adjusted price differences, calculating bootstrap confidence intervals, and checking the results using an alternative monthly threshold.

The analysis was implemented in a separate R script with separate output files to preserve the group's existing analysis and results.

**Data source:** Inside Airbnb, Taipei, September 28, 2026 release (CC BY 4.0).