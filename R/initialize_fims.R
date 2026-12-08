# initialize_fims(): from the parameter tibble and the data to the inputs of
# RTMB::MakeADFun().

#' Initialize a FIMS model
#'
#' Takes the parameter tibble from setup_default_parameters() and the data,
#' and returns everything fit_fims() needs. The input checks run first. Then
#' the tibble becomes the RTMB parameters, map and random effects
#' (initialize_parameters()), the data are read by population and fleet
#' (initialize_model_data()), and priors and processes become densities
#' (initialize_densities()).
#'
#' The model type comes from the modules in the tibble. A tibble with
#' Depletion rows, as from
#' `setup_default_parameters(model_type = "SurplusProduction")`, gives a
#' surplus production model. A tibble with `LinearGammaIncrement` growth, as
#' from `setup_default_parameters(model_type = "CatchAtLength")`, gives a
#' catch-at-length model. Any other tibble gives a catch-at-age model.
#'
#' @param parameters A tibble of parameters, as from setup_default_parameters(),
#'   add_process() and add_priors(). The rows of a parameter with more than 1
#'   value are used in order of `timing`, then `age` or `length`, not in the
#'   order they appear in the tibble. So each row needs its own combination
#'   of `timing`, `age` and `length`. A catch-at-length model with 2 sexes
#'   also reads a `sex` column. A row with a sex is for that sex only, in
#'   place of the shared rows of the same label, and a row with `sex` NA is
#'   shared by both sexes.
#' @param data A FIMSFrame, or a data frame that FIMSFrame() accepts.
#' @return A list with `parameters`, `map` and `random` for
#'   RTMB::MakeADFun(), the model data (`model_data`, a list of class
#'   `strict_list` that stops with an error when code reads a name it does
#'   not have), the parameter table
#'   with the RTMB name of each row (`parameter_table`), the tibble as given
#'   (`tibble`), and the FIMSFrame (`frame`).
#' @keywords fit_fims
#' @export
#' @seealso
#' * [setup_default_parameters()]
#' * [FIMSFrame()]
#' * [fit_fims()]
#' @examples
#' \dontrun{
#' # Prepare data for FIMS model
#' data("data_big", package = "FIMS")
#' data_4_model <- FIMSFrame(data_big)
#' # Build the model inputs from the default parameters
#' parameters_list <- setup_default_parameters(data = data_4_model) |>
#'   initialize_fims(data = data_4_model)
#' }
initialize_fims <- function(parameters, data) {
  if (missing(parameters) || !tibble::is_tibble(parameters)) {
    cli::cli_abort(c(
      "x" = "The {.var parameters} argument must be a tibble.",
      "i" = "{.fn setup_default_parameters} returns the parameter tibble.",
      "i" = "Check what was given with {.code class(parameters)}."
    ))
  }
  # dplyr steps such as slice() work within groups, so a grouped tibble is
  # ungrouped first.
  parameters <- dplyr::ungroup(parameters)
  if (!methods::is(data, "FIMSFrame")) {
    data <- FIMSFrame(data)
  }
  check_model_type_matches_data(parameters, data)
  check_initialize_inputs(parameters, data)
  years <- get_start_year(data):get_end_year(data)
  # A surplus production model has no log_q or log_Fmort.
  if (parameters_model_type(parameters) %in% c("CatchAtAge", "CatchAtLength")) {
    check_fleet_parameter_sizes(parameters, length(years))
  }
  check_parameters_not_by_year(parameters)
  if (parameters_model_type(parameters) == "CatchAtLength") {
    check_parameters_not_by_length(parameters)
    check_catch_at_length_population_labels(parameters)
  } else if (parameters_model_type(parameters) == "CatchAtAge") {
    check_catch_at_age_population_labels(parameters)
  }
  check_parameter_years(parameters, years)
  model_parameters <- initialize_parameters(parameters)
  parameter_table <- model_parameters[["parameter_table"]]
  model_data <- initialize_model_data(parameters, data)
  model_data[["split_parameters"]] <- model_parameters[["splits"]]
  model_data[["densities"]] <- initialize_densities(parameter_table)
  check_random_effect_densities(
    model_parameters[["random"]], model_data[["densities"]]
  )
  model_data[["likelihoods"]] <- lapply(
    model_data[["likelihoods"]], link_estimated_family_parameters,
    parameter_names = unique(parameter_table[["name"]])
  )
  check_data_rows_read(parameter_table, model_data[["likelihoods"]])
  # Density and likelihood parameters are read by flat name, not by module.
  # as.character() gives character(0) for a model with no density
  # parameters. Assigning NULL would drop the name from the model data.
  model_data[["density_parameter_names"]] <- as.character(unique(c(
    unlist(lapply(model_data[["densities"]], function(density) {
      c(density[["hyperparameters"]], density[["mean"]][["name"]])
    })),
    unlist(lapply(model_data[["likelihoods"]], `[[`, "estimated_parameters"))
  )))
  # A parameter is used if a density reads it, or if a prior scores it.
  model_data[["used_parameter_names"]] <- as.character(unique(c(
    model_data[["density_parameter_names"]],
    unlist(lapply(model_data[["densities"]], function(density) {
      if (density[["distribution_type"]] == "prior") density[["target"]]
    }))
  )))
  # Rows with a target_label belong to a prior or process, not a module. This
  # includes a process removed from its target, whose rows
  # hold_unused_process_parameters() holds constant.
  model_data[["not_module_parameter_names"]] <- unique(c(
    model_data[["density_parameter_names"]],
    parameter_table[["name"]][!is.na(parameter_table[["target_label"]])]
  ))
  held <- hold_unused_process_parameters(
    model_parameters[["map"]], parameter_table,
    model_data[["used_parameter_names"]]
  )
  model_parameters[["map"]] <- held[["map"]]
  parameter_table <- held[["parameter_table"]]
  list(
    parameters = model_parameters[["parameters"]],
    map = model_parameters[["map"]],
    random = model_parameters[["random"]],
    model_data = strict_list(model_data),
    parameter_table = parameter_table,
    tibble = parameters,
    frame = data
  )
}

#' Stop when no data set reads a Data row
#'
#' A Data row replaces a likelihood parameter of the data set with its fleet
#' and data type (link_estimated_family_parameters()). A row with a sex is
#' read only by data of that sex. A row with sex NA is read by data of both
#' sexes together and by a sex with no row of its own. A row that matches no
#' data set, such as a misspelled label or a fleet with no data of that type,
#' would be left out of the model with no error. If estimated, it would have
#' a gradient of 0 and a singular Hessian.
#'
#' @param parameter_table The parameter table from initialize_parameters().
#' @param likelihoods The data likelihoods, linked to their Data rows.
#' @noRd
check_data_rows_read <- function(parameter_table, likelihoods) {
  read_names <- unlist(lapply(likelihoods, `[[`, "estimated_parameters"))
  # Rows with a target_label are a prior's or process's own rows.
  is_data_row <- parameter_table[["module_name"]] == "Data" &
    is.na(parameter_table[["target_label"]])
  unread_names <- setdiff(
    unique(parameter_table[["name"]][is_data_row]),
    read_names
  )
  if (length(unread_names) > 0) {
    cli::cli_abort(c(
      "x" = "No data set reads the Data row{?s} {.val {unread_names}}.",
      "i" = "A Data row sets a likelihood parameter of the data with its
      fleet and data type. Its label is the data type and the parameter, such
      as {.val index_log_sd}, and data with no fleet take fleet {.code NA}.
      A row with a {.var sex} is read only by data of that sex. A row with
      {.var sex} {.code NA} is read by data of both sexes together and by a
      sex with no row of its own.",
      "i" = "Compare the rows with the data types of each fleet:
      {.code dplyr::distinct(get_data(data), fleet, type)}."
    ))
  }
  invisible(TRUE)
}

#' Hold a process's own parameters constant when no process uses them
#'
#' A process mean, log_sd or logit_rho row whose target has no process, such
#' as the recruitment log_sd in a model without a recruitment process, does
#' not affect the model. Estimating it would leave a gradient of 0 and a
#' singular Hessian, so it is held at its starting value, with a message,
#' and is not listed in get_estimates().
#'
#' @param map The map from initialize_parameters().
#' @param parameter_table The parameter table from initialize_parameters().
#' @param used_names The flat names of the parameters a density uses.
#' @return A list with the updated `map` and `parameter_table`.
#' @noRd
hold_unused_process_parameters <- function(map, parameter_table, used_names) {
  is_unused <- parameter_table[["original_label"]] %in%
    c("expected_mean", "log_sd", "logit_rho") &
    !parameter_table[["distribution_type"]] %in% "prior" &
    !parameter_table[["name"]] %in% used_names &
    parameter_table[["estimation_type"]] != "constant"
  if (!any(is_unused)) {
    return(list(map = map, parameter_table = parameter_table))
  }
  unused_names <- unique(parameter_table[["name"]][is_unused])
  cli::cli_inform(c(
    "i" = "{.val {unused_names}} {?is/are} not used by any process, so
    {?it is/they are} held at {?its/their} starting value{?s}.",
    "i" = "Add the process back with {.fn add_process}, or set
    {.var estimation_type} to {.val constant}."
  ))
  for (rtmb_name in unique(parameter_table[["rtmb_name"]][is_unused])) {
    map[[rtmb_name]] <- factor(rep(NA, length(map[[rtmb_name]])))
  }
  parameter_table[["estimation_type"]][is_unused] <- "constant"
  parameter_table[["rtmb_level"]][is_unused] <- NA_integer_
  list(map = map, parameter_table = parameter_table)
}

#' Check the number of log_q and log_Fmort values of each fleet
#'
#' log_q has 1 value or 1 per year. log_Fmort has 1 per year.
#'
#' @inheritParams initialize_fims
#' @param n_years Number of model years.
#' @noRd
check_fleet_parameter_sizes <- function(parameters, n_years) {
  parameters <- add_process_columns(parameters)
  for (fleet in stats::na.omit(unique(parameters[["fleet"]]))) {
    # A sex's own log_q is a parameter of its own (parameter_name()), so
    # rows are counted for each sex, and for the rows shared by both.
    count <- function(label) {
      is_row <- parameters[["fleet"]] %in% fleet &
        parameters[["label"]] == label &
        parameters[["module_name"]] == "Fleet"
      counts <- table(parameters[["sex"]][is_row], useNA = "ifany")
      if (length(counts) == 0) 0 else max(counts)
    }
    n_log_q <- count("log_q")
    if (!n_log_q %in% c(1, n_years)) {
      cli::cli_abort(c(
        "x" = "Fleet {.val {fleet}} has a log_q size mismatch:
        {.val {n_log_q}} log_q value{?s}.",
        "i" = "log_q needs 1 value, or 1 value per year ({.val {n_years}}).",
        "i" = "Count the rows with {.code dplyr::count(parameters, module_name,
        fleet, label)}."
      ))
    }
    n_log_fmort <- count("log_Fmort")
    if (n_log_fmort != n_years) {
      cli::cli_abort(c(
        "x" = "Fleet {.val {fleet}} has a log_Fmort size mismatch:
        {.val {n_log_fmort}} log_Fmort value{?s}.",
        "i" = "log_Fmort needs 1 value per year ({.val {n_years}}).",
        "i" = "Count the rows with {.code dplyr::count(parameters, module_name,
        fleet, label)}."
      ))
    }
  }
  invisible(TRUE)
}

#' Stop when a parameter the model does not read by year has a timing
#'
#' The model reads initial numbers at age by age only, proportion female by
#' age only in a catch-at-age model, and growth and the stock-recruit
#' parameters as 1 value (can_vary_by_year()). Values by year would be
#' recycled against ages or years, with no error.
#'
#' @inheritParams initialize_fims
#' @noRd
check_parameters_not_by_year <- function(parameters) {
  parameters <- add_process_columns(parameters)
  # A process's or prior's own rows (with a target_label) are checked
  # against their target in initialize_densities().
  by_year <- dplyr::filter(
    parameters,
    is.na(.data[["target_label"]]),
    !is.na(.data[["timing"]]),
    !can_vary_by_year(
      .data[["label"]], .data[["module_name"]],
      parameters_model_type(parameters)
    )
  )
  if (nrow(by_year) > 0) {
    labels <- unique(paste(by_year[["module_name"]], by_year[["label"]],
      sep = "."
    ))
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows with a {.var timing}, but the
      model does not read {?it/them} by year.",
      "i" = "The model reads {.val log_init_naa} and
      {.val proportion_female} by age only, and growth, {.val log_rzero} and
      {.val logit_steep} as 1 value. Give their rows a {.var timing} of
      {.code NA}.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      module_name == \"{by_year[['module_name']][1]}\",
      label == \"{by_year[['label']][1]}\", !is.na(timing))}."
    ))
  }
  invisible(TRUE)
}

#' Stop when a catch-at-length parameter the model does not read by length
#' has a length or an age
#'
#' The model reads selectivity and retention at length and initial numbers by
#' length. It reads M, F, q and recruitment by year or as 1 value
#' (per_year()), so values by length or age would be recycled over the years,
#' with no error.
#'
#' @inheritParams initialize_fims
#' @noRd
check_parameters_not_by_length <- function(parameters) {
  parameters <- add_process_columns(parameters)
  by_length_labels <- c(
    "logit_sel_at_length", "log_init_nal_immature", "log_init_nal_mature"
  )
  # A process's or prior's own rows (with a target_label) are checked
  # against their target in initialize_densities().
  by_length <- dplyr::filter(
    parameters,
    is.na(.data[["target_label"]]),
    !is.na(.data[["length"]]) | !is.na(.data[["age"]]),
    !.data[["label"]] %in% by_length_labels
  )
  if (nrow(by_length) > 0) {
    labels <- unique(paste(by_length[["module_name"]], by_length[["label"]],
      sep = "."
    ))
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows with a {.var length} or
      {.var age}, but the catch-at-length model does not read {?it/them} by
      length.",
      "i" = "It reads {.val {by_length_labels}} by length, and the other
      parameters by year or as 1 value. Give {.val {labels}} 1 row, or 1 row
      per year, with a {.var length} and {.var age} of {.code NA}.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      module_name == \"{by_length[['module_name']][1]}\",
      label == \"{by_length[['label']][1]}\", !is.na(length) | !is.na(age))}."
    ))
  }
  invisible(TRUE)
}

# The Population labels a catch-at-length model reads for each sex: M and
# initial numbers of each maturity stage.
catch_at_length_population_labels <- c(
  "log_M", "log_M_immature", "log_init_nal_immature", "log_init_nal_mature"
)

#' Stop when the Population rows of a catch-at-length model do not have the
#' labels the model reads
#'
#' The model reads catch_at_length_population_labels. It can also read the
#' split of recruits by sex and each sex's share of spawning biomass
#' (check_catch_at_length_sexes()). Without a label it reads, it would stop
#' with an error about a missing list element, and any other Population
#' label would be left out with no error.
#'
#' @inheritParams initialize_fims
#' @noRd
check_catch_at_length_population_labels <- function(parameters) {
  parameters <- add_process_columns(parameters)
  population_labels <- parameters |>
    dplyr::filter(
      .data[["module_name"]] == "Population",
      is.na(.data[["target_label"]])
    ) |>
    dplyr::pull(.data[["label"]]) |>
    unique()
  optional_labels <- c(
    "proportion_female", "logit_proportion_female", "spawning_biomass_weight"
  )
  missing_labels <- setdiff(catch_at_length_population_labels, population_labels)
  other_labels <- setdiff(
    population_labels, c(catch_at_length_population_labels, optional_labels)
  )
  if (length(missing_labels) > 0 || length(other_labels) > 0) {
    cli::cli_abort(c(
      "x" = "A catch-at-length model reads the Population labels
      {.val {catch_at_length_population_labels}}, and can read
      {.val {optional_labels}}, but {.var parameters} has
      {.val {population_labels}}.",
      "i" = "Give rows for each label it reads, and no other Population
      labels. {.fn setup_default_parameters} with
      {.code model_type = \"CatchAtLength\"} writes them.",
      "i" = "Check the rows with {.code dplyr::filter(parameters,
      module_name == \"Population\")}."
    ))
  }
  invisible(TRUE)
}

#' Stop when the parameter tibble and the data are for different model types
#'
#' The model type comes from the modules (parameters_model_type()). Only the
#' catch-at-length model reads the catch-at-length data types (?FIMSFrame),
#' and it needs the terminal molt rows. Another model would leave those rows
#' out with no error, and FIMSFrame() takes the last model year from the
#' terminal molt rows. This runs before the other checks, as some of them
#' depend on the model type and would stop with a message that does not give
#' the cause.
#'
#' @inheritParams initialize_fims
#' @noRd
check_model_type_matches_data <- function(parameters, data) {
  model_type <- parameters_model_type(parameters)
  data_types <- unique(get_data(data)[["type"]])
  catch_at_length_types <- intersect(
    c(
      "catch_retained", "catch_discarded", "weight_at_length",
      "growth_increment", "terminal_molt_probability_at_length"
    ),
    data_types
  )
  if (model_type != "CatchAtLength" && length(catch_at_length_types) > 0) {
    cli::cli_abort(c(
      "x" = "The data have {.val {catch_at_length_types}} rows, which only a
      catch-at-length model reads, but {.var parameters} is for a
      {.val {model_type}} model.",
      "i" = "The model type comes from the modules. {.val Depletion} rows make
      a surplus production model, and {.val LinearGammaIncrement} growth makes
      a catch-at-length model, which {.fn setup_default_parameters} with
      {.code model_type = \"CatchAtLength\"} writes. For another model, leave
      these rows out of {.var data}.",
      "i" = "Count the data types with
      {.code dplyr::count(get_data(data), type)}."
    ))
  }
  if (model_type == "CatchAtLength" &&
    !"terminal_molt_probability_at_length" %in% data_types) {
    cli::cli_abort(c(
      "x" = "{.var parameters} has {.val LinearGammaIncrement} growth, which
      makes a catch-at-length model, but the data have no
      {.val terminal_molt_probability_at_length} rows.",
      "i" = "For a catch-at-length model, add
      {.val terminal_molt_probability_at_length} rows to {.var data}. For a
      catch-at-age model, use another growth module, such as {.val EWAA}.",
      "i" = "Count the data types with
      {.code dplyr::count(get_data(data), type)}."
    ))
  }
  invisible(TRUE)
}

#' Stop when a catch-at-age model has Population rows of the
#' catch-at-length model
#'
#' The catch-at-age model has no sexes and weights spawning biomass by
#' proportion_female, so it would not read spawning_biomass_weight or
#' logit_proportion_female.
#'
#' @inheritParams initialize_fims
#' @noRd
check_catch_at_age_population_labels <- function(parameters) {
  unread <- dplyr::filter(
    parameters,
    .data[["module_name"]] == "Population",
    .data[["label"]] %in%
      c("spawning_biomass_weight", "logit_proportion_female")
  )
  if (nrow(unread) > 0) {
    cli::cli_abort(c(
      "x" = "{.val {unique(unread[['label']])}} {?is a Population label/are
      Population labels} of the catch-at-length model, which a catch-at-age
      model does not read.",
      "i" = "The catch-at-age model weights spawning biomass by
      {.val proportion_female}. Remove the rows.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      module_name == \"Population\", label == \"{unread[['label']][1]}\")}."
    ))
  }
  invisible(TRUE)
}

#' Check that a parameter given by year has a row for each model year
#'
#' The model reads a parameter's values by year in order, so a missing year
#' would move every later value to the year before. A parameter with 1 row
#' has the same value in every year. Recruitment deviations
#' (log_devs or log_r) start in the 2nd model year, because recruitment in
#' the first year comes from the initial numbers at age. log_depletion also
#' starts in the 2nd model year, because depletion in the first year is the
#' initial depletion. They need their years even when no other parameter is
#' given by year. The rows of their process or prior, such as a log_sd by
#' year, start in the 2nd model year too, so each is read with the value of
#' its own year.
#'
#' @inheritParams initialize_fims
#' @param years The model years.
#' @noRd
check_parameter_years <- function(parameters, years) {
  parameters <- add_process_columns(parameters)
  parameters[["flat_label"]] <- flat_label(parameters)
  parameters[["name"]] <- parameter_name(parameters)
  is_catch_at_length <- parameters_model_type(parameters) == "CatchAtLength"
  for (name in unique(parameters[["name"]])) {
    rows <- parameters[parameters[["name"]] == name, ]
    # The values that start in the 2nd model year and the rows of their
    # process or prior, such as a process mean by year. The recruitment
    # process rows from setup_default_parameters() have no target_label, so
    # their own label, such as log_sd, is the target here. They belong to
    # log_devs or log_r (process_densities()). In CatchAtLength, recruitment
    # enters at the end of each model year, so log_r starts in the first
    # model year.
    module_name <- rows[["module_name"]][1]
    target <- dplyr::coalesce(rows[["target_label"]][1], rows[["label"]][1])
    from_second_year <- (!is_catch_at_length &&
      module_name == "Recruitment" &&
      target %in% c("log_devs", "log_r", "expected_mean", "log_sd", "logit_rho")) ||
      (module_name == "Depletion" && target == "log_depletion")
    is_second_year_value <- from_second_year &&
      is.na(rows[["target_label"]][1]) &&
      target %in% c("log_devs", "log_r", "log_depletion")
    # 1 value, with or without a timing, is the same in every year.
    if (!is_second_year_value &&
      (all(is.na(rows[["timing"]])) || nrow(rows) == 1)) {
      next
    }
    expected_years <- if (from_second_year) years[-1] else years
    given_years <- sort(unique(stats::na.omit(rows[["timing"]])))
    if (anyNA(rows[["timing"]]) ||
      !identical(as.numeric(given_years), as.numeric(expected_years))) {
      no_timing <- if (anyNA(rows[["timing"]])) ", some with no timing" else ""
      first_year <- if (from_second_year) "the 2nd model year" else "model year"
      first_year_reason <- if (!from_second_year) {
        ""
      } else if (module_name == "Recruitment") {
        " Recruitment in the first year comes from the initial numbers at age."
      } else {
        " Depletion in the first year is the initial depletion."
      }
      cli::cli_abort(c(
        "x" = "{.val {name}} has {.val {nrow(rows)}} row{?s} for the
        year{?s} {.val {given_years}}{no_timing}.",
        "i" = "It needs rows for each year from {first_year}
        {.val {expected_years[1]}} to
        {.val {expected_years[length(expected_years)]}}, with the year in
        {.var timing}.{first_year_reason}",
        "i" = "Count the rows by year with {.code dplyr::filter(parameters,
        module_name == \"{module_name}\",
        label == \"{rows[['label']][1]}\") |> dplyr::count(fleet,
        timing)}."
      ))
    }
  }
  invisible(TRUE)
}

#' Stop when a random effect has no process or prior
#'
#' The Laplace approximation integrates the joint likelihood over the random
#' effects. With no process or prior, their density is flat, and the
#' integral adds a term that depends on the data's curvature alone.
#'
#' @param random The names of the random effects from initialize_parameters().
#' @param densities The densities from initialize_densities().
#' @noRd
check_random_effect_densities <- function(random, densities) {
  targets <- vapply(densities, `[[`, character(1), "target")
  # A parameter with random and other values is split, and its random part
  # is named "<name>|random".
  no_density <- random[!sub("|random", "", random, fixed = TRUE) %in% targets]
  if (length(no_density) > 0) {
    cli::cli_abort(c(
      "x" = "{.val {no_density}} {?is a random effect/are random effects}
      with no process or prior.",
      "i" = "A random effect needs a density to integrate over. Add a
      process with {.fn add_process}, or set {.var estimation_type} to
      {.val fixed_effects} or {.val constant}.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      estimation_type == \"random_effects\")}."
    ))
  }
  invisible(TRUE)
}

#' Check the parameter tibble and data before the model is built
#'
#' @inheritParams initialize_fims
#' @noRd
check_initialize_inputs <- function(parameters, data) {
  valid_estimation_types <- c("constant", "fixed_effects", "random_effects")
  invalid_estimation_types <- parameters |>
    dplyr::filter(!.data[["estimation_type"]] %in% valid_estimation_types) |>
    dplyr::pull(.data[["estimation_type"]]) |>
    unique() |>
    stats::na.omit()
  if (length(invalid_estimation_types) > 0) {
    cli::cli_abort(c(
      "x" = "The `estimation_type` must be one of: {valid_estimation_types}.",
      "i" = "Invalid values found: {.val {invalid_estimation_types}}.",
      "i" = "Count the values with
      {.code dplyr::count(parameters, estimation_type)}."
    ))
  }

  if (!is.numeric(parameters[["value"]])) {
    cli::cli_abort(c(
      "x" = "The {.var value} column of {.var parameters} is
      {.cls {class(parameters[['value']])}}.",
      "i" = "Parameter values must be numbers.",
      "i" = "Convert it with {.code dplyr::mutate(parameters, value =
      as.numeric(value))} and check the rows that become {.code NA}."
    ))
  }

  # Only the catch-at-length model reads sex (catch_at_length_sexes()).
  model_type <- parameters_model_type(parameters)
  has_sex <- function(rows) any(!is.na(rows[["sex"]]))
  if (model_type != "CatchAtLength" &&
    (has_sex(parameters) || has_sex(get_data(data)))) {
    cli::cli_abort(c(
      "x" = "{.arg parameters} or {.arg data} has rows of 1 sex, but a
      {.val {model_type}} model does not read sex.",
      "i" = "Only a catch-at-length model has sexes. Give {.var sex} NA.",
      "i" = "Count the rows with {.code dplyr::count(parameters, sex)} and
      {.code dplyr::count(get_data(data), sex)}."
    ))
  }

  # Discard mortality is a known proportion on the natural scale with no
  # bound, so it cannot be estimated. A row with no estimation type is a
  # constant, as in initialize_parameters(). A missing value is reported by
  # check_finite_values().
  discard_mortality <- dplyr::filter(
    parameters,
    .data[["label"]] == "discard_mortality"
  )
  is_estimated <- discard_mortality[["estimation_type"]] %in%
    c("fixed_effects", "random_effects")
  is_outside_0_1 <- discard_mortality[["value"]] < 0 |
    discard_mortality[["value"]] > 1
  if (any(is_estimated) || any(is_outside_0_1, na.rm = TRUE)) {
    cli::cli_abort(c(
      "x" = "{.val discard_mortality} must be {.val constant} and between 0
      and 1.",
      "i" = "It is the proportion of discarded individuals that die, a known
      value for each fleet.",
      "i" = "Check the rows with {.code dplyr::filter(parameters,
      label == \"discard_mortality\")}."
    ))
  }
  # A Constant curve's proportion is on the natural scale with no bound, so
  # it is an input, not estimated.
  check_constant_proportions(
    dplyr::filter(
      parameters,
      .data[["module_type"]] %in% "Constant", .data[["label"]] == "proportion"
    ),
    "A {.val Constant} curve is a known selectivity or retention, such as 0
    for a sex that is never retained."
  )

  # A catch of 0 is left out of the likelihood (initialize_catch()), so an
  # estimated F in that year has nothing in the data to inform it.
  zero_catch <- get_data(data) |>
    dplyr::filter(
      .data[["type"]] %in% c("catch", "catch_retained", "catch_discarded")
    ) |>
    dplyr::group_by(.data[["fleet"]], .data[["timing"]]) |>
    dplyr::summarize(
      all_zero = all(.data[["observed"]] == 0),
      .groups = "drop"
    ) |>
    dplyr::filter(.data[["all_zero"]]) |>
    dplyr::select(dplyr::all_of(c("fleet", "timing")))
  estimated_zero_catch_fmort <- parameters |>
    dplyr::filter(
      .data[["label"]] == "log_Fmort",
      .data[["estimation_type"]] != "constant"
    ) |>
    dplyr::semi_join(zero_catch, by = c("fleet", "timing"))
  if (NROW(estimated_zero_catch_fmort) > 0) {
    zero_catch_labels <- paste(
      estimated_zero_catch_fmort[["fleet"]],
      estimated_zero_catch_fmort[["timing"]]
    )
    cli::cli_warn(c(
      "!" = "{.var log_Fmort} is estimated for the following {.var fleet} and
      {.var timing} combinations with a catch of 0: {.val {zero_catch_labels}}.",
      "i" = "A catch of 0 is left out of the likelihood, so nothing in the
      data informs fishing mortality in those years.
      {.fn setup_default_parameters} fixes {.var log_Fmort} at -200 for them.",
      "i" = "Use {.code dplyr::filter(parameters, label == 'log_Fmort',
      estimation_type != 'constant')} to find the rows."
    ))
  }

  # The surplus production model has no fleet parameters. Its fleets come
  # from the data.
  is_fleet_model <- parameters_model_type(parameters) %in%
    c("CatchAtAge", "CatchAtLength")
  fleets <- stats::na.omit(unique(parameters[["fleet"]]))
  if (length(fleets) == 0 && is_fleet_model) {
    cli::cli_abort(c(
      "x" = "No fleets found in the provided {.var parameters}.",
      "i" = "The {.var fleet} column is empty or all {.code NA}.",
      "i" = "Create {.var parameters} with {.fn setup_default_parameters},
      which fills in {.var fleet} for each fleet."
    ))
  }
  # Only fleets in the parameter tibble are in the model, so data for any
  # other fleet would be left out of the likelihood.
  data_fleets_missing <- setdiff(get_fleets(data), fleets)
  if (length(data_fleets_missing) > 0 && is_fleet_model) {
    cli::cli_abort(c(
      "x" = "The data have fleet{?s} {.val {data_fleets_missing}}, which
      {?is/are} not in {.var parameters}.",
      "i" = "Each fleet in the data needs its rows in the parameter tibble.
      The fleets in {.var parameters} are {.val {fleets}}.",
      "i" = "Check the names with {.code get_fleets(data)} and
      {.code unique(parameters[[\"fleet\"]])}."
    ))
  }
  if (is_fleet_model) {
    check_selectivity_model_type(parameters)
  }

  check_recruitment_process(parameters)

  growth <- dplyr::filter(parameters, .data[["module_name"]] == "Growth")
  if ("VonBertalanffySchnute" %in% growth[["module_type"]]) {
    validate_von_bertalanffy_schnute_growth_inputs(growth)
  }
  if ("LinearGammaIncrement" %in% growth[["module_type"]]) {
    validate_linear_gamma_increment_growth_inputs(
      growth,
      n_lengths = length(catch_at_length_lengths(data))
    )
  }
  invisible(TRUE)
}

#' Check the linear gamma increment growth rows
#'
#' The growth scale and the recruit mean length and scale must be positive,
#' because they are parameters of gamma distributions. The number of length
#' bins recruits can enter is data, so it must be a constant whole number from
#' 1 to the number of population length bins.
#'
#' @param growth The Growth rows of the parameter tibble.
#' @param n_lengths The number of population length bins.
#' @noRd
validate_linear_gamma_increment_growth_inputs <- function(growth, n_lengths) {
  check_growth_rows <- "Check the Growth rows with
    {.code dplyr::filter(parameters, module_name == \"Growth\")}."
  missing_labels <- setdiff(
    c("recruit_mean_length", "recruit_scale", "max_recruit_length_bin"),
    growth[["label"]]
  )
  if (length(missing_labels) > 0) {
    cli::cli_abort(c(
      "x" = "LinearGammaIncrement growth gives the length distribution of
      recruits, but {.val {missing_labels}} {?is/are} missing.",
      "i" = "{.fn setup_default_Growth} writes them. Give them when you write
      the Growth rows yourself.",
      "i" = check_growth_rows
    ))
  }
  for (label in c("growth_scale", "recruit_mean_length", "recruit_scale")) {
    value <- growth[["value"]][growth[["label"]] == label]
    if (!all(is.finite(value)) || any(value <= 0)) {
      cli::cli_abort(c(
        "x" = "The LinearGammaIncrement {.val {label}} is {.val {value}}.",
        "i" = "{label} must be > 0.",
        "i" = check_growth_rows
      ))
    }
  }
  max_bin_rows <- dplyr::filter(
    growth,
    .data[["label"]] == "max_recruit_length_bin"
  )
  max_bin <- max_bin_rows[["value"]]
  is_estimated <- max_bin_rows[["estimation_type"]] %in%
    c("fixed_effects", "random_effects")
  if (length(max_bin) != 1 || any(is_estimated) || !is.finite(max_bin) ||
    max_bin %% 1 != 0 || max_bin < 1 || max_bin > n_lengths) {
    cli::cli_abort(c(
      "x" = "The LinearGammaIncrement {.val max_recruit_length_bin} has
      {.val {nrow(max_bin_rows)}} row{?s} with value{?s} {.val {max_bin}}.",
      "i" = "Give 1 constant row with a whole number from 1 to the number of
      population length bins ({.val {n_lengths}}). Recruits enter the
      smallest bins up to it.",
      "i" = check_growth_rows
    ))
  }
  invisible(TRUE)
}

#' Stop when a proportion given as an input is estimated or outside 0 to 1
#'
#' @param rows The parameter rows of 1 label.
#' @param reason Why the label is an input, for the error message.
#' @noRd
check_constant_proportions <- function(rows, reason) {
  # An estimation_type of NA is constant (initialize_parameters()).
  is_valid <- rows[["value"]] >= 0 & rows[["value"]] <= 1 &
    dplyr::coalesce(rows[["estimation_type"]], "constant") == "constant"
  if (!all(is_valid %in% TRUE)) {
    label <- rows[["label"]][1]
    values <- rows[["value"]][!is_valid %in% TRUE]
    types <- unique(rows[["estimation_type"]][!is_valid %in% TRUE])
    cli::cli_abort(c(
      "x" = "{.val {label}} has values {.val {values}} with
      {.var estimation_type} {.val {types}}.",
      "i" = paste("It needs constant values between 0 and 1.", reason),
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      label == \"{label}\")}."
    ))
  }
  invisible(TRUE)
}

#' Check the von Bertalanffy-Schnute growth rows
#'
#' Both reference ages must be given, and length variability must come from
#' exactly 1 of the 2 options: the interpolation SDs or the full delta-method
#' block. L1, L2, k and the length-weight parameters must be positive, and
#' the old reference age and L2 must be above the young ones.
#'
#' @param growth The Growth rows of the parameter tibble.
#' @noRd
validate_von_bertalanffy_schnute_growth_inputs <- function(growth) {
  value <- function(label) growth[["value"]][growth[["label"]] == label]
  check_growth_rows <- "Check the Growth rows with
    {.code dplyr::filter(parameters, module_name == \"Growth\")}."
  missing_reference_labels <- setdiff(
    c("reference_age_for_length_young", "reference_age_for_length_old"),
    growth[["label"]]
  )
  if (length(missing_reference_labels) > 0) {
    cli::cli_abort(c(
      "x" = "VonBertalanffySchnute growth requires reference-age inputs, but
      {.val {missing_reference_labels}} {?is/are} missing.",
      "i" = "{.fn setup_default_parameters} writes both reference ages. Give
      both when you write the Growth rows yourself.",
      "i" = check_growth_rows
    ))
  }
  delta_method_labels <- c(
    "log_sd_mean_length_young", "log_sd_mean_length_old",
    "log_sd_growth_coefficient",
    "mean_length_young_mean_length_old_logit_corr",
    "mean_length_young_growth_coefficient_logit_corr",
    "mean_length_old_growth_coefficient_logit_corr"
  )
  interpolation_labels <- c("length_at_age_sd_young", "length_at_age_sd_old")
  sd_rows <- dplyr::filter(growth, .data[["label"]] %in% interpolation_labels)
  has_interpolation <- nrow(sd_rows) > 0
  present_delta <- intersect(delta_method_labels, growth[["label"]])
  if (length(present_delta) > 0 && length(present_delta) < length(delta_method_labels)) {
    cli::cli_abort(c(
      "x" = "VonBertalanffySchnute delta-method variability inputs are
      incomplete: {.val {setdiff(delta_method_labels, present_delta)}}
      {?is/are} missing.",
      "i" = "The delta-method option needs all 6 of
      {.val {delta_method_labels}}.",
      "i" = check_growth_rows
    ))
  }
  if (length(present_delta) == length(delta_method_labels)) {
    # The 3 correlations are a valid correlation matrix only if its
    # determinant is at least 0. The model would otherwise floor a negative
    # variance at 0 and give a length distribution with no meaning.
    correlation_value <- function(label) {
      inv_logit(-1, 1, growth[["value"]][growth[["label"]] == label][1])
    }
    young_old <- correlation_value(delta_method_labels[4])
    young_coefficient <- correlation_value(delta_method_labels[5])
    old_coefficient <- correlation_value(delta_method_labels[6])
    determinant <- 1 - young_old^2 - young_coefficient^2 -
      old_coefficient^2 + 2 * young_old * young_coefficient * old_coefficient
    if (determinant < 0) {
      cli::cli_abort(c(
        "x" = "VonBertalanffySchnute growth: the correlations of
        mean_length_young and mean_length_old
        ({.val {signif(young_old, 3)}}), mean_length_young and
        growth_coefficient ({.val {signif(young_coefficient, 3)}}), and
        mean_length_old and growth_coefficient
        ({.val {signif(old_coefficient, 3)}}) are not a valid correlation
        matrix.",
        "i" = "The correlation matrix must be positive semi-definite, so its
        determinant must be at least 0. Here it is
        {.val {signif(determinant, 3)}}.",
        "i" = check_growth_rows
      ))
    }
  }
  if (has_interpolation && length(present_delta) == length(delta_method_labels)) {
    cli::cli_abort(c(
      "x" = "VonBertalanffySchnute growth has rows for both length
      variability options: interpolation and the delta method.",
      "i" = "Use exactly 1 option. The default setup uses interpolation, with
      {.val length_at_age_sd_young} and {.val length_at_age_sd_old}. To use
      the delta method, remove those 2 rows.",
      "i" = check_growth_rows
    ))
  }
  if (!has_interpolation && length(present_delta) == 0) {
    cli::cli_abort(c(
      "x" = "VonBertalanffySchnute growth has no length variability rows.",
      "i" = "Use exactly 1 option: {.val length_at_age_sd_young} and
      {.val length_at_age_sd_old} (interpolation), or all 6 delta-method
      rows.",
      "i" = check_growth_rows
    ))
  }
  if (has_interpolation &&
    (nrow(sd_rows) != 2 || !setequal(sd_rows[["label"]], interpolation_labels) ||
      any(!is.na(sd_rows[["age"]])))) {
    cli::cli_abort(c(
      "x" = "VonBertalanffySchnute interpolation-based variability inputs are
      malformed: {.val {nrow(sd_rows)}} row{?s} with labels
      {.val {sd_rows[['label']]}} and ages {.val {sd_rows[['age']]}}.",
      "i" = "Give exactly 1 {.val length_at_age_sd_young} row and 1
      {.val length_at_age_sd_old} row, each with an {.var age} of NA. Their
      ages are the reference ages.",
      "i" = check_growth_rows
    ))
  }
  if (value("reference_age_for_length_old") <= value("reference_age_for_length_young")) {
    cli::cli_abort(c(
      "x" = "The VonBertalanffySchnute reference ages are
      {.val {value('reference_age_for_length_young')}} (young) and
      {.val {value('reference_age_for_length_old')}} (old).",
      "i" = "reference_age_for_length_old must be >
      reference_age_for_length_young.",
      "i" = check_growth_rows
    ))
  }
  for (label in c(
    "mean_length_young", "mean_length_old", "growth_coefficient",
    "length_weight_a", "length_weight_b"
  )) {
    if (!all(is.finite(value(label))) || any(value(label) <= 0)) {
      cli::cli_abort(c(
        "x" = "The VonBertalanffySchnute {.val {label}} is
        {.val {value(label)}}.",
        "i" = "{label} must be > 0.",
        "i" = check_growth_rows
      ))
    }
  }
  if (value("mean_length_old") <= value("mean_length_young")) {
    cli::cli_abort(c(
      "x" = "The VonBertalanffySchnute mean lengths are
      {.val {value('mean_length_young')}} (young) and
      {.val {value('mean_length_old')}} (old).",
      "i" = "mean_length_old must be > mean_length_young.",
      "i" = check_growth_rows
    ))
  }
  invisible(TRUE)
}

#' Stop when a selectivity or retention type does not fit the model type
#'
#' A catch-at-age model evaluates selectivity at the ages, and a
#' catch-at-length model at the length bin midpoints. LengthSpecific and
#' AgeSpecific would put values on the wrong bins in the other model type.
#' AgeSpecific is named because Logistic and DoubleLogistic also take `age`.
#'
#' @inheritParams initialize_fims
#' @noRd
check_selectivity_model_type <- function(parameters) {
  model_type <- parameters_model_type(parameters)
  if (model_type == "CatchAtAge") {
    takes_length <- vapply(selectivity_functions, function(module_function) {
      "length" %in% names(formals(module_function))
    }, logical(1))
    wrong_types <- names(selectivity_functions)[takes_length]
    value_per <- "length bin"
    evaluated_at <- "selectivity at the ages"
  } else {
    wrong_types <- "AgeSpecific"
    value_per <- "age"
    evaluated_at <- "selectivity and retention at the length bin midpoints"
  }
  mismatched <- dplyr::filter(
    parameters,
    .data[["module_name"]] %in% c("Selectivity", "Retention"),
    .data[["module_type"]] %in% wrong_types
  )
  if (nrow(mismatched) == 0) {
    return(invisible(TRUE))
  }
  allowed_types <- setdiff(names(selectivity_functions), wrong_types)
  cli::cli_abort(c(
    "x" = "Fleet {.val {mismatched[['fleet']][1]}} has
    {mismatched[['module_name']][1]} type
    {.val {mismatched[['module_type']][1]}}, which gives 1 value per
    {value_per}, but the model is {.val {model_type}}.",
    "i" = "A {.val {model_type}} model evaluates {evaluated_at}, so it can use
    {.or {.val {allowed_types}}}.",
    "i" = "Check the types with {.code dplyr::distinct(parameters,
    module_name, fleet, module_type)}."
  ))
}

#' Check that the recruitment process and its parameters agree
#'
#' @inheritParams initialize_fims
#' @noRd
check_recruitment_process <- function(parameters) {
  check_recruitment_rows <- "Check the Recruitment rows with
    {.code dplyr::filter(parameters, module_name == \"Recruitment\")}."
  process_rows <- dplyr::filter(
    parameters,
    .data[["module_name"]] == "Recruitment",
    .data[["distribution_type"]] %in% "process",
    !is.na(.data[["distribution"]])
  )
  if (nrow(process_rows) == 0) {
    process_parameter <- dplyr::filter(
      parameters,
      .data[["module_name"]] == "Recruitment",
      .data[["label"]] %in% c("log_devs", "log_r")
    )
    process_parameter_name <- unique(process_parameter[["label"]])
    if (any(process_parameter[["estimation_type"]] %in% c("fixed_effects", "random_effects"))) {
      cli::cli_abort(c(
        "x" = "Missing required inputs for recruitment process random or
        fixed effects. {.val {process_parameter_name}} is estimated, but no
        Recruitment row has a process.",
        "i" = "An estimated {.val {process_parameter_name}} needs a process.
        Set {.var distribution_type} to {.val process} and
        {.var distribution} to {.val Dnorm} on its rows and on the
        Recruitment {.val log_sd} row of the parameter tibble, or add a
        process with {.fn add_process}. Otherwise set its
        {.var estimation_type} to {.val constant}.",
        "i" = check_recruitment_rows
      ))
    }
    return(invisible(TRUE))
  }
  hyperparameter_labels <- c("expected_mean", "log_sd", "logit_rho")
  process_label <- unique(setdiff(process_rows[["label"]], hyperparameter_labels))
  if (length(process_label) == 0) {
    cli::cli_abort(c(
      "x" = "Missing required inputs for recruitment process random or
      fixed effects. The Recruitment rows with a process are
      {.val {process_rows[['label']]}} only.",
      "i" = "A recruitment process needs {.val log_devs} or {.val log_r} rows
      with an {.var estimation_type} of {.val random_effects} or
      {.val fixed_effects}. Otherwise set {.var distribution_type} and
      {.var distribution} to {.code NA} on the Recruitment rows of the
      parameter tibble.",
      "i" = check_recruitment_rows
    ))
  }
  if (all(process_rows[["estimation_type"]][!process_rows[["label"]] %in% hyperparameter_labels] %in% "constant")) {
    cli::cli_abort(c(
      "x" = "Missing required inputs for recruitment process random or
      fixed effects. {.val {process_label}} has a process, but its
      {.var estimation_type} is {.val constant}.",
      "i" = "A process needs estimated values. Set the
      {.var estimation_type} of {.val {process_label}} to
      {.val random_effects} or {.val fixed_effects}, or set
      {.var distribution_type} and {.var distribution} to {.code NA} on the
      Recruitment rows of the parameter tibble.",
      "i" = check_recruitment_rows
    ))
  }
  # Some constant deviations are allowed. The process density leaves them out
  # and warns when that matters (check_estimated_process()).
  invisible(TRUE)
}
