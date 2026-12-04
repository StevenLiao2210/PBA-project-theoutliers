# extended minimum-stay analysis
# PBA group 4 - TheOutliers
# author: Julianna Villa-Real
# run from the project root directory

# 1. load packages and data ----

library(tidyverse)

# load the listing data
listings <- read_csv(
  "data/processed/listings_subset.csv",
  col_types = cols(listing_id = col_character())
)

# 2. prepare the data ----

# prepare the data using the original analysis criteria
extended_data <- listings |>
  mutate(
    quote_month = substr(quote_checkin, 1, 7),
    stay_group = factor(
      stay_group,
      levels = c("1-2 nights", "3-6 nights", "7+ nights")
    )
  ) |>
  filter(
    is.finite(quoted_nightly_price_twd),
    quoted_nightly_price_twd > 0,
    quote_currency == "TWD",
    !is.na(stay_group),
    !is.na(room_type),
    room_type != "",
    !is.na(neighbourhood_cleansed),
    neighbourhood_cleansed != "",
    is.finite(accommodates),
    accommodates >= 1,
    !is.na(quote_month),
    str_detect(quote_month, "^[0-9]{4}-[0-9]{2}$")
  ) |>
  mutate(
    log_price = log(quoted_nightly_price_twd),
    room_type = factor(room_type),
    neighbourhood_cleans = factor(neighbourhood_cleansed),
    quote_month = factor(quote_month)
  )

# separate weekly and monthly minimum stays
extended_data <- extended_data |>
  mutate(
    extended_stay_group = case_when(
      minimum_nights >= 1 & minimum_nights <= 2 ~ "1-2 nights",
      minimum_nights >= 3 & minimum_nights <= 6 ~ "3-6 nights",
      minimum_nights >= 7 & minimum_nights <= 29 ~ "7-29 nights",
      minimum_nights >= 30 ~ "30+ nights"
    ),
    extended_stay_group = factor(
      extended_stay_group,
      levels = c(
        "1-2 nights",
        "3-6 nights",
        "7-29 nights",
        "30+ nights"
      )
    )
  )

# 3. descriptive statistics and visualization ----

# summarize nightly prices by minimum-stay group
extended_summary <- extended_data |>
  group_by(extended_stay_group) |>
  summarize(
    listings = n(),
    mean_price = mean(quoted_nightly_price_twd),
    median_price = median(quoted_nightly_price_twd),
    sd_price = sd(quoted_nightly_price_twd),
    geometric_mean = exp(mean(log_price)),
    .groups = "drop"
  )

# compare nightly prices across minimum-stay groups
extended_plot <- ggplot(
  extended_data,
  aes(
    x = extended_stay_group,
    y = quoted_nightly_price_twd
  )
) +
  geom_boxplot(
    fill = "#527DA5",
    alpha = 0.7
  ) +
  scale_y_log10(
    labels = scales::label_comma()
  ) +
  labs(
    title = "Nightly Prices by Minimum-Stay Requirement",
    subtitle = "Taipei Airbnb listings",
    x = "Minimum-Stay Requirement",
    y = "Quoted Nightly Price (TWD, log scale)"
  ) +
  theme_minimal()

# 4. regression analysis ----

# run the regression without control variables
extended_unadjusted <- lm(
  log_price ~ extended_stay_group,
  data = extended_data,
  na.action = na.fail
)

# run the regression with control variables
extended_adjusted <- lm(
  log_price ~ extended_stay_group +
    room_type +
    neighbourhood_cleans +
    accommodates +
    quote_month,
  data = extended_data,
  na.action = na.fail
)

# compare monthly and shorter long-stay listings
monthly_difference <- 100 * (
  exp(
    coef(extended_adjusted)["extended_stay_group30+ nights"] -
      coef(extended_adjusted)["extended_stay_group7-29 nights"]
  ) - 1
)

# 5. bootstrap confidence intervals ----

# set the number of bootstrap repetitions
n_boot <- 2000

# set the seed for reproducibility
set.seed(20261204)

# select the minimum-stay coefficients
target_terms <- c(
  "extended_stay_group3-6 nights",
  "extended_stay_group7-29 nights",
  "extended_stay_group30+ nights"
)

# store the model matrices and outcome
X1 <- model.matrix(extended_unadjusted)
X2 <- model.matrix(extended_adjusted)
y <- extended_data$log_price

# create a matrix to store the bootstrap estimates
boot_draws <- matrix(
  NA_real_,
  nrow = n_boot,
  ncol = 7
)

colnames(boot_draws) <- c(
  "unadjusted_3_6",
  "unadjusted_7_29",
  "unadjusted_30_plus",
  "adjusted_3_6",
  "adjusted_7_29",
  "adjusted_30_plus",
  "monthly_vs_7_29"
)

# resample listings and refit both models
for (b in seq_len(n_boot)) {
  
  rows <- sample.int(
    nrow(extended_data),
    replace = TRUE
  )
  
  fit1 <- lm.fit(
    X1[rows, , drop = FALSE],
    y[rows]
  )
  
  fit2 <- lm.fit(
    X2[rows, , drop = FALSE],
    y[rows]
  )
  
  boot_draws[b, ] <- c(
    fit1$coefficients[target_terms],
    fit2$coefficients[target_terms],
    fit2$coefficients[target_terms[3]] -
      fit2$coefficients[target_terms[2]]
  )
}

# check for invalid bootstrap estimates
stopifnot(all(is.finite(boot_draws)))

# calculate the 95% bootstrap confidence intervals
boot_ci <- apply(
  boot_draws,
  2,
  quantile,
  probs = c(0.025, 0.975)
)

# convert the intervals into percentage differences
percent_ci <- 100 * (exp(boot_ci) - 1)

# collect the regression coefficients
estimates <- c(
  coef(extended_unadjusted)[target_terms],
  coef(extended_adjusted)[target_terms],
  coef(extended_adjusted)[target_terms[3]] -
    coef(extended_adjusted)[target_terms[2]]
)

# create the final table of estimates
extended_results <- tibble(
  specification = c(
    rep("Unadjusted", 3),
    rep("Adjusted", 4)
  ),
  contrast = c(
    rep(
      c(
        "3-6 nights vs 1-2",
        "7-29 nights vs 1-2",
        "30+ nights vs 1-2"
      ),
      2
    ),
    "30+ nights vs 7-29"
  ),
  percent_difference = 100 * (
    exp(unname(estimates)) - 1
  ),
  ci_lower = unname(percent_ci[1, ]),
  ci_upper = unname(percent_ci[2, ]),
  observations = nrow(extended_data)
)

# display the final results
print(extended_results, width = Inf)

# 6. sensitivity analysis ----

# create alternative groups using a 28-night threshold
sensitivity_data <- extended_data |>
  mutate(
    sensitivity_group = case_when(
      minimum_nights <= 2 ~ "1-2 nights",
      minimum_nights <= 6 ~ "3-6 nights",
      minimum_nights <= 27 ~ "7-27 nights",
      minimum_nights >= 28 ~ "28+ nights"
    ),
    sensitivity_group = factor(
      sensitivity_group,
      levels = c(
        "1-2 nights",
        "3-6 nights",
        "7-27 nights",
        "28+ nights"
      )
    )
  )

# run the regression using the alternative groups
sensitivity_adjusted <- lm(
  log_price ~ sensitivity_group +
    room_type +
    neighbourhood_cleans +
    accommodates +
    quote_month,
  data = sensitivity_data,
  na.action = na.fail
)

# select the minimum-stay coefficients
sensitivity_terms <- c(
  "sensitivity_group3-6 nights",
  "sensitivity_group7-27 nights",
  "sensitivity_group28+ nights"
)

# calculate the adjusted percentage differences
sensitivity_results <- tibble(
  stay_group = c(
    "3-6 nights",
    "7-27 nights",
    "28+ nights"
  ),
  adjusted = 100 * (
    exp(unname(
      coef(sensitivity_adjusted)[sensitivity_terms]
    )) - 1
  )
)

# compare the two longer-stay groups
sensitivity_difference <- 100 * (
  exp(
    coef(sensitivity_adjusted)[sensitivity_terms[3]] -
      coef(sensitivity_adjusted)[sensitivity_terms[2]]
  ) - 1
)

# compare results using both monthly thresholds
sensitivity_comparison <- tibble(
  comparison = c(
    "Short stays vs reference",
    "Intermediate long stays vs reference",
    "Monthly stays vs reference",
    "Monthly vs intermediate long stays"
  ),
  threshold_30 = c(
    extended_results$percent_difference[4:6],
    unname(monthly_difference)
  ),
  threshold_28 = c(
    sensitivity_results$adjusted,
    unname(sensitivity_difference)
  )
) |>
  mutate(
    difference_pp = threshold_28 - threshold_30
  )

print(sensitivity_comparison, width = Inf)

# 7. save results ----

# create output folders if they do not exist
dir.create(
  "output/tables",
  recursive = TRUE,
  showWarnings = FALSE
)

dir.create(
  "output/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

# save the summary statistics
write_csv(
  extended_summary,
  "output/tables/extended_stay_summary.csv"
)
# save the regression estimates and confidence intervals
write_csv(
  extended_results,
  "output/tables/extended_stay_estimates.csv"
)
# save the bootstrap estimates on the log price scale
extended_bootstrap <- as_tibble(boot_draws) |>
  mutate(
    draw = row_number(),
    .before = 1
  )

write_csv(
  extended_bootstrap,
  "output/tables/extended_stay_bootstrap.csv"
)
# save the sensitivity analysis results
write_csv(
  sensitivity_comparison,
  "output/tables/extended_stay_sensitivity.csv"
)
# save the nightly price boxplot
ggsave(
  filename = "output/figures/extended_stay_boxplot.png",
  plot = extended_plot,
  width = 10,
  height = 6,
  dpi = 300,
  bg = "white"
)
# check that all output files were saved
output_files <- c(
  "output/tables/extended_stay_summary.csv",
  "output/tables/extended_stay_estimates.csv",
  "output/tables/extended_stay_bootstrap.csv",
  "output/tables/extended_stay_sensitivity.csv",
  "output/figures/extended_stay_boxplot.png"
)

tibble(
  file = output_files,
  saved = file.exists(output_files)
) |>
  print(width = Inf)

# 8. final verification ----

# verify the final analysis
stopifnot(
  nrow(extended_data) == 5867,
  sum(is.na(extended_data$extended_stay_group)) == 0,
  sum(duplicated(extended_data$listing_id)) == 0,
  nobs(extended_unadjusted) == nrow(extended_data),
  nobs(extended_adjusted) == nrow(extended_data),
  nobs(sensitivity_adjusted) == nrow(extended_data),
  nrow(boot_draws) == n_boot,
  all(is.finite(boot_draws)),
  !anyNA(coef(extended_unadjusted)),
  !anyNA(coef(extended_adjusted)),
  !anyNA(coef(sensitivity_adjusted)),
  !anyNA(sensitivity_data$sensitivity_group),
  all(file.exists(output_files))
)

# confirm that all checks passed
message("All verification checks passed.")

