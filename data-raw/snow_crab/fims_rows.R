# Helpers for the snow crab converters (data_snow_crab.R and
# data_snow_crab_two_sex.R): FIMS data rows, GMACS-to-FIMS parameter scales,
# and saving only on change.

# The data workflow runs the converters after every push. Saving only when
# the values change keeps them from committing .rda files whose values differ
# only in the last digits between runners, as data_big.R does. all.equal()
# compares the mean relative difference, so a small real change can stay
# under the tolerance. Delete the .rda file to force a save.
saved_data_changed <- function(object, name,
                               tolerance = sqrt(.Machine[["double.eps"]])) {
  file <- file.path("data", paste0(name, ".rda"))
  if (!file.exists(file)) {
    return(TRUE)
  }
  saved <- new.env(parent = emptyenv())
  load(file, envir = saved)
  !isTRUE(all.equal(object, saved[[name]], tolerance = tolerance))
}

# 1 data row per value, with the columns FIMSFrame() needs plus `maturity`,
# and `sex` when it is given (a model with 2 sexes).
data_rows <- function(type, fleet, timing, length, maturity, observed, unit,
                      uncertainty, sex = NULL) {
  rows <- tibble::tibble(
    type = type,
    fleet = fleet,
    timing = timing,
    age = NA_real_,
    length = length,
    maturity = maturity,
    observed = observed,
    unit = unit,
    uncertainty = uncertainty
  )
  if (!is.null(sex)) {
    rows <- tibble::add_column(rows, sex = sex, .before = "maturity")
  }
  rows
}

# GMACS logistic selectivity is (log inflection point, log scale), where the
# scale is 1 / slope.
logistic_values <- function(gmacs_pair) {
  c(exp(gmacs_pair[1]), 1 / exp(gmacs_pair[2]))
}

# GMACS survey selectivity is log selectivity, and FIMS uses its logit.
logit_from_log <- function(log_selectivity) {
  log_selectivity - log(1 - exp(log_selectivity))
}

# GMACS sex codes: 1 male, 2 female, 0 both sexes together (NA in FIMS).
gmacs_sex_name <- function(code) {
  c("0" = NA_character_, "1" = "male", "2" = "female")[as.character(code)]
}
