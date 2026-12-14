# Calling modules
#
# Each module family keeps a lookup table at the bottom of its own file
# (selectivity_functions in R/selectivity.R, and so on). A table maps the
# `module_type` in the parameter tibble to the R function for it. The
# function's arguments are named after the parameter labels, so the model can
# call it with that module's parameters. The helpers here call a module, and
# evaluate an at-age module in every year.

#' Call a module function with its parameters
#'
#' @param functions A module lookup table, e.g., `selectivity_functions`.
#' @param module_type The module type, e.g., "Logistic".
#' @param ... Inputs that are not parameters, e.g., `age`.
#' @param parameters Named list of the module's parameters.
#' @return What the module function returns: 1 value per element of its
#'   first input in `...`.
#' @noRd
call_module <- function(functions, module_type, ..., parameters = list()) {
  module_function <- functions[[module_type]]
  if (is.null(module_function)) {
    cli::cli_abort(c(
      "x" = "There is no function for module type {.val {module_type}}.",
      "i" = "The module types in this family are {.val {names(functions)}}.",
      "i" = "Check the module types with
      {.code dplyr::distinct(parameters, module_name, fleet, module_type)}."
    ))
  }
  # List the expected and given labels, where R would say only "argument is
  # missing" or "unused argument". A parameter with a default, such as the
  # logit_asymptote of Logistic, can be left out.
  module_formals <- formals(module_function)
  parameter_names <- setdiff(names(module_formals), ...names())
  has_default <- vapply(
    module_formals[parameter_names],
    function(default) !identical(default, quote(expr = )),
    logical(1)
  )
  required_names <- parameter_names[!has_default]
  if (
    !all(required_names %in% names(parameters)) ||
      !all(names(parameters) %in% parameter_names)
  ) {
    given <- if (length(parameters) == 0) {
      "no labels"
    } else {
      cli::format_inline("{.val {names(parameters)}}")
    }
    optional <- if (any(has_default)) {
      cli::format_inline(", and can take {.val {parameter_names[has_default]}}")
    } else {
      ""
    }
    cli::cli_abort(c(
      "x" = "Module type {.val {module_type}} has the parameters
      {.val {required_names}}{optional}, but the parameter tibble gives
      {given}.",
      "i" = "Give rows for each required label, and no labels outside this
      list.",
      "i" = "Check the rows with {.code dplyr::filter(parameters,
      module_type == \"{module_type}\")}."
    ))
  }
  inputs <- list(...)
  output <- do.call(module_function, c(inputs, parameters))
  # A module returns 1 value per element of its first input: 1 per age for
  # an at-age module, and 1 for a module whose first input is a single
  # number, such as recruitment. R would recycle a wrong number of values
  # into the model without an error.
  if (length(inputs) > 0 && length(output) != length(inputs[[1]])) {
    n_output <- length(output)
    n_needed <- length(inputs[[1]])
    first_input <- names(inputs)[1]
    cli::cli_abort(c(
      "x" = "Module type {.val {module_type}} returned {.val {n_output}}
      value{?s}.",
      "i" = "It needs 1 value per element of {.arg {first_input}}
      ({.val {n_needed}}).",
      "i" = "Check what its function in the family's lookup table returns,
      such as {.code selectivity_functions} in {.file R/selectivity.R}."
    ))
  }
  output
}

#' Evaluate an at-age module in every year
#'
#' Parameters that vary by year are matrices with 1 row per year
#' (initialize_fims() stores them that way). Others have the same value in
#' every year. If no parameter varies by year, the module is evaluated once.
#'
#' @inheritParams call_module
#' @param ages Ages in years.
#' @param n_years Number of model years.
#' @return Matrix, years by ages.
#' @noRd
evaluate_by_year <- function(
  functions,
  module_type,
  ages,
  parameters,
  n_years
) {
  # RTMB: lets `x[i, ] <- value` store AD values in a plain matrix.
  "[<-" <- RTMB::ADoverload("[<-")
  module_function <- functions[[module_type]]
  module_inputs <- if (is.null(module_function)) {
    character(0)
  } else {
    names(formals(module_function))
  }
  grid_name <- if ("length" %in% module_inputs) {
    "length"
  } else if ("size" %in% module_inputs) {
    "size"
  } else {
    "age"
  }
  call_at_grid <- function(year_parameters) {
    do.call(
      call_module,
      c(
        list(functions, module_type),
        stats::setNames(list(ages), grid_name),
        list(parameters = year_parameters)
      )
    )
  }
  is_by_year <- vapply(parameters, is.matrix, logical(1))
  if (!any(is_by_year)) {
    at_age <- call_at_grid(parameters)
    return(RTMB::matrix(at_age, n_years, length(ages), byrow = TRUE))
  }
  by_year <- matrix(0, n_years, length(ages))
  for (year in seq_len(n_years)) {
    year_parameters <- lapply(parameters, function(value) {
      if (is.matrix(value)) value[year, ] else value
    })
    by_year[year, ] <- call_at_grid(year_parameters)
  }
  by_year
}

#' A value that is either the same in every year or 1 per year, as a vector
#' with 1 value per year
#'
#' initialize_fims() checks the number of values, with
#' check_fleet_parameter_sizes().
#'
#' @param value The parameter values.
#' @param n_years Number of model years.
#' @noRd
per_year <- function(value, n_years) {
  rep_len(as.vector(value), n_years)
}

#' Can the model take 1 value of this parameter per year?
#'
#' Module parameters evaluated with evaluate_by_year() or per_year() can.
#' Growth, the stock-recruit parameters, and the depletion model's growth
#' rate, carrying capacity, shape and initial depletion cannot, because the
#' model reads them as 1 value, nor can the recruit size parameters, discard
#' mortality and spawning biomass weights of a catch-at-length model.
#' Initial numbers at age or length cannot, because the model reads them by
#' age or length only. Proportion female can vary by year only in a
#' catch-at-length model, where it splits each year's recruits by sex. A
#' catch-at-age model reads it by age.
#'
#' @param label The parameter labels.
#' @param module_name The modules they belong to.
#' @param model_type The model type, from parameters_model_type().
#' @return TRUE or FALSE for each label.
#' @noRd
can_vary_by_year <- function(label, module_name, model_type) {
  module_name != "Growth" &
    !(module_name == "Depletion" & !label %in% c("log_depletion", "log_sd")) &
    !(label == "proportion_female" & model_type != "CatchAtLength") &
    !label %in%
      c(
        "log_rzero",
        "logit_steep",
        "log_init_naa",
        "log_init_nal_immature",
        "log_init_nal_mature",
        "log_recruit_alpha",
        "log_recruit_beta",
        "max_recruit_length_bin",
        "discard_mortality",
        "spawning_biomass_weight"
      )
}
