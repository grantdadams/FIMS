# Reference values in data_snow_crab_results from the R version of GMACS
# (gmacs.R), which reproduces the GMACS objective at gmacs.par:
# * "gmacs": the R version of GMACS in its GMACS form at gmacs.par.
# * "gmacs_par": the FIMS form at gmacs.par.
# * "fit": the FIMS form, fit with nlminb.
# The FIMS form keeps the GMACS robust normal approximation to the
# multinomial and the smoothness penalties on survey selectivity and initial
# numbers. It differs from GMACS in these ways:
# * The index likelihood has its full constant.
# * There is no additional survey CV.
# * There is no recruitment bias correction and no first-difference penalty
#   on the recruitment deviations.
# * There is no penalty on the mean log F deviation, because FIMS has 1 log F
#   per year and no mean F. The R version of GMACS fixes log mean F at its
#   GMACS value instead.
# * There are no constants for uniform priors.
# * Logistic selectivity is not divided by its value in the last length bin.
# * Catch compositions come from Baranov catch with F and the Z of each
#   maturity stage, and there are none in years with no catch.
# * Survey selectivity is smoothed on the logit scale.
# * Immature M has its own parameter, so it does not move with mature M.
#   Outside its 2019 block it is fixed at its GMACS value, base mature M
#   times exp(-1), where -1 is the GMACS estimate of the immature M offset
#   at its lower bound. The 2019 block is estimated.
# The R version of GMACS in its FIMS form still gives the first recruitment
# deviation sd sigma R, where FIMS gives it the stationary AR1 sd,
# sigma R / sqrt(1 - rho^2). With rho = 0.01 the difference is negligible.
#
# GMACS numbers are in thousands of crabs, and catch and biomass in thousands
# of metric tons. The reference values are in crabs and metric tons, as in
# FIMS.
#
# The last digits of the refit can differ between computers, so the
# update-data workflow does not run this script. It runs only the scripts at
# the top of data-raw. Run this script from the package root after a change
# to the files in data-raw/snow_crab, then run data-raw/data_snow_crab.R to
# save the values it writes. It stops if the R version of GMACS does not
# give the objective in gmacs.par, or if the refit does not converge.

source(file.path("data-raw", "snow_crab", "read_gmacs.R"))
source(file.path("data-raw", "snow_crab", "gmacs.R"))
source(file.path("data-raw", "snow_crab", "fit_gmacs.R"))

gmacs_dir <- file.path("data-raw", "snow_crab", "26_gmacs_male_only")
gmacs_data <- read_gmacs_dat(file.path(gmacs_dir, "26_snow_male_only.dat"))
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
    "i" = "Check the files in {.file data-raw/snow_crab} against the source
      commit."
  ))
}
years <- model_data[["years"]]
index <- model_data[["index"]]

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
  immature_m_base = gmacs_values[["m_mature"]] * exp(-1)
)
fims_form_at_gmacs_par <- gmacs_objective(
  gmacs_values, model_data, gmacs_fixed_values, fims_form
)
# FIMS has no mean log F, so log mean F is fixed at its GMACS value and the
# deviations carry log F. Without that, log mean F and the deviations have a
# flat direction and the Hessian is singular. The immature M offset is not
# used with immature_m_base.
fims_form_fit <- fit_gmacs(
  gmacs_values, model_data, gmacs_fixed_values, fims_form,
  extra_map = list(
    m_immature_offset = factor(NA),
    log_mean_f = factor(c(NA, NA))
  )
)
if (fims_form_fit[["max_gradient"]] > 1e-5) {
  cli::cli_abort(c(
    "x" = "The refit of the FIMS form did not converge.",
    "i" = "Its largest gradient is {.val {fims_form_fit[['max_gradient']]}}.",
    "i" = "It must be below 1e-5."
  ))
}

# Objective, negative log likelihood of all length compositions, spawning
# biomass (mature male biomass, metric tons), recruitment (crabs), and
# expected catch and survey biomass (metric tons) for 1 model case.
reference_values <- function(model, fit) {
  objective <- fit[["total"]]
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
        year = rows[["year"]],
        value = predicted * 1000
      )
    }
  )
  dplyr::bind_rows(
    tibble::tibble(
      label = c(
        "objective", "lengthcomp_nll", rep("spawning_biomass", length(years)),
        rep("expected_recruitment", length(years))
      ),
      year = c(NA_real_, NA_real_, years, years),
      value = c(
        objective, sum(fit[["components"]][["compositions"]]),
        quantities[["mature_male_biomass"]] * 1000,
        quantities[["recruits"]] * 1000
      )
    ),
    catch_values,
    tibble::tibble(
      label = "index_expected",
      fleet = gmacs_data[["fleet_names"]][index[["fleet"]]],
      year = index[["year"]],
      value = quantities[["index_expected"]] * 1000
    )
  ) |>
    dplyr::mutate(model = model, .before = 1)
}
snow_crab_results <- dplyr::bind_rows(
  reference_values("gmacs", gmacs_fit),
  reference_values("gmacs_par", fims_form_at_gmacs_par),
  reference_values("fit", fims_form_fit[["report"]])
)
# 17 significant digits keep each double to within 1 unit in the last place.
snow_crab_results[["value"]] <- sprintf("%.17g", snow_crab_results[["value"]])
utils::write.csv(
  snow_crab_results,
  file.path("data-raw", "snow_crab", "reference_values.csv"),
  row.names = FALSE
)
