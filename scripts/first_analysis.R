# Run from repo root: Rscript scripts/first_analysis.R [bootstrap repetitions]
# All analysis logic remains in the existing QMD; no separate implementation.
suppressPackageStartupMessages(library(dplyr))
args <- commandArgs(trailingOnly = TRUE)
params <- list(bootstrap_reps = if (length(args)) as.integer(args[1]) else 2000L,
               bootstrap_seed = 20261204L)
lines <- readLines('AirBnB_Price_Difference.qmd', encoding = 'UTF-8')
first <- match('#| label: first-analysis', lines)
if (is.na(first)) stop('Missing first-analysis chunk in QMD')
end <- which(seq_along(lines) > first & lines == '```')[1]
if (is.na(end)) stop('Unclosed first-analysis chunk')
eval(parse(text = lines[seq.int(first + 1L, end - 1L)]), envir = .GlobalEnv)
print(results, row.names = FALSE)
