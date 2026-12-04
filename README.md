# PBA-Final-Repo
PBA-Final-Repo
Milestone 1 task:
Jeffrey Mark Ivanson 112006232
Steven Ernest Muliawan 112006224
Julianna Villa Real 111006214
Samuel Bradley Winata 112006225

## Milestone 4: First analysis

The current [QMD](AirBnB_Price_Difference.qmd) renders
[Milestone4_First_Analysis.pdf](Milestone4_First_Analysis.pdf): one table of estimates and
two interpretation paragraphs. All model and bootstrap logic is written in R in
the QMD's `first-analysis` chunk. Milestone 3 is archived separately as
`Milestone3_Visualization.qmd` and `Milestone3_Visualization.pdf`.

**Submit `Milestone4_First_Analysis.pdf`.** Its title is "Milestone 4: First Analysis";
the two-paragraph essay is under **Interpretation and next step**, below the table
and table notes on page 1. `AirBnB_Price_Difference.pdf` is an older Milestone 3 PDF.

**Current question:** How do minimum-stay groups relate to quoted nightly price
levels after accounting for room type, district, guest capacity, and quote month?
This is an explicitly descriptive follow-up to Milestone 3's boxplot. The supplied
calendar still has no nightly prices, so this is not an estimate of the original
seasonal premium and not a causal comparison.

The single outcome is natural-log quoted nightly price in TWD. The table reports
`100 * (exp(coefficient) - 1)` as percentage differences in conditional geometric
mean quotes relative to 1-2-night minimum stays. Both specifications use the same
5,867 complete listing rows. The adjusted specification includes room-type and
district indicators, guest capacity (linear), and check-in year-month indicators.
There are no p-values or significance stars.

### Reproduce the first analysis

From the repository root, with R, dplyr, ggplot2, knitr, rmarkdown, Quarto, and XeLaTeX:

```sh
quarto render AirBnB_Price_Difference.qmd
```

Or run only the analysis and exports, without rendering:

```sh
Rscript scripts/first_analysis.R
```

The default uses 2,000 listing-row pairs-bootstrap draws, seed 20261204. Every draw
refits both models; 95% intervals use the 2.5th/97.5th percentiles, then transform
the endpoints to percentages. Listing independence is an assumption; the compact
subset omits host IDs and does not support a host-cluster bootstrap.

Exports in `output/tables/`: `headline_estimates.csv`, the log-coefficient draws,
sample counts and input/source fingerprints, group counts, and R session info.
The exports are regenerated from the committed compact subset. The QMD parameter
`bootstrap_reps` and the optional first argument to `first_analysis.R` change the
draw count; use the default 2,000 for the submission.

The raw-data preparation entry point remains:

```sh
Rscript scripts/prepare_data.R data/raw
```

It executes the first two QMD chunks. Alternatively render with
`-P refresh_data:true -P raw_dir:"path/to/downloads"`. A `listings_paths` typo in
the prior preparation chunk has been corrected to `listings_path`.

## Prior milestone: exploratory visualizations

[Milestone3_Visualization.pdf](Milestone3_Visualization.pdf) is rebuilt from the
prior QMD at commit `d90245a` (with the raw-path typo fixed and a smaller figure to
keep the source note clear of the footer). Its archived source is
[Milestone3_Visualization.qmd](Milestone3_Visualization.qmd), and its PNGs remain
in `output/figures/`. This separate basename avoids Quarto's intermediate-PDF
collision with the main QMD. Render it separately with:

```sh
quarto render Milestone3_Visualization.qmd
```

## Data source and attribution

Inside Airbnb. (2026). *Taipei detailed listings and calendar data, September 28, 2026 release*.
[Download page](https://insideairbnb.com/get-the-data/).
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
The compact subset and [codebook](data/processed/CODEBOOK.md) are in `data/processed/`.
Large raw gzip files stay outside Git or in ignored `data/raw/`.
The input subset, OLS estimates, bootstrap draws and derived tables are reproducible from the repo.
