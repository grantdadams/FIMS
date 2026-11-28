# Two-sex snow crab with the proportion female of recruits as an input
#
# data_snow_crab_two_sex and parameters_snow_crab_two_sex estimate the
# proportion of each year's recruits that are female
# (Population logit_proportion_female, with an iid normal penalty of mean 0
# and sd 2). This script gives it as an input instead: constant Population
# proportion_female rows on the natural scale, 1 per year, at the GMACS
# estimates.
#
# Why: GMACS holds the mean of its yearly logits of the proportion of
# recruits that are male at 0 (a sum-to-0 constraint), and penalizes the
# ratio of total female to total male recruits. FIMS has neither. Without
# them, more of the recruits are estimated to be female, and mature male
# biomass in 2025 is about 12% below GMACS. With the GMACS proportion female
# as an input, the fit stays close to GMACS.
#
# Run with FIMS installed. It takes about 1 minute.

library(FIMS)

# Proportion female of each year's recruits at the GMACS estimates, from the
# R version of GMACS in data_snow_crab_two_sex_results.
gmacs_recruits <- data_snow_crab_two_sex_results |>
  dplyr::filter(
    .data[["model"]] == "gmacs",
    .data[["label"]] == "expected_recruitment",
    !is.na(.data[["sex"]])
  )
years <- sort(unique(gmacs_recruits[["year"]]))
recruits_by_sex <- function(sex) {
  gmacs_recruits |>
    dplyr::filter(.data[["sex"]] == .env[["sex"]]) |>
    dplyr::arrange(.data[["year"]]) |>
    dplyr::pull(.data[["value"]])
}
proportion_female <- recruits_by_sex("female") /
  (recruits_by_sex("female") + recruits_by_sex("male"))

# Replace the logit_proportion_female rows and their process with constant
# proportion_female rows (sex NA).
input_parameters <- parameters_snow_crab_two_sex |>
  dplyr::filter(
    .data[["label"]] != "logit_proportion_female",
    !.data[["target_label"]] %in% "logit_proportion_female"
  ) |>
  dplyr::bind_rows(
    tibble::tibble(
      module_name = "Population",
      label = "proportion_female",
      timing = years,
      value = proportion_female,
      estimation_type = "constant"
    )
  )

data_two_sex <- FIMSFrame(data_snow_crab_two_sex)
fit_input <- input_parameters |>
  initialize_fims(data = data_two_sex) |>
  fit_fims(get_sd = FALSE)
fit_estimated <- parameters_snow_crab_two_sex |>
  initialize_fims(data = data_two_sex) |>
  fit_fims(get_sd = FALSE)

# Mature male biomass (metric tons) of each fit, and its percent difference
# from GMACS.
gmacs_biomass <- data_snow_crab_two_sex_results |>
  dplyr::filter(
    .data[["model"]] == "gmacs",
    .data[["label"]] == "spawning_biomass"
  ) |>
  dplyr::arrange(.data[["year"]])
comparison <- tibble::tibble(
  year = gmacs_biomass[["year"]],
  gmacs = gmacs_biomass[["value"]],
  proportion_female_input = get_report(fit_input)[["spawning_biomass"]][[1]],
  proportion_female_estimated =
    get_report(fit_estimated)[["spawning_biomass"]][[1]]
) |>
  dplyr::mutate(
    percent_difference_input = 100 * (.data[["proportion_female_input"]] /
      .data[["gmacs"]] - 1),
    percent_difference_estimated =
      100 * (.data[["proportion_female_estimated"]] / .data[["gmacs"]] - 1)
  )
comparison |>
  dplyr::filter(.data[["year"]] %in% range(.data[["year"]]))
