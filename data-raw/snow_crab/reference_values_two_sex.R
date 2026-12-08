# Reference values in data_snow_crab_two_sex_results from the R version of
# GMACS (gmacs.R), which reproduces the GMACS objective at gmacs.par:
# * "gmacs": the R version of GMACS in its GMACS form at gmacs.par.
# * "gmacs_par": the FIMS form at gmacs.par.
# * "fit": the FIMS form, fit with nlminb.
# The FIMS form differs from GMACS in the ways listed in reference_values.R,
# apart from immature M, and in these:
# * The logits of the proportion of recruits that are male have no sum-to-0
#   constraint and no penalty on the ratio of total female to total male
#   recruits. FIMS estimates the logit of the proportion female, the negative
#   of the GMACS logit, with the same normal penalty (mean 0, sd 2) given as
#   an iid process.
# * Log recruitment is the log of the recruits of both sexes, so it adds
#   log(2) to GMACS's log mean recruitment.
# * Females in the pot fishery have the fleet's F times a by-year selectivity
#   asymptote of exp(log_foff + log_fdov), given on the logit scale. Every
#   GMACS female scale here is below 1, so the asymptote gives the GMACS
#   female F exactly.
# * Values GMACS holds fixed (immature female initial numbers in the 5
#   largest bins, female survey selectivity in the last bin) are left out of
#   the random walks.
# Immature M of each sex has its own parameter in FIMS, log_M_immature, where
# GMACS has an offset from mature M. Both GMACS offsets are estimated inside
# their bounds, so log_M_immature gives the same objective. The FIMS form here
# keeps the GMACS offsets.
#
# Units are as in reference_values.R. The last digits of the refit can differ
# between computers, so the update-data workflow does not run this script.
# Run it from the package root after a change to the files in
# data-raw/snow_crab, then run data-raw/data_snow_crab_two_sex.R to save the
# values it writes. It stops if the R version of GMACS does not give the
# objective in gmacs.par, or if the refit does not converge.

source(file.path("data-raw", "snow_crab", "fims_rows.R"))
source(file.path("data-raw", "snow_crab", "read_gmacs.R"))
source(file.path("data-raw", "snow_crab", "gmacs.R"))
source(file.path("data-raw", "snow_crab", "fit_gmacs.R"))

gmacs_dir <- file.path(
  "data-raw", "snow_crab", "26_gmacs_update_newmat_plus_group"
)
gmacs_data <- read_gmacs_dat(
  file.path(gmacs_dir, "26_snow_update_newmat_plus_group.dat")
)
gmacs_control <- read_gmacs_ctl(file.path(gmacs_dir, "snow.ctl"), gmacs_data)
gmacs_par <- read_gmacs_par(file.path(gmacs_dir, "gmacs.par"))
model_data <- gmacs_model_data(gmacs_data, gmacs_control)
gmacs_values <- gmacs_parameters(gmacs_par[["values"]], model_data)
gmacs_fixed_values <- gmacs_constants(gmacs_par[["values"]], model_data)
gmacs_fit <- gmacs_objective(
  gmacs_values, model_data, gmacs_fixed_values, gmacs_options()
)
# gmacs.par gives the objective to 10 decimal places.
objective_difference <- gmacs_fit[["total"]] - gmacs_par[["objective"]]
if (abs(objective_difference) > 1e-6) {
  cli::cli_abort(c(
    "x" = "The R version of GMACS differs from the gmacs.par objective by
      {.val {objective_difference}}.",
    "i" = "It must match to 1e-6.",
    "i" = "Check the files in {.file {gmacs_dir}} against the source commit."
  ))
}
years <- model_data[["years"]]
index <- model_data[["index"]]
sexes <- c("male", "female")

fims_form <- gmacs_options(
  index_constant = TRUE,
  index_additional_cv = FALSE,
  recruitment_bias_correction = FALSE,
  uniform_priors = FALSE,
  normalize_logistic = FALSE,
  gmacs_catch_compositions = FALSE,
  mean_f_deviation_penalty = FALSE,
  recruitment_first_difference = FALSE,
  smoothing_scale = "logit",
  sex_ratio_penalty = FALSE,
  sex_ratio_sum_to_zero = FALSE,
  smooth_fixed_values = FALSE
)
fims_form_at_gmacs_par <- gmacs_objective(
  gmacs_values, model_data, gmacs_fixed_values, fims_form
)
# FIMS has 1 log F per year, so log mean F is fixed at its GMACS value and
# the deviations carry log F, as in reference_values.R. The female F offset is
# fixed for the same reason: the female asymptote by year carries it.
fims_form_fit <- fit_gmacs(
  gmacs_values, model_data, gmacs_fixed_values, fims_form,
  extra_map = list(
    log_mean_f = factor(c(NA, NA)),
    log_f_offset_female = factor(c(NA, NA))
  )
)
if (fims_form_fit[["max_gradient"]] > 1e-5) {
  cli::cli_abort(c(
    "x" = "The refit of the FIMS form did not converge.",
    "i" = "Its largest gradient is {.val {fims_form_fit[['max_gradient']]}}.",
    "i" = "It must be below 1e-5."
  ))
}

# Objective, spawning biomass (mature male biomass, metric tons), recruitment
# of both sexes and by sex (crabs), and expected catch and survey biomass by
# sex (metric tons) for 1 model case.
reference_values <- function(model, fit) {
  quantities <- fit[["quantities"]]
  catch_values <- purrr::map2(
    model_data[["catch"]], quantities[["catch_expected"]],
    function(rows, predicted) {
      catch_type <- switch(as.character(unique(rows[["type"]])),
        "0" = "catch",
        "1" = "catch_retained",
        "2" = "catch_discarded"
      )
      tibble::tibble(
        label = paste0(catch_type, "_expected"),
        fleet = gmacs_data[["fleet_names"]][rows[["fleet"]]],
        sex = gmacs_sex_name(rows[["sex"]]),
        year = rows[["year"]],
        value = predicted * 1000
      )
    }
  )
  recruits_by_sex <- purrr::map2(
    quantities[["recruits_by_sex"]], sexes,
    function(recruits, sex) {
      tibble::tibble(
        label = "expected_recruitment", sex = sex, year = years,
        value = recruits * 1000
      )
    }
  )
  dplyr::bind_rows(
    tibble::tibble(
      label = c(
        "objective", rep("spawning_biomass", length(years)),
        rep("expected_recruitment", length(years))
      ),
      year = c(NA_real_, years, years),
      value = c(
        fit[["total"]], quantities[["mature_male_biomass"]] * 1000,
        Reduce(`+`, quantities[["recruits_by_sex"]]) * 1000
      )
    ),
    recruits_by_sex,
    catch_values,
    tibble::tibble(
      label = "index_expected",
      fleet = gmacs_data[["fleet_names"]][index[["fleet"]]],
      sex = gmacs_sex_name(index[["sex"]]),
      year = index[["year"]],
      value = quantities[["index_expected"]] * 1000
    )
  ) |>
    dplyr::mutate(model = model, .before = 1)
}
snow_crab_two_sex_results <- dplyr::bind_rows(
  reference_values("gmacs", gmacs_fit),
  reference_values("gmacs_par", fims_form_at_gmacs_par),
  reference_values("fit", fims_form_fit[["report"]])
)
# 17 significant digits keep each double to within 1 unit in the last place.
snow_crab_two_sex_results[["value"]] <- sprintf(
  "%.17g", snow_crab_two_sex_results[["value"]]
)
utils::write.csv(
  snow_crab_two_sex_results,
  file.path("data-raw", "snow_crab", "reference_values_two_sex.csv"),
  row.names = FALSE
)
