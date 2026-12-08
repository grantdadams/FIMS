# Densities on parameters: priors and processes

#' 1 density entry per parameter with a prior or a process
#'
#' Priors come first, as they are first in nll_components.
#'
#' @param parameter_table The `parameter_table` from initialize_parameters().
#' @return A list of densities, each with its type, target, structure, mean
#'   and hyperparameters, by flat name, and the positions and steps of the
#'   values it scores when they are not all of them or not all 1.
#' @noRd
initialize_densities <- function(parameter_table) {
  c(prior_densities(parameter_table), process_densities(parameter_table))
}

#' 1 normal density per prior
#'
#' A prior is its 2 rows, expected_mean and log_sd, with distribution_type
#' "prior" and the target's name in the model in `target_label`
#' (add_priors()). The target's own rows are not changed, so a prior can be
#' put on any parameter, including a process's own sd. A prior on a constant
#' value is still scored, so a likelihood profile, which holds the profiled
#' parameter constant, includes the prior in its objective. A process leaves
#' constant values out instead, because a constant is not a process value
#' (rule 11 in ?add_process, process_densities()).
#' @noRd
prior_densities <- function(parameter_table) {
  prior_rows <- dplyr::filter(
    parameter_table,
    .data[["distribution_type"]] %in% "prior",
    .data[["label"]] %in% c("expected_mean", "log_sd"),
    !is.na(.data[["target_label"]])
  )
  groups <- dplyr::distinct(
    prior_rows, .data[["module_name"]], .data[["fleet"]],
    .data[["target_label"]], .data[["sex"]]
  )
  lapply(seq_len(nrow(groups)), function(group) {
    module_name <- groups[["module_name"]][group]
    fleet <- groups[["fleet"]][group]
    target_label <- groups[["target_label"]][group]
    sex <- groups[["sex"]][group]
    target <- parameter_name(tibble::tibble(
      module_name = module_name, fleet = fleet, flat_label = target_label,
      sex = sex
    ))
    target_rows <- dplyr::filter(parameter_table, .data[["name"]] == target)
    if (nrow(target_rows) == 0) {
      cli::cli_abort(c(
        "x" = "The prior on {.val {target}} has no target in the model.",
        "i" = "A prior's {.var target_label} names a parameter of the same
        module and fleet. {.fn add_priors} writes priors and checks the name.",
        "i" = "Find the prior rows with {.code dplyr::filter(parameters,
        distribution_type == \"prior\")}."
      ))
    }
    # Values that share 1 estimate (time blocks, a process mean) are scored
    # once, and each constant value is scored too. Positions are in the
    # parameter's own order (by column).
    shared_key <- dplyr::if_else(
      target_rows[["estimation_type"]] == "constant",
      paste0("row_", seq_len(nrow(target_rows))),
      paste(target_rows[["rtmb_name"]], target_rows[["rtmb_level"]])
    )
    positions <- value_position(target_rows, shape_parameter(target_rows))
    rows <- dplyr::filter(
      prior_rows,
      .data[["module_name"]] == .env[["module_name"]],
      .data[["fleet"]] %in% .env[["fleet"]],
      .data[["target_label"]] == .env[["target_label"]],
      .data[["sex"]] %in% .env[["sex"]]
    )
    name_of <- function(label) rows[["name"]][rows[["label"]] == label][1]
    check_density_parameter_rows(rows, target_rows, target)
    # A prior with a mean or sd for each value needs the same mean and sd on
    # the values that share 1 estimate, as only the first of them is scored.
    differs_in_estimate <- function(label) {
      prior_values <- rows[["value"]][rows[["label"]] == label]
      length(prior_values) == nrow(target_rows) &&
        any(tapply(prior_values, shared_key, dplyr::n_distinct) > 1)
    }
    if (differs_in_estimate("expected_mean") || differs_in_estimate("log_sd")) {
      cli::cli_abort(c(
        "x" = "Some values of {.val {target}} share 1 estimate (such as a time
        block, from {.var map_group}), but its prior gives them different
        means or sds.",
        "i" = "Give the values that share an estimate the same mean and sd, or
        give a mean for 1 value only, with {.code NA} for the other values.",
        "i" = "Count the rows in each shared estimate with
        {.code dplyr::filter(parameters, label == \"{target_label}\") |>
        dplyr::count(fleet, map_group)}."
      ))
    }
    # A prior mean on 1 row with a year, age or length scores only the value
    # it matches. If that value shares 1 estimate with other values, such as
    # a time block, the estimate is scored once, at its first position.
    mean_rows <- dplyr::filter(rows, .data[["label"]] == "expected_mean")
    scored_positions <- positions[!duplicated(shared_key)]
    if (nrow(mean_rows) == 1 &&
      (!is.na(mean_rows[["timing"]]) || !is.na(mean_rows[["age"]]) ||
        !is.na(mean_rows[["length"]]))) {
      matches_row <- (is.na(mean_rows[["timing"]]) |
        target_rows[["timing"]] %in% mean_rows[["timing"]]) &
        (is.na(mean_rows[["age"]]) |
          target_rows[["age"]] %in% mean_rows[["age"]]) &
        (is.na(mean_rows[["length"]]) |
          target_rows[["length"]] %in% mean_rows[["length"]])
      if (!any(matches_row)) {
        prior_index <- c(
          year = mean_rows[["timing"]], age = mean_rows[["age"]],
          length = mean_rows[["length"]]
        )
        prior_index <- prior_index[!is.na(prior_index)]
        prior_where <- paste(names(prior_index), prior_index)
        cli::cli_abort(c(
          "x" = "The prior on {.val {target}} is for {prior_where}, which
          {.val {target}} does not have.",
          "i" = "A prior on 1 value needs the year, age or length of a row of
          the target, such as a model year.",
          "i" = "Compare them with {.code dplyr::filter(parameters,
          label == \"{target_label}\" | target_label == \"{target_label}\")}."
        ))
      }
      matched_keys <- unique(shared_key[matches_row])
      scored_positions <- positions[match(matched_keys, shared_key)]
    }
    prior_transformation <- unique(
      stats::na.omit(rows[["prior_transformation"]])
    )
    density_entry <- list(
      distribution_type = "prior",
      target = target,
      positions = scored_positions,
      structure = "iid",
      mean = list(kind = "parameter", name = name_of("expected_mean")),
      hyperparameters = list(log_sd = name_of("log_sd"))
    )
    if (length(prior_transformation) > 0) {
      density_entry[["prior_transformation"]] <- prior_transformation[1]
    }
    density_entry
  })
}

#' 1 density per process
#'
#' Target rows have `distribution_type` "process". Their hyperparameters are
#' rows labeled expected_mean, log_sd and logit_rho with the target's label
#' in `target_label`. The recruitment process rows from
#' setup_default_parameters() have no target_label: their log_sd belongs to
#' log_devs or log_r.
#'
#' The mean of the density is the expected_mean parameter if there is one.
#' Otherwise it comes from the process mean tables for log_devs and log_r
#' (recruitment_process_means) and log_depletion (depletion_process_means),
#' or is 0 (deviations, random walks).
#'
#' Constant values of the target are left out of the density, whatever their
#' `distribution_type`. A constant is a value held fixed, such as
#' `AgeSpecific` selectivity at its oldest age or log_Fmort at -200 in a year
#' with no catch. It is neither data nor a process value, so it is not scored,
#' and the density is that of the process seen only at the estimated values.
#' `positions` then index the estimated values, and an AR1 process or random
#' walk steps across the constant ones (`steps`, process_steps()). Positions
#' are left out when every value is estimated, and steps when every step is 1.
#' @noRd
process_densities <- function(parameter_table) {
  hyperparameter_labels <- c("expected_mean", "log_sd", "logit_rho")
  is_process <- parameter_table[["distribution_type"]] %in% "process"
  targets <- dplyr::filter(
    parameter_table,
    is_process & !.data[["label"]] %in% hyperparameter_labels
  )
  densities <- list()
  for (target in unique(targets[["name"]])) {
    rows <- dplyr::filter(targets, .data[["name"]] == target)
    label <- rows[["label"]][1]
    # Every row of the target, whatever its distribution_type, so every
    # constant value is left out.
    target_rows <- dplyr::filter(parameter_table, .data[["name"]] == target)
    distribution <- unique(stats::na.omit(rows[["distribution"]]))
    if (length(distribution) > 0 && !distribution %in% "Dnorm") {
      cli::cli_abort(c(
        "x" = "The process on {.val {target}} is {.val {distribution}}.",
        "i" = "Only {.val Dnorm} processes and priors are implemented.",
        "i" = "Check the {.var distribution} column with
        {.code dplyr::filter(parameters, distribution_type == \"process\")}."
      ))
    }
    process_structure <- unique(stats::na.omit(rows[["re_structure"]]))
    if (length(process_structure) == 0) {
      process_structure <- "iid"
    }
    # A process's own rows name their target in target_label. The 1
    # exception is the default recruitment process from
    # setup_default_parameters(), whose log_sd row has no target_label and
    # belongs to log_devs or log_r.
    is_hyperparameter <- is_process &
      parameter_table[["label"]] %in% hyperparameter_labels &
      parameter_table[["module_name"]] == rows[["module_name"]][1] &
      parameter_table[["fleet"]] %in% rows[["fleet"]][1] &
      parameter_table[["sex"]] %in% rows[["sex"]][1] &
      (parameter_table[["target_label"]] %in% label |
        (is.na(parameter_table[["target_label"]]) &
          parameter_table[["module_name"]] == "Recruitment" &
          label %in% names(recruitment_process_means)))
    hyperparameter_rows <- dplyr::filter(parameter_table, is_hyperparameter)
    check_density_parameter_rows(hyperparameter_rows, target_rows, target)
    check_estimated_process(target_rows, hyperparameter_rows, target)
    hyperparameters <- dplyr::distinct(
      hyperparameter_rows, .data[["label"]], .data[["name"]]
    )
    hyperparameter_name <- stats::setNames(
      hyperparameters[["name"]], hyperparameters[["label"]]
    )
    if (is.na(hyperparameter_name["log_sd"])) {
      cli::cli_abort(c(
        "x" = "The process on {.val {target}} has no {.val log_sd} row.",
        "i" = "Every process needs a {.val log_sd} row whose
        {.var target_label} is the target. {.fn add_process} adds it.",
        "i" = "Find the process rows with {.code dplyr::filter(parameters,
        distribution_type == \"process\")}."
      ))
    }
    if (process_structure == "ar1" && is.na(hyperparameter_name["logit_rho"])) {
      cli::cli_abort(c(
        "x" = "The AR1 process on {.val {target}} has no {.val logit_rho}
        row.",
        "i" = "An AR1 process needs a {.val logit_rho} row whose
        {.var target_label} is the target. {.fn add_process} adds it.",
        "i" = "Find the process rows with {.code dplyr::filter(parameters,
        distribution_type == \"process\")}."
      ))
    }
    process_means <- c(recruitment_process_means, depletion_process_means)
    density_mean <- if (!is.na(hyperparameter_name["expected_mean"])) {
      list(kind = "parameter", name = hyperparameter_name[["expected_mean"]])
    } else if (!is.null(process_means[[label]]) &&
      process_means[[label]] != "zero") {
      list(kind = "derived", name = process_means[[label]])
    } else {
      list(kind = "zero")
    }
    density_entry <- list(
      distribution_type = "process",
      target = target,
      structure = process_structure,
      mean = density_mean,
      hyperparameters = as.list(hyperparameter_name[intersect(
        c("log_sd", "logit_rho"), names(hyperparameter_name)
      )])
    )
    is_estimated <- target_rows[["estimation_type"]] != "constant"
    if (!all(is_estimated)) {
      position <- value_position(target_rows, shape_parameter(target_rows))
      density_entry[["positions"]] <- sort(position[is_estimated])
    }
    if (process_structure %in% c("ar1", "rw")) {
      density_entry[["steps"]] <- process_steps(
        target_rows, is_estimated, target
      )
    }
    densities[[length(densities) + 1]] <- density_entry
  }
  densities
}

#' Steps from each estimated value of an AR1 process or random walk to the
#' next
#'
#' The differences of their years, ages or length bin positions, from the 1
#' index column that varies. A gap of constant values, or years 2 apart,
#' counts as more than 1 step.
#'
#' @param target_rows Every row of the target, sorted by year, age and
#'   length.
#' @param is_estimated Which rows are not constant.
#' @param target The target's name, for messages.
#' @return The steps, or NULL when every step is 1.
#' @noRd
process_steps <- function(target_rows, is_estimated, target) {
  index_columns <- unname(process_index_columns)
  varies <- vapply(
    index_columns,
    function(column) dplyr::n_distinct(target_rows[[column]], na.rm = TRUE) > 1,
    logical(1)
  )
  # Values by year and age or length have no single order to step along.
  if (sum(varies) > 1) {
    dimension_label <- if ("length" %in% index_columns[varies]) "length" else "age"
    cli::cli_abort(c(
      "x" = "The AR1 process or random walk on {.val {target}} has values
      that vary by year and by {dimension_label}.",
      "i" = "An AR1 process or random walk varies by year or by
      {dimension_label}, not both. Use {.code (1 | {dimension_label}:year)}
      for an iid process by {dimension_label} and year.",
      "i" = "Count the rows by fleet, year and {dimension_label} with
      {.code dplyr::filter(parameters, module_name ==
      \"{target_rows[['module_name']][1]}\", label ==
      \"{target_rows[['original_label']][1]}\") |> dplyr::count(fleet,
      timing, {dimension_label})}."
    ))
  }
  if (!any(varies)) {
    return(NULL)
  }
  varying_column <- index_columns[varies]
  index <- target_rows[[varying_column]]
  # Length bins can differ in width, e.g., a wide last bin, so a step is 1
  # bin, not 1 bin width.
  if (varying_column == "length") {
    index <- match(index, sort(unique(index)))
  }
  steps <- diff(index[is_estimated])
  if (all(steps == 1)) {
    return(NULL)
  }
  steps
}

#' Check that a process has enough estimated values for what it estimates
#'
#' With every value constant, the process informs only its own
#' hyperparameters. When the values equal the mean, e.g., deviations fixed at
#' 0, an estimated sd goes to 0 and the objective is unbounded. With 1
#' estimated value, an estimated mean fits it exactly and an estimated sd or
#' rho has nothing to inform it, so the sd can go to 0. The same holds when
#' each estimated value has its own estimated mean (blocks of 1 value). With
#' its mean, sd and rho all constant, a process on 1 estimated value is
#' allowed.
#'
#' Constant values are left out of the process, so they do not inform its
#' estimated mean, sd or rho, and it warns. With every hyperparameter
#' constant, leaving them out adds only a constant to the objective, so it
#' does not warn.
#' @param rows Every row of the target.
#' @param hyperparameter_rows The expected_mean, log_sd and logit_rho rows of
#'   the process, in the order of `rows` when they have 1 row per value.
#' @param target The target's name.
#' @noRd
check_estimated_process <- function(rows, hyperparameter_rows, target) {
  is_estimated <- rows[["estimation_type"]] != "constant"
  n_estimated <- sum(is_estimated)
  estimated_hyperparameters <- hyperparameter_rows |>
    dplyr::filter(.data[["estimation_type"]] != "constant") |>
    dplyr::pull(.data[["label"]]) |>
    unique()
  count_process_rows <- "Count the rows with {.code dplyr::filter(parameters,
    distribution_type == \"process\") |> dplyr::count(module_name, fleet,
    label, estimation_type)}."
  if (n_estimated == 0) {
    cli::cli_abort(c(
      "x" = "The process on {.val {target}} has no estimated values.",
      "i" = "A process needs estimated values ({.val random_effects} or
      {.val fixed_effects}). On constant values it cannot inform the
      estimates, and an estimated process sd can go to 0. Estimate the
      values or remove the process.",
      "i" = "Check the estimation types with
      {.code dplyr::distinct(parameters, module_name, fleet, label,
      estimation_type)}."
    ))
  }
  if (n_estimated == 1 && length(estimated_hyperparameters) > 0) {
    cli::cli_abort(c(
      "x" = "The process on {.val {target}} has 1 estimated value and
      estimates {.val {estimated_hyperparameters}}.",
      "i" = "A process leaves constant values out of its density. With 1
      estimated value, an estimated mean fits it exactly and an estimated sd
      or rho has nothing to inform it, so the sd can go to 0.",
      "i" = "Estimate at least 2 values, or hold
      {.val {estimated_hyperparameters}} constant.",
      "i" = count_process_rows
    ))
  }
  # A mean with 1 row per value gives each value its block: values that
  # share 1 estimated mean (the same rtmb_level). A constant mean is known,
  # so its value informs the sd. check_density_parameter_rows() has checked
  # that the mean rows are in the order of `rows`.
  mean_rows <- dplyr::filter(
    hyperparameter_rows, .data[["label"]] == "expected_mean"
  )
  estimated_spread <- intersect(
    c("log_sd", "logit_rho"), estimated_hyperparameters
  )
  if (n_estimated > 1 && length(estimated_spread) > 0 &&
    nrow(mean_rows) == nrow(rows)) {
    has_estimated_mean <- mean_rows[["estimation_type"]] != "constant"
    block <- mean_rows[["rtmb_level"]][is_estimated]
    if (all(has_estimated_mean[is_estimated]) && !anyDuplicated(block)) {
      cli::cli_abort(c(
        "x" = "The process on {.val {target}} estimates a mean for each of
        its {n_estimated} estimated values and estimates
        {.val {estimated_spread}}.",
        "i" = "Each estimated mean fits its 1 value exactly, so an estimated
        sd or rho has nothing to inform it and the sd can go to 0.",
        "i" = "Use blocks with at least 2 estimated values, or hold
        {.val log_sd} and {.val logit_rho} constant.",
        "i" = count_process_rows
      ))
    }
  }
  n_constant <- nrow(rows) - n_estimated
  if (n_constant > 0 && length(estimated_hyperparameters) > 0) {
    cli::cli_warn(c(
      "!" = "{n_constant} of the {nrow(rows)} values of {.val {target}} are
      constant. The process leaves them out, so they do not inform its
      estimated {.val {estimated_hyperparameters}}.",
      "i" = "Constant values are known values, not draws from the process.",
      "i" = count_process_rows
    ))
  }
  invisible(TRUE)
}

#' Stop unless a prior's or process's own parameter has 1 value or 1 per
#' target value
#'
#' A mean or sd with more than 1 value is read value by value with the
#' target's values, so it needs the target's rows: the same timing and, for a
#' target by age or length, the same age or length. Other rows would be
#' recycled, or read with the value of another year, age or length.
#'
#' @param rows The density's own rows (expected_mean, log_sd, logit_rho), in
#'   the parameter table's order (by timing, then age or length).
#' @param target_rows Every row of the target, in the same order.
#' @param target The target's flat name.
#' @noRd
check_density_parameter_rows <- function(rows, target_rows, target) {
  for (name in unique(rows[["name"]])) {
    parameter_rows <- dplyr::filter(rows, .data[["name"]] == .env[["name"]])
    is_matched <- nrow(parameter_rows) == 1 ||
      (identical(
        as.numeric(parameter_rows[["timing"]]),
        as.numeric(target_rows[["timing"]])
      ) &&
        identical(
          as.numeric(parameter_rows[["age"]]),
          as.numeric(target_rows[["age"]])
        ) &&
        identical(
          as.numeric(parameter_rows[["length"]]),
          as.numeric(target_rows[["length"]])
        ))
    if (is_matched) {
      next
    }
    target_years <- unique(stats::na.omit(target_rows[["timing"]]))
    target_timing <- if (length(target_years) == 0) {
      "It has no values by year."
    } else {
      cli::format_inline(
        "Its values are for the years {.val {min(target_years)}} to
        {.val {max(target_years)}}."
      )
    }
    cli::cli_abort(c(
      "x" = "{.val {name}} has {.val {nrow(parameter_rows)}} rows that do not
      match the {.val {nrow(target_rows)}} value{?s} of {.val {target}} by
      year, age and length.",
      "i" = "A process or prior mean, sd or rho needs 1 row, or 1 row for
      each value of its target with the same {.var timing}, {.var age} and
      {.var length}.
      {target_timing}",
      "i" = "Compare the rows by year with {.code dplyr::filter(parameters,
      module_name == \"{parameter_rows[['module_name']][1]}\") |>
      dplyr::count(fleet, label, timing)}."
    ))
  }
  invisible(TRUE)
}

#' Use an estimated family parameter when the tibble has a row for it
#'
#' A data likelihood's parameters (e.g., log_sd) come from the data's
#' uncertainty column. A tibble row with module_name "Data", the fleet, and
#' label "<data type>_<parameter>" (e.g., "index_log_sd") replaces it, so it
#' can be estimated. Data with no fleet, such as growth increments, take a
#' row with fleet NA. A data set of 1 sex reads the row of its sex, or else
#' the row with `sex` NA, as module parameters do (parameters_for_sex()).
#'
#' @param component 1 entry of `model_data$likelihoods`.
#' @param parameter_names The flat parameter names.
#' @noRd
link_estimated_family_parameters <- function(component, parameter_names) {
  sex <- if (utils::hasName(component, "sex")) component[["sex"]] else NA
  for (name in names(component[["parameters"]])) {
    # The row of the data's sex, then the row with sex NA, named as
    # initialize_parameters() names them.
    candidate_names <- parameter_name(tibble::tibble(
      module_name = "Data", fleet = component[["fleet"]],
      flat_label = paste(component[["data_type"]], name, sep = "_"),
      sex = c(sex, NA_character_)
    ))
    found_names <- intersect(candidate_names, parameter_names)
    if (length(found_names) > 0) {
      component[["estimated_parameters"]][[name]] <- found_names[1]
    }
  }
  component
}
