# add_process() and add_priors(): blocks, processes by year, age, or length,
# and priors, written into the parameter tibble. The formula forms are listed in
# the add_process() help page.
#
# The helpers only write rows. initialize_fims() builds the map and the
# densities from the tibble, so a hand-edited tibble works the same way.
# Columns used: map_group (rows with the same integer share 1 estimate),
# re_structure (iid, ar1, rw on the target rows) and target_label (on the
# hyperparameter rows expected_mean, log_sd and logit_rho).
#
# Estimation status: "not_estimated" is accepted as another name for
# "constant", and `estimation_status` for `estimation_type`. Both are
# written as estimation_type.

#' Add blocks or a process to 1 parameter
#'
#' Rules:
#' 1. The left side of the formula is the target `label`, keyed by
#'    `module_name` and `fleet`.
#' 2. 1 call per target. A second call is an error.
#' 3. Formula variables are the target's index columns: `year` (from
#'    `timing`), `age`, and `length`. A random term groups by `year`, `age`,
#'    `length`, `age:year`, or `length:year`.
#' 4. With no random term, the fixed term says which rows share 1 estimate.
#'    With a random term, it defines the `expected_mean` the process values
#'    vary around, and each estimated row is its own process value.
#' 5. `estimation_type` of the target's rows, or of its estimated rows when
#'    some are constant: "random_effects" (integrated, the default with a
#'    random term) or "fixed_effects" (penalized).
#' 6. `sd` and `rho` are lists with `value` and `estimation_type`.
#' 7. For `rw()`, the first estimated row (usually the first year or the
#'    first age) is a fixed effect and there is no `expected_mean`.
#' 8. Rows that share 1 estimate start from the mean of their values. With a
#'    random term, each `expected_mean` starts from the mean of the estimated
#'    values in its block, and the process values keep their own starting
#'    values.
#' 9. A constant row, e.g., `log_Fmort` at -200 in a year with no catch or
#'    the oldest age of `AgeSpecific` selectivity, is not part of the
#'    process. The process keeps it constant and leaves it out of its
#'    density, whatever its `distribution_type`. An AR1 process or random
#'    walk steps across it. Across k steps the random walk SD is
#'    sd * sqrt(k), and the AR1 correlation is rho^k with conditional SD
#'    sd * sqrt((1 - rho^(2k)) / (1 - rho^2)). k is the difference of the
#'    years, the ages or the length bin numbers. `initialize_fims()` warns
#'    when a process with constant rows estimates its mean, sd or rho,
#'    because the constant rows do not inform them. Blocks with no random
#'    term cannot mix constant and estimated rows.
#' 10. A process with only 1 estimated value must hold its mean, sd and rho
#'    constant. An iid or AR1 process is then a penalty on that value. A
#'    random walk on 1 value has no density term. A process that estimates its
#'    sd or rho also needs a block with at least 2 estimated values, because
#'    a mean estimated for 1 value fits it exactly.
#' 11. A prior ([add_priors()]) still scores a constant value, so a
#'    likelihood profile, which holds the profiled value constant, keeps the
#'    prior. A profile over a process value leaves that value out of the
#'    process. `input[["map"]]` cannot change which values of a process are
#'    constant. Change `estimation_type` in the parameter tibble instead.
#'
#' @details
#' The formula describes 1 parameter, the target. Its right side has a fixed
#' term, a random term, or both:
#' - `log_q ~ cut(year, c(-Inf, 10, 20, Inf))`: 3 time blocks.
#' - `inflection_point ~ cut(year, c(-Inf, 15, Inf)) + ar1(1 | year)`: an AR1
#'   process around 2 block means.
#' - `log_q ~ 1 + (1 | year)`: an iid process around 1 mean.
#' - `log_M ~ cut(age, c(-Inf, 1, Inf)) + (1 | age:year)`: an iid process by
#'   age and year.
#' - `log_q ~ rw(1 | year)`: a random walk.
#' - `logit_sel_at_age ~ rw(1 | age)`: a random walk from each age to the next,
#'   for `AgeSpecific` selectivity. `(1 | age)` and `ar1(1 | age)` give iid
#'   and AR1 processes by age, and `(1 | length)`, `ar1(1 | length)`, and
#'   `rw(1 | length)` do the same by length.
#'
#' These breaks fit data with years 1 to 30, as in `data_big`. When the data
#' use calendar years, `year` is a calendar year, e.g.,
#' `cut(year, c(-Inf, 2000, Inf))`.
#'
#' A random term by age is for a target with 1 row per age and no years, such
#' as `logit_sel_at_age` or `log_init_naa`. A target that also varies by year,
#' such as the default `log_M`, is an error. Use `(1 | age:year)` for an iid
#' process by age and year. With `estimation_type = "fixed_effects"` and a
#' constant sd, a random walk by age is a smoothness penalty on the
#' differences between neighboring ages. A penalty with weight w,
#' `w * sum(diff(x)^2) / 2`, equals the negative log density of a random walk
#' with sd = 1 / sqrt(w), up to a constant.
#'
#' On `logit_sel_at_age` the process is on the logit scale. GMACS, the
#' size-structured model used for Alaska crab assessments, penalizes
#' differences in log selectivity instead. The 2 are close where selectivity
#' is small. Near 1, logit differences are large and log differences are
#' near 0, so the logit penalty flattens the curve more.
#'
#' On `log_init_naa` the plus group is part of the process, so the step from
#' the age before it into the plus group is penalized like any other step. A
#' small sd pulls the numbers at those 2 ages toward each other.
#'
#' An estimated process SD on `logit_sel_at_age` needs selectivity that is
#' not near 1 at most ages. Near 1, the data hardly inform the logit values,
#' so the SD and those values can drift together. Then hold the SD constant,
#' e.g., `sd = list(value = 0.5, estimation_type = "constant")`.
#'
#' @param parameters The parameter tibble.
#' @param formula `target ~ fixed term + random term`. See Details for the
#'   forms.
#' @param module_name,fleet Which module the target belongs to.
#' @param estimation_type,estimation_status Estimation type of the target's
#'   rows when there is a random term, or of its estimated rows when some are
#'   constant.
#' @param sd,rho Starting value and estimation type of the process SD (on the
#'   natural scale, > 0) and AR1 correlation (between -1 and 1).
#' @return The parameter tibble with the target's rows replaced and the
#'   process's hyperparameter rows added.
#' @keywords setup_default_parameters
#' @export
#' @examples
#' \dontrun{
#' parameters <- setup_default_parameters(FIMSFrame(data_big))
#' # An AR1 process on survey catchability
#' parameters |>
#'   add_process(log_q ~ 1 + ar1(1 | year),
#'     module_name = "Fleet", fleet = "survey1"
#'   )
#' # Fishing mortality in 2 time blocks
#' parameters |>
#'   add_process(log_Fmort ~ cut(year, c(-Inf, 15, Inf)),
#'     module_name = "Fleet", fleet = "fleet1"
#'   )
#' # Smooth age-specific survey selectivity: a penalized random walk by age.
#' # The oldest age stays constant and is left out of the random walk. The
#' # other ages can settle below it, and log_q then takes up the scale.
#' parameters |>
#'   dplyr::filter(!(module_name == "Selectivity" & fleet == "survey1")) |>
#'   dplyr::bind_rows(
#'     setup_default_Selectivity(
#'       data = FIMSFrame(data_big), fleet = "survey1",
#'       module_type = "AgeSpecific"
#'     )
#'   ) |>
#'   add_process(logit_sel_at_age ~ rw(1 | age),
#'     module_name = "Selectivity", fleet = "survey1",
#'     estimation_type = "fixed_effects",
#'     sd = list(value = 0.5, estimation_type = "constant")
#'   )
#' }
add_process <- function(parameters,
                        formula,
                        module_name,
                        fleet = NA_character_,
                        estimation_type = "random_effects",
                        estimation_status = NULL,
                        sd = list(value = 1, estimation_type = "fixed_effects"),
                        rho = list(value = 0, estimation_type = "fixed_effects")) {
  if (!is.null(estimation_status)) {
    estimation_type <- estimation_status
  }
  estimation_type <- standard_estimation_type(estimation_type)
  sd[["estimation_type"]] <- hyperparameter_estimation_type(sd)
  rho[["estimation_type"]] <- hyperparameter_estimation_type(rho)
  parameters <- add_process_columns(parameters)
  process <- check_process(
    parameters, formula, module_name, fleet, estimation_type, sd, rho
  )
  write_process(parameters, process, estimation_type, sd, rho)
}

#' Check a process request and find the rows it writes
#'
#' Stops with a message for any request the model cannot fit. The checks
#' need the target's rows by year and the time block of each row, so this
#' also returns them for write_process().
#'
#' @inheritParams add_process
#' @return A list with the `target` label, `is_target` (its rows in
#'   `parameters`), the parsed `formula_terms`, the target's `rows` (1 per
#'   year when the formula uses year) and the `group` (time block) of each
#'   row.
#' @noRd
check_process <- function(parameters, formula, module_name, fleet,
                          estimation_type, sd, rho) {
  formula_terms <- parse_process_formula(formula)
  # The sd is written as log(sd) and rho as logit_rho, which are finite only
  # for an sd above 0 and a rho between -1 and 1. They are checked only when
  # the formula uses them.
  random_term <- formula_terms[["random"]]
  if (!is.null(random_term) &&
    (!is_single_number(sd[["value"]]) || sd[["value"]] <= 0)) {
    cli::cli_abort(c(
      "x" = "The process sd is {.val {sd[['value']]}}.",
      "i" = "The sd must be 1 number > 0, because it is written as log_sd.",
      "i" = "Give it as {.code sd = list(value = 0.5)}."
    ))
  }
  if (identical(random_term[["structure"]], "ar1") &&
    (!is_single_number(rho[["value"]]) || abs(rho[["value"]]) >= 1)) {
    cli::cli_abort(c(
      "x" = "The process rho is {.val {rho[['value']]}}.",
      "i" = "rho must be 1 number between -1 and 1, because it is written
      as logit_rho.",
      "i" = "Give it as {.code rho = list(value = 0.5)}."
    ))
  }
  target <- formula_terms[["target"]]
  is_target <- target_rows(parameters, target, module_name, fleet)
  old_rows <- dplyr::filter(parameters, is_target)
  check_new_target(old_rows, target)

  # Some values constant and some estimated (e.g., log_Fmort in years with no
  # catch). Blocks would estimate the constant ones. A process keeps them
  # constant (see process_densities()). When every value is constant (e.g.,
  # the default log_M), the call is a request to estimate them.
  if (is.null(random_term) &&
    any(old_rows[["estimation_type"]] == "constant") &&
    any(old_rows[["estimation_type"]] != "constant")) {
    cli::cli_abort(c(
      "x" = "{.val {target}} has some constant values and some estimated.",
      "i" = "Blocks would estimate the constant values. A process (a random
      term) keeps them constant.",
      "i" = "Count the values by estimation type with
      {.code dplyr::filter(parameters, label == \"{target}\") |>
      dplyr::count(fleet, estimation_type)}."
    ))
  }
  if (has_prior(parameters, target, module_name, unique(old_rows[["fleet"]]))) {
    cli::cli_abort(c(
      "x" = "{.val {target}} has a prior, so it cannot also take a process.",
      "i" = "Add the process first, then put priors on its parameters, e.g.,
      {.code {target}_log_sd ~ normal(...)}."
    ))
  }
  variables <- c(formula_terms[["fixed_variables"]], formula_terms[["random_variables"]])
  uses_age <- "age" %in% variables
  uses_length <- "length" %in% variables
  # A formula in age or length only (e.g., age blocks on log_init_naa) keeps
  # the rows as they are. A formula in year needs 1 row per year.
  rows <- old_rows
  if ("year" %in% variables) {
    if (!can_vary_by_year(target, module_name)) {
      cli::cli_abort(c(
        "x" = "{.val {target}} is not indexed by year in the model.",
        "i" = "It can take blocks or a process by age or length only, e.g.,
        {.code {target} ~ cut(age, c(-Inf, 5, Inf))}."
      ))
    }
    rows <- expand_by_year(
      old_rows, all_years(parameters),
      keep_age = uses_age, keep_length = uses_length
    )
  }
  group <- evaluate_fixed_term(
    formula_terms[["fixed"]], rows, environment(formula)
  )
  if (!uses_age && all(!is.na(rows[["age"]])) && length(unique(group)) > 1) {
    cli::cli_inform(c(
      "i" = "{.val {target}} varies by age. The formula has no age term, so
      each block shares 1 value across ages."
    ))
  }
  if (!uses_length && all(!is.na(rows[["length"]])) && length(unique(group)) > 1) {
    cli::cli_inform(c(
      "i" = "{.val {target}} varies by length. The formula has no length term,
      so each block shares 1 value across lengths."
    ))
  }

  process <- list(
    target = target, is_target = is_target, formula_terms = formula_terms,
    rows = rows, group = group
  )
  if (is.null(formula_terms[["random"]])) {
    return(process)
  }
  process_structure <- formula_terms[["random"]][["structure"]]
  random_grouping <- formula_terms[["random"]][["grouping"]]
  if (random_grouping %in% c("age", "length") &&
    "year" %in% formula_terms[["fixed_variables"]]) {
    cli::cli_abort(c(
      "x" = "{.val {target}} has a process by {random_grouping}, so it cannot
      have a fixed term in year.",
      "i" = "A process by {random_grouping} is for a target with 1 row per
      {random_grouping} and no years.",
      "i" = "Use a fixed term in {random_grouping}, e.g., blocks made with
      {.code cut({random_grouping}, breaks)}."
    ))
  }
  has_age <- all(!is.na(rows[["age"]]))
  has_length <- all(!is.na(rows[["length"]]))
  if (random_grouping == "year" && (has_age || has_length)) {
    dimension_label <- if (has_age) "age" else "length"
    cli::cli_abort(c(
      "x" = "{.code (1 | year)} on {.val {target}}, which varies by
      {dimension_label} and year, would share 1 random effect across
      {dimension_label}s.",
      "i" = "Use {.code (1 | {dimension_label}:year)}.",
      "i" = "Count the rows by year and {dimension_label} with
      {.code dplyr::filter(parameters, label == \"{target}\") |>
      dplyr::count(timing, {dimension_label})}."
    ))
  }
  if ((random_grouping %in% c("age", "age:year") && !has_age) ||
    (random_grouping %in% c("length", "length:year") && !has_length)) {
    dimension_label <- if (random_grouping %in% c("age", "age:year")) {
      "age"
    } else {
      "length"
    }
    suggested_grouping <- if (has_age) {
      "age"
    } else if (has_length) {
      "length"
    } else {
      "year"
    }
    suggested_term <- if (process_structure == "iid") {
      paste0("(1 | ", suggested_grouping, ")")
    } else {
      paste0(process_structure, "(1 | ", suggested_grouping, ")")
    }
    cli::cli_abort(c(
      "x" = "{.val {target}} does not vary by {dimension_label}.",
      "i" = "Use {.code {suggested_term}}.",
      "i" = "Check the columns of {.val {target}} with
      {.code dplyr::filter(parameters, label == \"{target}\")}."
    ))
  }
  if (random_grouping %in% c("age", "length") &&
    (any(!is.na(rows[["timing"]])) ||
      anyDuplicated(rows[[random_grouping]]) > 0)) {
    has_one_row_per_value <- anyDuplicated(rows[[random_grouping]]) == 0
    cli::cli_abort(c(
      "x" = "{.val {target}} has a {.var timing} or more than 1 row per
      {random_grouping}, so it cannot take a process by {random_grouping}.",
      "i" = "A process by {random_grouping} needs 1 row per {random_grouping}
      and no years ({.var timing} of {.code NA}). Use
      {.code (1 | {random_grouping}:year)} for an iid process by
      {random_grouping} and year.",
      "i" = if (has_one_row_per_value) {
        "It has 1 row per {random_grouping}. If it does not vary by year, set
        its {.var timing} to {.code NA}."
      },
      "i" = "Count the rows by fleet, year and {random_grouping} with
      {.code dplyr::filter(parameters, module_name == \"{module_name}\",
      label == \"{target}\") |> dplyr::count(fleet, timing,
      {random_grouping})}."
    ))
  }
  if (process_structure == "rw" && length(unique(group)) > 1) {
    cli::cli_abort(c(
      "x" = "A random walk has no mean, so it cannot have fixed blocks.",
      "i" = "Use {.code {target} ~ rw(1 | {random_grouping})} or a mean with an
      AR1 or iid process."
    ))
  }
  # The density leaves constant values out, so a block of only constant
  # values would have a mean that nothing informs.
  is_constant <- rows[["estimation_type"]] == "constant"
  if (process_structure != "rw" && any(!is_constant) &&
    !all(group %in% group[!is_constant])) {
    cli::cli_abort(c(
      "x" = "A block of {.val {target}} has only constant values.",
      "i" = "A process leaves constant values out of its density, so the mean
      of that block would not be estimable. Every block needs an estimated
      value.",
      "i" = "Compare the blocks with the estimation types with
      {.code dplyr::filter(parameters, module_name == \"{module_name}\",
      label == \"{target}\") |> dplyr::count(fleet, timing, age,
      estimation_type)}."
    ))
  }
  if (estimation_type == "fixed_effects" && sd[["estimation_type"]] != "constant") {
    cli::cli_warn(c(
      "!" = "The process on {.val {target}} is penalized (fixed effects) and
      its sd is estimated.",
      "i" = "The penalized objective is unbounded as the sd goes to 0."
    ))
  }
  process
}

#' Write the rows of a checked process request into the parameter tibble
#'
#' Time blocks alone become rows that share 1 estimate through `map_group`.
#' A random term makes the target's rows the process values and adds the
#' process's own rows (log_sd, expected_mean, logit_rho).
#'
#' @inheritParams add_process
#' @param process The output of check_process().
#' @return The parameter tibble with the target's rows replaced and the
#'   process's own rows added.
#' @noRd
write_process <- function(parameters, process, estimation_type, sd, rho) {
  target <- process[["target"]]
  rows <- process[["rows"]]
  group <- process[["group"]]
  # Each block starts from the mean of its rows' values, so the rows that
  # share 1 estimate start from the same value.
  block_mean <- stats::ave(rows[["value"]], group)

  if (is.null(process[["formula_terms"]][["random"]])) {
    # Fixed only: rows in the same group share 1 estimate.
    rows[["estimation_type"]] <- "fixed_effects"
    rows[["map_group"]] <- shared_groups(group)
    rows[["value"]] <- block_mean
    return(replace_rows(parameters, process[["is_target"]], rows))
  }

  process_structure <- process[["formula_terms"]][["random"]][["structure"]]
  random_grouping <- process[["formula_terms"]][["random"]][["grouping"]]
  # Constant rows stay constant when some rows are estimated (see
  # process_densities()). When every row is constant, the call is a request
  # to estimate them all.
  is_constant <- rows[["estimation_type"]] == "constant"
  if (all(is_constant)) {
    is_constant[] <- FALSE
  }
  rows[["estimation_type"]][!is_constant] <- estimation_type
  rows[["map_group"]] <- NA_integer_
  rows[["distribution_type"]] <- "process"
  rows[["distribution"]] <- "Dnorm"
  rows[["re_structure"]] <- process_structure
  if (process_structure == "rw") {
    # A random walk has no mean, so its first estimated value has no density
    # term. As a random effect it would be improper, so it is a fixed effect.
    # A penalized walk (all fixed effects) is then a penalty on the
    # differences only, and the data determine the level.
    index <- rows[[process_index_columns[[random_grouping]]]]
    is_first <- !is_constant & index == min(index[!is_constant])
    rows[["estimation_type"]][is_first] <- "fixed_effects"
  }
  # Each expected_mean starts from the mean of the estimated values in its
  # block, as the density uses only those.
  estimated_value <- dplyr::if_else(is_constant, NA_real_, rows[["value"]])
  process_mean <- stats::ave(
    estimated_value, group,
    FUN = function(block_values) mean(block_values, na.rm = TRUE)
  )

  template <- dplyr::slice(rows, 1) |>
    dplyr::mutate(
      age = NA_real_, length = NA_real_, timing = NA_real_,
      estimation_type = "fixed_effects",
      map_group = NA_integer_, re_structure = NA_character_,
      target_label = target, distribution_type = "process",
      distribution = "Dnorm"
    )
  hyperparameters <- list(
    dplyr::mutate(template,
      label = "log_sd", value = log(sd[["value"]]),
      estimation_type = sd[["estimation_type"]]
    )
  )
  if (process_structure != "rw") {
    hyperparameters[[2]] <- rows |>
      dplyr::mutate(
        label = "expected_mean", value = process_mean,
        estimation_type = "fixed_effects",
        map_group = shared_groups(group),
        re_structure = NA_character_, target_label = target
      )
  }
  if (process_structure == "ar1") {
    hyperparameters[[3]] <- dplyr::mutate(template,
      label = "logit_rho",
      value = logit(-1, 1, rho[["value"]]),
      estimation_type = rho[["estimation_type"]]
    )
  }
  replace_rows(
    parameters, process[["is_target"]],
    dplyr::bind_rows(rows, hyperparameters)
  )
}

#' Add a normal prior on 1 parameter
#'
#' `log_q ~ normal(mean = log(0.5), sd = 0.2)`. The mean and sd are written as
#' constant expected_mean and log_sd rows whose `target_label` is the
#' parameter's name in the model. A prior on a parameter with 1 value per year,
#' age, or length applies to each value. Values that share 1 estimate, such as
#' a time block, are scored once, so the prior's weight does not depend on how
#' many years share the estimate. Constant values are scored too, which adds a
#' constant to the objective but does not change the estimates.
#'
#' The mean and sd can use the target's `year`, `age` and `length`. Give the
#' mean 1 value per row, or `NA` on every row but 1 to score only that value,
#' e.g., `mean = dplyr::if_else(year == 1982, 0.27, NA_real_)`. The sd is 1
#' number, or 1 value per row with `NA` on the same rows. If that value
#' shares 1 estimate with other values, the estimate is scored once.
#' `initialize_fims()` stops when the year, age or length of a prior on 1
#' value is not one of the target's.
#'
#' Any parameter can take a prior, named as the model names it:
#' - A module parameter by its tibble label, such as `logit_steep` or
#'   `log_q`.
#' - A growth parameter estimated on a log or logit scale by that label, such
#'   as `log_mean_length_young ~ normal(mean = log(280), sd = 0.1)`, so the
#'   prior's scale is the one the label says. An estimated `mean_length_old`
#'   is `log_difference_mean_length_old`, the log of `mean_length_old -
#'   mean_length_young`.
#' - A process's own parameter by its flat name, such as `log_q_log_sd` for
#'   the sd of a process on `log_q`, and the recruitment `log_sd` as `log_sd`.
#' - An estimated likelihood parameter by its Data label, such as
#'   `index_log_sd`.
#'
#' @inheritParams add_process
#' @param formula `target ~ normal(mean = , sd = )`, with the mean and sd on
#'   the scale of the left side. `exp(target) ~ normal(...)` puts the prior
#'   on `exp(target)`, such as M for `log_M`. `inv_logit(target) ~
#'   normal(...)` puts it on the inverse logit of the target, between 0 and 1,
#'   such as selectivity for `logit_sel_at_length`. The transform is written
#'   to the `prior_transformation` column. The prior has no Jacobian term, so
#'   it is a penalty on the transformed value, not a prior density on the
#'   target.
#' @return The parameter tibble with the prior's rows added.
#' @keywords setup_default_parameters
#' @export
#' @examples
#' \dontrun{
#' parameters <- setup_default_parameters(FIMSFrame(data_big)) |>
#'   dplyr::mutate(estimation_type = dplyr::if_else(
#'     label == "logit_steep", "fixed_effects", estimation_type
#'   ))
#' # A normal prior on steepness, on the logit scale it is estimated on
#' parameters |>
#'   add_priors(logit_steep ~ normal(mean = logit(0.2, 1, 0.75), sd = 0.5),
#'     module_name = "Recruitment"
#'   )
#' }
add_priors <- function(parameters,
                       formula,
                       module_name,
                       fleet = NA_character_) {
  parameters <- add_process_columns(parameters)
  left_side <- formula[[2]]
  prior_transformation <- NA_character_
  if (is.call(left_side)) {
    transformation <- deparse(left_side[[1]])
    if (!transformation %in% c("exp", "inv_logit") ||
      length(left_side) != 2 || !is.name(left_side[[2]])) {
      cli::cli_abort(c(
        "x" = "The left side of the prior is {.code {deparse(left_side)}}.",
        "i" = "It must be the target, such as {.code log_M}, or 1 transform
        of it: {.code exp(log_M)} or {.code inv_logit(logit_sel_at_length)}.",
        "i" = "Give it as {.code exp(log_M) ~ normal(mean = 0.27, sd = 0.01)}."
      ))
    }
    prior_transformation <- transformation
    left_side <- left_side[[2]]
  }
  target <- as.character(left_side)
  prior <- formula[[3]]
  if (!is.call(prior) || !identical(prior[[1]], as.name("normal"))) {
    cli::cli_abort(c(
      "x" = "The prior is {.code {deparse(prior)}}.",
      "i" = "Only {.code normal(mean = , sd = )} priors are implemented."
    ))
  }
  # Match the arguments as R would, so normal(log(0.5), 0.2) works too.
  prior_arguments <- as.list(match.call(function(mean, sd) NULL, prior))[-1]
  is_target_row <- prior_target_rows(parameters, target, module_name, fleet)
  target_rows <- dplyr::slice(parameters, which(is_target_row))
  # The mean and sd may name variables from where the formula was written, or
  # the target's year, age, or length columns.
  row_data <- list(
    year = target_rows[["timing"]],
    age = target_rows[["age"]],
    length = target_rows[["length"]]
  )
  prior_mean <- eval(
    prior_arguments[["mean"]], row_data, environment(formula)
  )
  prior_sd <- eval(
    prior_arguments[["sd"]], row_data, environment(formula)
  )
  # 1 sd applies to every value the mean gives.
  if (length(prior_mean) > 1 && is_single_number(prior_sd)) {
    prior_sd <- dplyr::if_else(is.na(prior_mean), NA_real_, prior_sd)
  }
  has_prior_row <- !is.na(prior_mean)
  is_vector_prior <- is.numeric(prior_mean) && is.numeric(prior_sd) &&
    length(prior_mean) > 1 &&
    length(prior_mean) == nrow(target_rows) &&
    length(prior_sd) == nrow(target_rows) &&
    identical(is.na(prior_mean), is.na(prior_sd)) &&
    sum(has_prior_row) %in% c(1L, nrow(target_rows)) &&
    all(is.finite(prior_mean[has_prior_row])) &&
    all(is.finite(prior_sd[has_prior_row]) & prior_sd[has_prior_row] > 0)
  if (length(prior_mean) > 1 && !is_vector_prior) {
    n_rows <- nrow(target_rows)
    cli::cli_abort(c(
      "x" = "The prior mean and sd of {.val {target}} do not give 1 value
      per row.",
      "i" = "Give the mean 1 finite value for each of the {n_rows} rows of
      {.val {target}}, or {.code NA} on every row but 1. Give the sd as 1
      number > 0, or as 1 value per row with {.code NA} on the same rows.",
      "i" = "Count the rows with {.code dplyr::filter(parameters, label ==
      \"{target}\") |> dplyr::count(fleet, timing, age, length)}."
    ))
  }
  if (!is_vector_prior && !is_single_number(prior_mean)) {
    cli::cli_abort(c(
      "x" = "The prior mean of {.val {target}} is
      {.code {deparse(prior_arguments[['mean']])}}.",
      "i" = "The prior mean must be 1 number, on the scale of
      {.val {target}}.",
      "i" = "Give it as {.code {target} ~ normal(mean = 0, sd = 0.5)}."
    ))
  }
  # The prior sd is written as its log, which is finite only above 0.
  if (!is_vector_prior && (!is_single_number(prior_sd) || prior_sd <= 0)) {
    cli::cli_abort(c(
      "x" = "The prior sd of {.val {target}} is
      {.code {deparse(prior_arguments[['sd']])}}.",
      "i" = "The prior sd must be 1 number > 0.",
      "i" = "Give it as {.code {target} ~ normal(mean = 0, sd = 0.5)}."
    ))
  }
  target_fleets <- unique(parameters[["fleet"]][is_target_row])
  if (has_prior(parameters, target, module_name, target_fleets)) {
    cli::cli_abort(c(
      "x" = "{.val {target}} already has a prior.",
      "i" = "Use 1 call per target."
    ))
  }
  # A prior on every value keeps 1 row per shared estimate (below), so the
  # rows that share an estimate need the same mean and sd. Otherwise all but
  # 1 would be dropped with no error.
  shared_group <- target_rows[["map_group"]]
  is_shared <- is_vector_prior & !is.na(shared_group) & has_prior_row
  differs_in_group <- tapply(
    prior_mean[is_shared], shared_group[is_shared], dplyr::n_distinct
  ) > 1 | tapply(
    prior_sd[is_shared], shared_group[is_shared], dplyr::n_distinct
  ) > 1
  if (any(differs_in_group)) {
    cli::cli_abort(c(
      "x" = "Some rows of {.val {target}} share 1 estimate (a time block,
      from {.var map_group}), but the prior gives them different means or
      sds.",
      "i" = "Give the rows that share an estimate the same mean and sd, or
      give a mean on 1 row only, with {.code NA} on the other rows.",
      "i" = "Find the shared rows with {.code dplyr::filter(parameters,
      label == \"{target}\") |> dplyr::count(fleet, map_group)}."
    ))
  }
  if (is_vector_prior) {
    # A prior on every value keeps 1 row per shared estimate. A prior on 1
    # value keeps its row, even when that value shares an estimate with an
    # earlier one. prior_densities() then scores the shared estimate once.
    keep_row <- has_prior_row &
      (sum(has_prior_row) == 1 | is.na(target_rows[["map_group"]]) |
        !duplicated(target_rows[["map_group"]]))
    prior_mean <- prior_mean[keep_row]
    prior_sd <- prior_sd[keep_row]
    template <- dplyr::slice(target_rows, which(keep_row)) |>
      dplyr::mutate(
        estimation_type = "constant",
        map_group = NA_integer_, re_structure = NA_character_,
        target_label = target, distribution_type = "prior",
        distribution = "Dnorm",
        prior_transformation = .env[["prior_transformation"]]
      )
  } else {
    template <- dplyr::slice(target_rows, 1) |>
      dplyr::mutate(
        age = NA_real_, length = NA_real_, timing = NA_real_,
        estimation_type = "constant",
        map_group = NA_integer_, re_structure = NA_character_,
        target_label = target, distribution_type = "prior",
        distribution = "Dnorm",
        prior_transformation = .env[["prior_transformation"]]
      )
  }
  dplyr::bind_rows(
    parameters,
    dplyr::mutate(template, label = "expected_mean", value = prior_mean),
    dplyr::mutate(template, label = "log_sd", value = log(prior_sd))
  )
}

#' The tibble rows a prior's target names
#'
#' See add_priors() for how targets are named. A target that has its own
#' iid or AR1 process (e.g., log_devs) cannot also take a prior. A random
#' walk has no mean of its own, so its values can still take a prior.
#' @noRd
prior_target_rows <- function(parameters, target, module_name, fleet) {
  in_module <- parameters[["module_name"]] == module_name &
    (is.na(fleet) | parameters[["fleet"]] %in% fleet)
  is_prior_row <- parameters[["distribution_type"]] %in% "prior" &
    !is.na(parameters[["target_label"]])
  is_target <- in_module & flat_label(parameters) == target & !is_prior_row
  if (module_name == "Growth") {
    is_target <- growth_prior_target(parameters, target, in_module)
  }
  check_target_rows(parameters, is_target, target, module_name, fleet)
  hyperparameter_labels <- c("expected_mean", "log_sd", "logit_rho")
  if (any(parameters[["distribution_type"]][is_target] %in% "process") &&
    !all(parameters[["re_structure"]][is_target] %in% "rw") &&
    !any(parameters[["label"]][is_target] %in% hyperparameter_labels)) {
    cli::cli_abort(c(
      "x" = "{.val {target}} has a process, so it cannot also take a prior.",
      "i" = "Put a prior on the process's parameters instead, e.g.,
      {.code {target}_log_sd ~ normal(...)}."
    ))
  }
  is_target
}

#' The Growth rows a prior's target names, on the scale they are estimated on
#'
#' A growth parameter estimated on a log, logit or log-difference scale is
#' named with that prefix (log_mean_length_young). The tibble label alone is
#' an error, so the scale of the prior's mean and sd is never guessed.
#' @noRd
growth_prior_target <- function(parameters, target, in_module) {
  growth <- dplyr::filter(parameters, in_module, is.na(.data[["target_label"]]))
  growth_type <- unique(stats::na.omit(growth[["module_type"]]))
  working_scale <- growth_modules[[growth_type]][["working_scale"]](growth)
  model_label <- dplyr::if_else(
    is.na(working_scale), growth[["label"]],
    paste(working_scale, growth[["label"]], sep = "_")
  )
  is_transformed_label <- growth[["label"]] == target & !is.na(working_scale)
  if (any(is_transformed_label)) {
    target_scale <- working_scale[is_transformed_label][1]
    cli::cli_abort(c(
      "x" = "{.val {target}} is estimated on the {target_scale} scale.",
      "i" = "Give the prior on that scale, e.g.,
      {.code {target_scale}_{target} ~ normal(mean = , sd = )}."
    ))
  }
  in_module & is.na(parameters[["target_label"]]) &
    parameters[["label"]] %in% growth[["label"]][model_label == target]
}

# Helpers ----------------------------------------------------------------------

#' Is a value 1 finite number?
#' @noRd
is_single_number <- function(value) {
  is.numeric(value) && length(value) == 1 && is.finite(value)
}

#' "not_estimated" is another name for "constant"
#' @noRd
standard_estimation_type <- function(estimation_type) {
  dplyr::if_else(estimation_type == "not_estimated", "constant", estimation_type)
}

#' The estimation type of a process hyperparameter (sd or rho), from its
#' list's estimation_status or estimation_type, with fixed effects by default
#' @noRd
hyperparameter_estimation_type <- function(settings) {
  estimation_type <- if (!is.null(settings[["estimation_status"]])) {
    settings[["estimation_status"]]
  } else if (!is.null(settings[["estimation_type"]])) {
    settings[["estimation_type"]]
  } else {
    "fixed_effects"
  }
  standard_estimation_type(estimation_type)
}

#' Split a process formula into its target, fixed term and random term
#' @noRd
parse_process_formula <- function(formula) {
  if (length(formula) != 3) {
    cli::cli_abort(c(
      "x" = "The formula has no target on the left.",
      "i" = "Write it as {.code log_q ~ cut(year, c(-Inf, 10, Inf))}."
    ))
  }
  right_terms <- split_plus(formula[[3]])
  is_random <- vapply(right_terms, is_random_term, logical(1))
  if (sum(is_random) > 1) {
    cli::cli_abort(c(
      "x" = "The formula has {sum(is_random)} random terms.",
      "i" = "Use 1 random term per parameter."
    ))
  }
  fixed <- right_terms[!is_random]
  if (length(fixed) > 1) {
    cli::cli_abort(c(
      "x" = "Additive fixed terms (e.g., {.code cut(age) + cut(year)}) need a
      design matrix, not a map, and are not supported.",
      "i" = "Use an interaction ({.code :})."
    ))
  }
  fixed <- if (length(fixed) == 0) 1 else fixed[[1]]
  random <- if (any(is_random)) parse_random_term(right_terms[[which(is_random)]])
  list(
    target = as.character(formula[[2]]),
    fixed = fixed,
    fixed_variables = all.vars(fixed),
    random = random,
    random_variables = if (!is.null(random)) strsplit(random[["grouping"]], ":")[[1]]
  )
}

#' The terms of a formula side joined by `+`, as a list
#' @noRd
split_plus <- function(formula_part) {
  if (is.call(formula_part) && identical(formula_part[[1]], as.name("+"))) {
    return(c(split_plus(formula_part[[2]]), split_plus(formula_part[[3]])))
  }
  list(formula_part)
}

#' Is a formula term a random term: `(1 | g)`, `ar1(1 | g)` or `rw(1 | g)`?
#' @noRd
is_random_term <- function(formula_term) {
  if (!is.call(formula_term)) {
    return(FALSE)
  }
  as.character(formula_term[[1]]) %in% c("(", "ar1", "rw")
}

# The tibble column that each grouping variable of a random term indexes.
# `year` is the `timing` column. Any other variable is its own column.
process_index_columns <- c(year = "timing", age = "age", length = "length")

#' (1 | year) gives iid, ar1(1 | year) AR1, and rw(1 | year) a random walk,
#' and the same by age or length
#' @noRd
parse_random_term <- function(formula_term) {
  process_structure <- switch(as.character(formula_term[[1]]),
    "(" = "iid",
    ar1 = "ar1",
    rw = "rw"
  )
  bar <- formula_term[[2]]
  if (!is.call(bar) || !identical(bar[[1]], as.name("|")) ||
    !identical(bar[[2]], 1)) {
    cli::cli_abort(c(
      "x" = "The random term {.code {deparse(formula_term)}} is not understood.",
      "i" = "Write random terms as {.code (1 | year)}, {.code ar1(1 | year)} or
      {.code rw(1 | year)}."
    ))
  }
  random_grouping <- paste(deparse(bar[[3]]), collapse = "")
  groupings <- c(names(process_index_columns), "age:year", "length:year")
  if (!random_grouping %in% groupings) {
    cli::cli_abort(c(
      "x" = "The random term groups by {.val {random_grouping}}.",
      "i" = "Random terms group by {.or {.val {groupings}}}."
    ))
  }
  if (process_structure != "iid" &&
    !random_grouping %in% names(process_index_columns)) {
    dimension_label <- sub(":year$", "", random_grouping)
    cli::cli_abort(c(
      "x" = "{.code {process_structure}()} groups by
      {.val {random_grouping}}.",
      "i" = "An AR1 process or random walk varies by year or by
      {dimension_label}, not both.",
      "i" = "Use {.code (1 | {random_grouping})} for an iid process by
      {dimension_label} and year."
    ))
  }
  list(structure = process_structure, grouping = random_grouping)
}

#' The tibble rows of a process's target, by label, module and fleet
#' @noRd
target_rows <- function(parameters, target, module_name, fleet) {
  is_target <- parameters[["label"]] == target &
    parameters[["module_name"]] == module_name &
    (is.na(fleet) | parameters[["fleet"]] %in% fleet) &
    is.na(parameters[["target_label"]])
  check_target_rows(parameters, is_target, target, module_name, fleet)
  is_target
}

#' Stop when a target names no rows, or rows in more than 1 fleet when no
#' fleet is given
#' @noRd
check_target_rows <- function(parameters, is_target, target, module_name,
                              fleet) {
  if (!any(is_target)) {
    where <- if (is.na(fleet)) module_name else c(module_name, fleet)
    cli::cli_abort(c(
      "x" = "There are no {.val {target}} rows for {.val {where}}.",
      "i" = "Check the label, {.arg module_name} and {.arg fleet}, e.g., with
      {.code dplyr::distinct(parameters, module_name, fleet, label)}."
    ))
  }
  target_fleets <- unique(stats::na.omit(parameters[["fleet"]][is_target]))
  if (is.na(fleet) && length(target_fleets) > 1) {
    cli::cli_abort(c(
      "x" = "{.val {target}} is in more than 1 fleet: {.val {target_fleets}}.",
      "i" = "Give {.arg fleet}."
    ))
  }
  invisible(is_target)
}

#' Does a target already have a prior?
#'
#' @param fleets The fleets of the target's rows (NA for a population
#'   module).
#' @noRd
has_prior <- function(parameters, target, module_name, fleets) {
  any(
    parameters[["distribution_type"]] %in% "prior" &
      parameters[["target_label"]] %in% target &
      parameters[["module_name"]] == module_name &
      parameters[["fleet"]] %in% fleets
  )
}

#' Stop when a target already has a process, prior or blocks
#' @noRd
check_new_target <- function(rows, target) {
  has_structure <- !is.na(rows[["distribution_type"]]) |
    !is.na(rows[["map_group"]]) | !is.na(rows[["re_structure"]])
  if (any(has_structure)) {
    cli::cli_abort(c(
      "x" = "{.val {target}} already has a process, prior or blocks.",
      "i" = "Use 1 call per target."
    ))
  }
}

#' Every year from the first to the last `timing` in the tibble
#' @noRd
all_years <- function(parameters) {
  timing <- stats::na.omit(parameters[["timing"]])
  seq(min(timing), max(timing))
}

#' 1 row per year (and per age or length, when the formula uses them),
#' keeping values
#' @noRd
expand_by_year <- function(rows, years, keep_age, keep_length) {
  if (all(!is.na(rows[["timing"]]))) {
    return(rows)
  }
  if ((!keep_age || all(is.na(rows[["age"]]))) &&
    (!keep_length || all(is.na(rows[["length"]])))) {
    rows <- dplyr::slice(rows, 1)
  }
  # Rows vary fastest, so the result is in year order.
  expanded <- expand.grid(row = seq_len(nrow(rows)), timing = years)
  dplyr::slice(rows, expanded[["row"]]) |>
    dplyr::mutate(timing = expanded[["timing"]]) |>
    dplyr::arrange(.data[["timing"]], .data[["age"]], .data[["length"]])
}

#' Evaluate the fixed term on each row: a group number per row
#' @noRd
evaluate_fixed_term <- function(fixed, rows, formula_environment) {
  if (identical(fixed, 1)) {
    return(rep(1L, nrow(rows)))
  }
  # `year`, `age`, and `length` come from the rows. Other names, such as a
  # vector of breaks, come from where the formula was written.
  groups <- eval(
    fixed,
    list(
      year = rows[["timing"]], age = rows[["age"]], length = rows[["length"]]
    ),
    formula_environment
  )
  if (anyNA(groups)) {
    cli::cli_abort(c(
      "x" = "The fixed term gives NA for {sum(is.na(groups))} row{?s}.",
      "i" = "Check the {.code cut()} breaks cover every year, age, and length
      in the target's rows."
    ))
  }
  # This usually means the breaks are outside the years, e.g., breaks 10 and
  # 20 with calendar years. A fixed term meant to give 1 group is written 1.
  if (length(unique(groups)) == 1) {
    cli::cli_abort(c(
      "x" = "The fixed term gives the same group for every row.",
      "i" = "Check the {.code cut()} breaks against the target's years (the
      {.var timing} column), ages, and lengths."
    ))
  }
  as.integer(droplevels(as.factor(groups)))
}

#' map_group from group numbers: NA when every row has its own value
#' @noRd
shared_groups <- function(group) {
  if (length(unique(group)) == length(group)) {
    return(rep(NA_integer_, length(group)))
  }
  as.integer(group)
}

#' Replace the target's rows, keeping the target's place in the tibble
#' @noRd
replace_rows <- function(parameters, is_target, new_rows) {
  first <- which(is_target)[1]
  before <- seq_len(first - 1)
  after <- setdiff(seq(first, nrow(parameters)), which(is_target))
  dplyr::bind_rows(
    dplyr::slice(parameters, before), new_rows, dplyr::slice(parameters, after)
  )
}
