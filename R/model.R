# The objective function
#
# fims_model() is what RTMB tapes. It puts the parameters into module groups,
# calls the model's predictions (catch_at_age() for a catch-at-age model,
# looked up in model_functions), adds the negative log-likelihood of priors,
# processes and data, and reports.

#' Joint negative log-likelihood of a FIMS model
#'
#' @param parameters The flat RTMB parameter list ("module.fleet.label").
#' @param model_data The `model_data` element of initialize_fims().
#' @return The joint negative log-likelihood.
#' @noRd
fims_model <- function(parameters, model_data) {
  model <- model_predictions(parameters, model_data)
  likelihood <- model_likelihood(model[["parameters"]], model_data, model)
  report_model(model_data, model, likelihood)
  likelihood[["jnll"]]
}

#' Everything the model predicts from a set of parameter values
#'
#' Used by fims_model() (with RTMB AD values), and by get_estimates() and
#' simulate_fims() (with ordinary numbers).
#'
#' @inheritParams fims_model
#' @return A list with the flat `parameters` (split parameters put back
#'   together) and the model's predictions (`biology`, `population` and
#'   `fleets` for catch at age).
#' @noRd
model_predictions <- function(parameters, model_data) {
  parameters <- assemble_split_parameters(
    parameters, model_data[["split_parameters"]]
  )
  # Prior, process and likelihood parameters are read by their densities,
  # by flat name, so they are not passed to the modules.
  module_parameters <- group_parameters(
    parameters,
    skip = model_data[["not_module_parameter_names"]]
  )
  predictions <- model_functions[[model_data[["model_type"]]]](
    module_parameters, model_data
  )
  c(list(parameters = parameters), predictions)
}

# Model types, by `model_type` in the model data.
model_functions <- list(
  CatchAtAge = catch_at_age
)

# Likelihood -----------------------------------------------------------------

#' The parts of a prior or process density: its target values, mean and
#' hyperparameters (log_sd, logit_rho), looked up by flat name
#'
#' The mean is 0, a parameter (expected_mean), or a population quantity
#' (log_expected_recruitment, the log of the stock-recruit curve, for log_r).
#'
#' @param density_entry 1 entry of `model_data$densities`.
#' @param parameters The flat parameter list.
#' @param population The population predictions, or NULL.
#' @noRd
density_inputs <- function(density_entry, parameters, population) {
  x <- parameters[[density_entry[["target"]]]]
  density_mean <- switch(density_entry[["mean"]][["kind"]],
    zero = 0,
    parameter = parameters[[density_entry[["mean"]][["name"]]]],
    derived = population[[density_entry[["mean"]][["name"]]]]
  )
  hyperparameters <- lapply(density_entry[["hyperparameters"]], function(name) {
    parameters[[name]]
  })
  # A prior scores the values in `positions` (prior_densities()): values
  # that share 1 estimate once, and each constant value. A mean or sd with 1
  # value per target value is subset the same way, so each stays with its
  # value. A process has no positions and scores every value.
  if (utils::hasName(density_entry, "positions")) {
    positions <- density_entry[["positions"]]
    if (length(density_mean) == length(x)) {
      density_mean <- density_mean[positions]
    }
    hyperparameters <- lapply(hyperparameters, function(value) {
      if (length(value) == length(x)) value[positions] else value
    })
    x <- x[positions]
  }
  list(x = x, mean = density_mean, hyperparameters = hyperparameters)
}

#' Negative log-likelihood: priors, then processes (random effects), then
#' data
#'
#' The order is the order of `nll_components`, which label_nll_components()
#' names.
#'
#' @param parameters The flat parameter list. Densities name their parameters
#'   by flat name ("Fleet.survey1.log_q").
#' @param model_data The `model_data` element of initialize_fims().
#' @param model Output of model_predictions().
#' @return A list with `jnll`, `nll_components` (1 per density, then 1 per
#'   data set) and `observation_lpdf` (the log density of each observation).
#' @noRd
model_likelihood <- function(parameters, model_data, model) {
  # RTMB: lets c(x, value) keep AD values that depend on parameters.
  "c" <- RTMB::ADoverload("c")
  # Priors and processes. initialize_densities() puts priors first.
  nll_components <- numeric(0)
  for (density_entry in model_data[["densities"]]) {
    inputs <- density_inputs(density_entry, parameters, model[["population"]])
    log_density <- do.call(
      process_structures[[density_entry[["structure"]]]][["lpdf"]],
      c(list(inputs[["x"]], inputs[["mean"]]), inputs[["hyperparameters"]])
    )
    nll_components <- c(nll_components, -log_density)
  }

  # RTMB::oneStepPredict() computes OSA residuals (osa_residuals()) for the
  # observations marked with RTMB::OBS(). OBS() keys the marked data by the
  # name of the variable it is given. On the tape, a second call with the same
  # name gets the first call's values back. So the marked observations of all
  # data sets go into 1 variable.
  osa <- osa_observations(model_data[["likelihoods"]])
  osa_observed <- osa[["values"]]
  osa_observed <- RTMB::OBS(osa_observed)

  # Each data set is compared with the predicted quantity named in the data's
  # `uncertainty` column. For example "~ dlnorm(meanlog = log_catch_expected,
  # sdlog = 0.01)" compares catch with log_catch_expected (the `link`).
  observation_lpdf <- numeric(0)
  for (i in seq_along(model_data[["likelihoods"]])) {
    component <- model_data[["likelihoods"]][[i]]
    # Log scale for dlnorm, proportions for dmultinom.
    predicted <- model[["fleets"]][[component[["fleet"]]]][[component[["link"]]]]
    lpdf_arguments <- c(
      list(component[["observed"]], predicted),
      family_parameters(component, parameters)
    )
    if (!is.null(osa[["positions"]][[i]])) {
      lpdf_arguments[["osa_observed"]] <- osa_observed[osa[["positions"]][[i]]]
    }
    log_density <- do.call(
      likelihood_families[[component[["family"]]]][["lpdf"]],
      lpdf_arguments
    )
    nll_components <- c(nll_components, -sum(log_density))
    observation_lpdf <- c(
      observation_lpdf,
      if (is.matrix(log_density)) flatten_by_year(log_density) else log_density
    )
  }
  list(
    jnll = sum(nll_components),
    nll_components = nll_components,
    observation_lpdf = observation_lpdf
  )
}

#' Observations marked for OSA residuals
#'
#' Index and catch data with a normal or lognormal family are marked. Their
#' non-missing observations are joined data set by data set, then by year.
#' Each is on the scale where its density is normal (log for lognormal),
#' which the fullGaussian method of RTMB::oneStepPredict() needs.
#' Compositions are not marked, whatever their family.
#'
#' @param likelihoods The `likelihoods` element of the model data.
#' @return A list with `values`, the marked values, and `positions`, the
#'   positions in `values` of each data set's observations (NULL for a data
#'   set that is not marked).
#' @noRd
osa_observations <- function(likelihoods) {
  values <- numeric(0)
  positions <- vector("list", length(likelihoods))
  for (i in seq_along(likelihoods)) {
    component <- likelihoods[[i]]
    observed <- component[["observed"]]
    is_marked <- component[["data_type"]] %in% c("index", "catch") &&
      component[["family"]] %in% c("dlnorm", "dnorm") &&
      any(!is.na(observed))
    if (!is_marked) {
      next
    }
    observed <- observed[!is.na(observed)]
    if (component[["family"]] == "dlnorm") {
      observed <- log(observed)
    }
    positions[[i]] <- length(values) + seq_along(observed)
    values <- c(values, observed)
  }
  list(values = values, positions = positions)
}

#' A data set's family parameters
#'
#' They come from the data's uncertainty column (e.g., log_sd), unless the
#' parameter tibble has a row for them, which lets them be estimated.
#'
#' @param component 1 entry of `model_data$likelihoods`.
#' @param parameters The flat parameter list.
#' @noRd
family_parameters <- function(component, parameters) {
  values <- component[["parameters"]]
  for (name in names(component[["estimated_parameters"]])) {
    values[[name]] <- parameters[[component[["estimated_parameters"]][[name]]]]
  }
  values
}
