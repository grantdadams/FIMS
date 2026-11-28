# Fit the R version of GMACS with nlminb inside GMACS's parameter bounds.
#
# GMACS bounds every parameter (ADMB init_bounded_*). Here the bounds are box
# constraints in nlminb, so the fitted values match GMACS when a parameter
# sits on a bound. Parameters GMACS does not estimate (negative phase) are
# fixed with the RTMB map.
#
# Needs read_gmacs.R and gmacs.R.

# Lower and upper bounds of each parameter in gmacs_parameters(), on the
# scale the parameter is estimated on.
gmacs_bounds <- function(parameters, model_data) {
  theta <- model_data[["theta"]]
  growth <- model_data[["growth_parameters"]]
  m_parameters <- model_data[["m_parameters"]]
  selectivity <- model_data[["selectivity_parameters"]]
  layout <- model_data[["selectivity_layout"]]
  f_controls <- model_data[["f_controls"]]
  m_rows <- function(sex, maturity) {
    model_data[["m_parameter_rows"]][[gmacs_group_index(sex, maturity)]]
  }
  bound_rows <- function(controls, rows) {
    list(
      lower = controls[["lower"]][rows],
      upper = controls[["upper"]][rows]
    )
  }
  # GMACS bounds selectivity and retention parameters on the natural scale
  # and estimates their log.
  log_bound_rows <- function(controls, rows) {
    list(
      lower = log(controls[["lower"]][rows]),
      upper = log(controls[["upper"]][rows])
    )
  }
  repeated_bounds <- function(lower, upper, n) {
    list(lower = rep(lower, n), upper = rep(upper, n))
  }
  initial_numbers_bounds <- function(sex, maturity) {
    bound_rows(theta, gmacs_initial_numbers_rows(model_data, sex, maturity))
  }
  selectivity_bounds <- function(kind, sex, fleet) {
    rows <- gmacs_selectivity_rows(layout, kind, sex, fleet)
    log_bound_rows(selectivity, rows)
  }
  fishing_fleets <- seq_along(model_data[["fishing_fleets"]])
  bounds <- list(
    log_mean_recruitment = bound_rows(theta, 3),
    log_initial_numbers_mature = initial_numbers_bounds(1, 1),
    log_initial_numbers_immature = initial_numbers_bounds(1, 2),
    growth_alpha = bound_rows(growth, 1),
    growth_beta = bound_rows(growth, 2),
    m_mature = bound_rows(m_parameters, m_rows(1, 1)[1]),
    m_mature_block = bound_rows(m_parameters, m_rows(1, 1)[-1]),
    m_immature_offset = bound_rows(m_parameters, m_rows(1, 2)[1]),
    m_immature_block = bound_rows(m_parameters, m_rows(1, 2)[-1]),
    selectivity_pot = selectivity_bounds("selectivity", 1, 1),
    selectivity_trawl = selectivity_bounds("selectivity", 1, 2),
    log_selectivity_nmfs_1982 = selectivity_bounds("selectivity", 1, 3),
    log_selectivity_nmfs_1989 = selectivity_bounds("selectivity", 1, 4),
    retention_pot = selectivity_bounds("retention", 1, 1),
    # Columns 7 to 10 of the F controls are the bounds of log mean F and of
    # the log F deviations.
    log_mean_f = list(
      lower = f_controls[fishing_fleets, 7],
      upper = f_controls[fishing_fleets, 8]
    ),
    log_f_deviations_pot = repeated_bounds(
      f_controls[1, 9], f_controls[1, 10],
      length(parameters[["log_f_deviations_pot"]])
    ),
    log_f_deviations_trawl = repeated_bounds(
      f_controls[2, 9], f_controls[2, 10],
      length(parameters[["log_f_deviations_trawl"]])
    ),
    # GMACS bounds recruitment deviations at -12 and 12.
    recruitment_deviations = repeated_bounds(
      -12, 12, length(parameters[["recruitment_deviations"]])
    )
  )
  if (model_data[["n_sexes"]] == 2) {
    bounds <- c(bounds, list(
      log_initial_numbers_mature_female = initial_numbers_bounds(2, 1),
      log_initial_numbers_immature_female = initial_numbers_bounds(2, 2),
      growth_alpha_female = bound_rows(growth, 4),
      growth_beta_female = bound_rows(growth, 5),
      m_mature_female = bound_rows(m_parameters, m_rows(2, 1)[1]),
      m_mature_block_female = bound_rows(m_parameters, m_rows(2, 1)[-1]),
      m_immature_offset_female = bound_rows(m_parameters, m_rows(2, 2)[1]),
      m_immature_block_female = bound_rows(m_parameters, m_rows(2, 2)[-1]),
      selectivity_pot_female = selectivity_bounds("selectivity", 2, 1),
      log_selectivity_nmfs_1982_female = selectivity_bounds(
        "selectivity", 2, 3
      ),
      log_selectivity_nmfs_1989_female = selectivity_bounds(
        "selectivity", 2, 4
      ),
      # Columns 11 and 12 of the F controls are the bounds of the female F
      # offset.
      log_f_offset_female = list(
        lower = f_controls[fishing_fleets, 11],
        upper = f_controls[fishing_fleets, 12]
      ),
      # GMACS bounds the female F deviations at -10 and 10 (log_fdov) and the
      # sex-ratio logits at -100 and 100 (logit_rec_prop_est).
      log_f_deviations_female_pot = repeated_bounds(
        -10, 10, length(parameters[["log_f_deviations_female_pot"]])
      ),
      logit_recruitment_proportion = repeated_bounds(
        -100, 100, length(parameters[["logit_recruitment_proportion"]])
      )
    ))
  }
  if (!identical(names(bounds), names(parameters))) {
    cli::cli_abort("Every parameter needs bounds, in the same order.")
  }
  bounds
}

# Map that fixes the values GMACS does not estimate (negative phase). A
# parameter with every value estimated has no map entry.
gmacs_map <- function(model_data) {
  m_phase <- model_data[["m_parameters"]][["phase"]]
  theta_phase <- model_data[["theta"]][["phase"]]
  selectivity_phase <- model_data[["selectivity_parameters"]][["phase"]]
  layout <- model_data[["selectivity_layout"]]
  m_rows <- function(sex, maturity) {
    model_data[["m_parameter_rows"]][[gmacs_group_index(sex, maturity)]]
  }
  phase_map <- function(phase) {
    if (all(phase > 0)) {
      return(NULL)
    }
    out <- seq_along(phase)
    out[phase <= 0] <- NA
    factor(out)
  }
  map <- list(
    m_mature_block = phase_map(m_phase[m_rows(1, 1)[-1]]),
    m_immature_block = phase_map(m_phase[m_rows(1, 2)[-1]])
  )
  if (model_data[["n_sexes"]] == 2) {
    fishing_fleets <- seq_along(model_data[["fishing_fleets"]])
    map <- c(map, list(
      log_initial_numbers_mature_female = phase_map(
        theta_phase[gmacs_initial_numbers_rows(model_data, 2, 1)]
      ),
      log_initial_numbers_immature_female = phase_map(
        theta_phase[gmacs_initial_numbers_rows(model_data, 2, 2)]
      ),
      m_mature_block_female = phase_map(m_phase[m_rows(2, 1)[-1]]),
      m_immature_block_female = phase_map(m_phase[m_rows(2, 2)[-1]]),
      log_selectivity_nmfs_1982_female = phase_map(
        selectivity_phase[gmacs_selectivity_rows(layout, "selectivity", 2, 3)]
      ),
      log_selectivity_nmfs_1989_female = phase_map(
        selectivity_phase[gmacs_selectivity_rows(layout, "selectivity", 2, 4)]
      ),
      # Column 6 of the F controls is the phase of the female F offset.
      log_f_offset_female = phase_map(
        model_data[["f_controls"]][fishing_fleets, 6]
      )
    ))
  }
  purrr::compact(map)
}

# Returns the objective, the report of gmacs_objective() at the estimates,
# and the largest gradient among parameters not at a bound.
fit_gmacs <- function(parameters, model_data, constants,
                      options = gmacs_options(),
                      map = gmacs_map(model_data), extra_map = list()) {
  map <- utils::modifyList(map, extra_map)
  objective <- function(parameters) {
    gmacs_objective(parameters, model_data, constants, options)[["total"]]
  }
  obj <- RTMB::MakeADFun(objective, parameters, map = map, silent = TRUE)
  bounds <- gmacs_bounds(parameters, model_data)
  # Keep the bounds of the free values only, in the tape's order.
  free_bounds <- function(name, side) {
    value <- bounds[[name]][[side]]
    if (!is.null(map[[name]])) {
      value <- value[!is.na(map[[name]])]
    }
    value
  }
  free <- purrr::keep(names(parameters), function(name) {
    is.null(map[[name]]) || any(!is.na(map[[name]]))
  })
  lower <- purrr::map(free, free_bounds, side = "lower") |> unlist()
  upper <- purrr::map(free, free_bounds, side = "upper") |> unlist()
  start <- pmin(pmax(obj[["par"]], lower), upper)
  control <- list(eval.max = 10000, iter.max = 10000)
  opt <- stats::nlminb(start, obj[["fn"]], obj[["gr"]],
    lower = lower, upper = upper, control = control
  )
  # A second run from the first solution, like number_of_loops in fit_fims().
  opt <- stats::nlminb(opt[["par"]], obj[["fn"]], obj[["gr"]],
    lower = lower, upper = upper, control = control
  )
  # Newton steps on the parameters that are not at a bound, with the exact
  # AD Hessian, to bring the gradient down to the 1e-6 range.
  inside_bounds <- function(values) {
    values > lower + 1e-6 & values < upper - 1e-6
  }
  for (step in 1:20) {
    inside <- inside_bounds(opt[["par"]])
    gradient <- as.numeric(obj[["gr"]](opt[["par"]]))[inside]
    if (max(abs(gradient)) < 1e-6) break
    hessian <- obj[["he"]](opt[["par"]])[inside, inside, drop = FALSE]
    newton_step <- try(solve(hessian, gradient), silent = TRUE)
    if (inherits(newton_step, "try-error")) break
    candidate <- opt[["par"]]
    candidate[inside] <- candidate[inside] - newton_step
    candidate <- pmin(pmax(candidate, lower), upper)
    value <- obj[["fn"]](candidate)
    if (!is.finite(value) || value > opt[["objective"]] + 1e-8) break
    opt[["par"]] <- candidate
    opt[["objective"]] <- value
  }
  fitted_parameters <- obj[["env"]][["parList"]](opt[["par"]])
  inside <- inside_bounds(opt[["par"]])
  gradient <- as.numeric(obj[["gr"]](opt[["par"]]))
  list(
    objective = opt[["objective"]],
    report = gmacs_objective(fitted_parameters, model_data, constants, options),
    max_gradient = max(abs(gradient[inside]))
  )
}
