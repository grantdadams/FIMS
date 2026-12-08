#' Male-only snow crab input data frame
#'
#' Data based on the 2025 GMACS assessment model of male eastern Bering Sea
#' snow crab (*Chionoecetes opilio*), 1982 to 2025, for the catch-at-length
#' model (`model_type = "CatchAtLength"`). It has the columns of [data_big]
#' and a `maturity` column (`"immature"`, `"mature"`, or `NA` for both).
#' Length is the lower edge of 22 carapace width bins from 25 to 135 mm, and
#' `length_bin` rows with `fleet = NA` set them as the population length
#' bins. The fleets are the directed pot fishery (`Pot_Fishery`, retained and
#' discarded catch), groundfish trawl bycatch (`Trawl_Bycatch`), and the NMFS
#' bottom trawl survey before and after its 1989 change (`NMFS_Trawl_1982`,
#' `NMFS_Trawl_1989`). Catch and the survey index are in metric tons, and
#' weight at length in metric tons per crab. It also has molt increments (mm)
#' by premolt length (`growth_increment`) and the terminal molt probability
#' at postmolt length by year (`terminal_molt_probability_at_length`). Length
#' compositions use the robust normal approximation to the multinomial, as
#' in GMACS. Catch compositions from the 2 years with no pot fishery (2022
#' and 2023) are left out. The source code to make this dataset, and the
#' GMACS files it reads, are in `data-raw/data_snow_crab.R` and
#' `data-raw/snow_crab`.
#'
#' @format
#' A data frame with `r NROW(data_snow_crab)` observations of
#' `r NCOL(data_snow_crab)` variables.
#' @source `Models/26_gmacs_male_only` in
#'   \url{https://github.com/szuwalski/snow_sept} at commit
#'   `b49b3f1ea78fa100c47de223dd560a71ac1dbd1f`.
#' @seealso
#' * [parameters_snow_crab]
#' * [data_snow_crab_results]
"data_snow_crab"

#' Male-only snow crab parameters at the GMACS estimates
#'
#' The parameter tibble for [data_snow_crab], with every value set to its
#' GMACS estimate. Numbers are in crabs, so log recruitment and log initial
#' numbers at length are `log(1000)` larger than in GMACS, which counts
#' thousands of crabs. Survey selectivity at length is on the logit scale.
#' The GMACS smoothness penalties are random walks by length with fixed sd.
#' Log recruitment has an AR1 process with fixed sd and rho. The GMACS
#' normal priors are on the natural scale of each parameter.
#'
#' @format A tibble with the structure returned by
#'   [setup_default_parameters()].
#' @seealso
#' * [data_snow_crab]
#' * [data_snow_crab_results]
"parameters_snow_crab"

#' Reference values for the male-only snow crab model
#'
#' Values from an R version of the GMACS male-only snow crab model, which
#' reproduces the GMACS objective at the GMACS estimates. `model` is
#' `"gmacs"` for the R version in its GMACS form at the GMACS estimates,
#' `"gmacs_par"` for the FIMS form at the GMACS estimates
#' ([parameters_snow_crab]), and `"fit"` for the FIMS form fit with nlminb to
#' the same data as [data_snow_crab]. The FIMS form differs from GMACS in the
#' ways listed in `data-raw/snow_crab/reference_values.R`. That script writes
#' the values to `data-raw/snow_crab/reference_values.csv`, which
#' `data-raw/data_snow_crab.R` reads. `label` is `objective` (the
#' negative log likelihood plus penalties and priors, as the R version of
#' GMACS computes it, not the FIMS objective), `lengthcomp_nll` (the negative
#' log likelihood of all length compositions), `spawning_biomass` (mature
#' male biomass in metric tons at the start of season 3),
#' `expected_recruitment` (crabs), `catch_retained_expected` and
#' `catch_discarded_expected` (metric tons), or `index_expected` (survey
#' biomass of mature males in metric tons).
#'
#' @format A tibble with columns `model`, `label`, `year`, `value`, and
#'   `fleet`. `fleet` is `NA` for the objective, the length composition
#'   likelihood, spawning biomass and recruitment.
#' @seealso
#' * [data_snow_crab]
#' * [parameters_snow_crab]
"data_snow_crab_results"

#' Two-sex snow crab input data frame
#'
#' Data based on the accepted two-sex GMACS model of eastern Bering Sea snow
#' crab (*Chionoecetes opilio*) from the 2026 assessment, 1982 to 2025, for the
#' catch-at-length model (`model_type = "CatchAtLength"`). It has the columns
#' of [data_snow_crab] and a `sex` column (`"female"`, `"male"`, or `NA` for
#' both sexes together). The fleets, length bins and units are those of
#' [data_snow_crab]. The pot fishery has retained catch of males and
#' discarded catch of each sex. Trawl bycatch has discarded catch of both
#' sexes together. The survey index is the biomass of mature crabs of each
#' sex. Length compositions, molt increments, weight at length and the
#' terminal molt probability are by sex. The source code to make this
#' dataset, and the GMACS files it reads, are in
#' `data-raw/data_snow_crab_two_sex.R` and `data-raw/snow_crab`.
#'
#' @format
#' A data frame with `r NROW(data_snow_crab_two_sex)` observations of
#' `r NCOL(data_snow_crab_two_sex)` variables.
#' @source `Models/26_gmacs_update_newmat_plus_group` in
#'   \url{https://github.com/szuwalski/snow_sept} at commit
#'   `b49b3f1ea78fa100c47de223dd560a71ac1dbd1f`.
#' @seealso
#' * [parameters_snow_crab_two_sex]
#' * [data_snow_crab_two_sex_results]
#' * [data_snow_crab]
"data_snow_crab_two_sex"

#' Two-sex snow crab parameters at the GMACS estimates
#'
#' The parameter tibble for [data_snow_crab_two_sex], with every value set to
#' its GMACS estimate. A parameter of 1 sex has `sex` `"female"` or `"male"`,
#' and a parameter both sexes share has `sex` `NA`. Each sex has its own
#' growth increments, mature and immature M, initial numbers at length, and
#' pot fishery and survey selectivity. Recruit size and trawl bycatch
#' selectivity are shared. Immature M of both sexes is estimated, because
#' both GMACS immature M offsets are inside their bounds. A fleet has 1 F for
#' both sexes. Female selectivity in the pot fishery has a logistic asymptote by
#' year, which scales female F as in GMACS. Female retention is `Constant` at
#' 0. The proportion of each year's recruits that are female is
#' estimated as `logit_proportion_female`, with the GMACS normal penalty
#' (mean 0, sd 2) as an iid process. GMACS also holds the mean of these
#' logits at 0 and penalizes the ratio of total female to total male
#' recruits, and FIMS does neither. `spawning_biomass_weight` is 1 for males
#' and 0 for females, so spawning biomass is mature male biomass. Log
#' recruitment is of both sexes, so it is `log(2)` larger than the GMACS log
#' mean recruitment of each sex. Units, processes and priors are otherwise as
#' in [parameters_snow_crab].
#'
#' @format A tibble with the structure returned by
#'   [setup_default_parameters()] and a `sex` column.
#' @seealso
#' * [data_snow_crab_two_sex]
#' * [data_snow_crab_two_sex_results]
#' * [parameters_snow_crab]
"parameters_snow_crab_two_sex"

#' Reference values for the two-sex snow crab model
#'
#' Values from an R version of the GMACS two-sex snow crab model, which
#' reproduces the GMACS objective at the GMACS estimates. `model` and `label`
#' are as in [data_snow_crab_results], for [data_snow_crab_two_sex] and
#' [parameters_snow_crab_two_sex], with no `lengthcomp_nll`. The FIMS form
#' differs from GMACS in the ways listed in
#' `data-raw/snow_crab/reference_values_two_sex.R`. That script writes the
#' values to `data-raw/snow_crab/reference_values_two_sex.csv`, which
#' `data-raw/data_snow_crab_two_sex.R` reads. Spawning biomass is mature male
#' biomass, and the survey index is the biomass of mature crabs of each sex.
#'
#' @format A tibble with columns `model`, `label`, `year`, `value`, `sex`,
#'   and `fleet`. `sex` is `"female"` or `"male"` for a value of 1 sex, and
#'   `NA` for both sexes together. `fleet` is `NA` for the objective,
#'   spawning biomass and recruitment.
#' @seealso
#' * [data_snow_crab_two_sex]
#' * [parameters_snow_crab_two_sex]
"data_snow_crab_two_sex_results"
