# GMACS snow crab models in R, written so RTMB can tape them: the male-only
# model (26_gmacs_male_only) and the two-sex model
# (26_gmacs_update_newmat_plus_group).
#
# Every formula follows gmacsbase.TPL (GMACS 2.20.34) for the options these
# models use. The TPL function each piece copies is named in its comment.
# GMACS-specific choices are kept on purpose, so that the objective matches
# GMACS at gmacs.par. Each choice that the FIMS form changes has a switch in
# gmacs_options(), so this R version of GMACS can also give the FIMS form.
#
# Units follow GMACS: numbers in thousands of crabs, weight in metric tons
# per crab, and catch and biomass in thousands of metric tons.
#
# Sex 1 is male and sex 2 is female. Groups follow the GMACS order
# (pntr_hmo): sex, then maturity, with maturity 1 = mature and
# 2 = immature. So group 1 is mature males and group 2 immature males, and
# with 2 sexes group 3 is mature females and group 4 immature females.
# Parameters of males, or shared by both sexes, keep their male-only names.
# Female parameters add "_female".
#
# Needs read_gmacs.R.

# TINY in include/nloglike.h
gmacs_tiny <- 1e-8

# The sd of the normal penalty on the logits of the proportion of recruits
# that are male. GMACS hard-codes it in recruitment_likelihood
# (dnorm(logit_rec_prop_est, 2.0)).
gmacs_sex_ratio_sd <- 2

# ADMB dnorm(vector, sd): the full negative log density, with 0.5 log(2 pi).
negative_log_dnorm <- function(x, sd) {
  sum(0.5 * log(2 * pi) + log(sd) + 0.5 * (x / sd)^2)
}

# gsm::plogis on the log scale (include/selex.hpp). `sd` is 1 / slope.
log_logistic <- function(x, mean, sd) {
  -log(1 + exp(-(x - mean) / sd))
}

# The index of the first block that holds each year, or 0 for a year outside
# every block. `blocks` is a matrix of first and last years.
block_index <- function(years, blocks) {
  purrr::map_int(years, function(year) {
    in_block <- which(blocks[, 1] <= year & year <= blocks[, 2])
    if (length(in_block) == 0) 0L else in_block[1]
  })
}

# The group of a sex and maturity (1 = mature, 2 = immature).
gmacs_group_index <- function(sex, maturity) {
  2 * (sex - 1) + maturity
}

# Rows of the selectivity parameter table for 1 kind ("selectivity" or
# "retention"), sex and fleet (read_gmacs_ctl()).
gmacs_selectivity_rows <- function(layout, kind, sex, fleet) {
  row <- layout[
    layout[["kind"]] == kind & layout[["sex"]] == sex &
      layout[["fleet"]] == fleet,
  ]
  row[["first"]] + seq_len(row[["n"]]) - 1
}

# Rows of theta that hold the initial log numbers of 1 group.
gmacs_initial_numbers_rows <- function(model_data, sex, maturity) {
  model_data[["n_theta_leading"]] +
    (gmacs_group_index(sex, maturity) - 1) * model_data[["n_lengths"]] +
    seq_len(model_data[["n_lengths"]])
}

# Data for the model from the GMACS .dat and .ctl.
gmacs_model_data <- function(gmacs_data, gmacs_control) {
  years <- gmacs_data[["start_year"]]:gmacs_data[["end_year"]]
  n_lengths <- gmacs_data[["n_lengths"]]
  n_sexes <- gmacs_data[["n_sexes"]]
  theta <- gmacs_control[["theta"]]
  # theta has 8 leading rows (10 with 2 sexes), then the initial log
  # numbers by group (read_gmacs_ctl()).
  n_theta_leading <- 8 + 2 * (n_sexes - 1)
  # Rows of theta that this model can estimate: log mean recruitment and
  # the initial log numbers.
  theta_rows <- c(3, n_theta_leading + seq_len(2 * n_sexes * n_lengths))

  # Terminal molt probability at post-molt length for each sex: block 0 is
  # row 1 and block b is row b + 1 (calc_mature_probability,
  # iYrsMatureChanges).
  terminal_molt_probability <- purrr::map(seq_len(n_sexes), function(sex) {
    maturity_blocks <- gmacs_control[["time_blocks"]][[
      gmacs_control[["maturity_type"]][sex, 2]
    ]]
    terminal_molt_row <- block_index(
      c(years, gmacs_data[["end_year"]] + 1), maturity_blocks
    ) + 1L
    gmacs_control[["terminal_molt_probability"]][[sex]][terminal_molt_row, ,
      drop = FALSE
    ]
  })

  # M blocks. Every group uses the same block group. Each mature M is a
  # base value, and each immature M is relative to the mature M of its sex
  # (M_relative is the index of that group).
  m_time_variation <- gmacs_control[["m_time_variation"]]
  m_block_group <- unique(m_time_variation[, 6])
  m_relative <- as.vector(rbind(0, gmacs_group_index(seq_len(n_sexes), 1)))
  check_gmacs_input(c(
    "Every M group uses the same block group" =
      length(m_block_group) == 1 && m_block_group > 0,
    "Each immature M is relative to the mature M of its sex" =
      identical(as.numeric(m_time_variation[, 1]), m_relative)
  ))
  m_blocks <- gmacs_control[["time_blocks"]][[m_block_group]]
  # M parameter rows by group: the base value (or the offset), then 1 value
  # per block.
  m_parameters_per_group <- gmacs_control[["m_parameters_per_group"]]
  m_parameter_rows <- unname(split(
    seq_len(sum(m_parameters_per_group)),
    rep(seq_along(m_parameters_per_group), m_parameters_per_group)
  ))

  # Fishing fleets and the years with F (fhit): years with a catch row.
  catch_rows <- dplyr::bind_rows(gmacs_data[["catch"]])
  fishing_fleets <- sort(unique(catch_rows[["fleet"]]))
  fleet_years <- function(rows, fleet) {
    rows |>
      dplyr::filter(.data[["fleet"]] == .env[["fleet"]]) |>
      dplyr::pull("year") |>
      unique() |>
      sort()
  }
  f_years <- purrr::map(fishing_fleets, fleet_years, rows = catch_rows)
  # Years with female catch, which have an annual female F deviation
  # (yhit).
  female_f_years <- purrr::map(
    fishing_fleets, fleet_years,
    rows = dplyr::filter(catch_rows, .data[["sex"]] == 2)
  )
  discard_mortality <- purrr::map(fishing_fleets, function(fleet) {
    catch_rows |>
      dplyr::filter(.data[["fleet"]] == .env[["fleet"]]) |>
      dplyr::pull("discard_mortality") |>
      unique()
  })
  index <- gmacs_data[["index"]]
  catchability <- gmacs_control[["catchability_parameters"]]
  sample_size_multiplier <- gmacs_control[["log_sample_size_multiplier"]]
  selectivity_type <- gmacs_control[["selectivity_type"]]
  retention_type <- gmacs_control[["retention_type"]]
  penalty_emphasis <- gmacs_control[["penalty_emphasis"]]
  composition_sex <- purrr::map(
    gmacs_data[["compositions"]],
    function(composition) composition[["info"]][["sex"]]
  ) |>
    unlist()
  check_gmacs_input(c(
    "1 discard mortality per fleet" = all(lengths(discard_mortality) == 1),
    "Catch is in season 2 only" = all(catch_rows[["season"]] == 2),
    "Catch is biomass" = all(catch_rows[["units"]] == 1),
    "Catch multiplier is 1" = all(catch_rows[["multiplier"]] == 1),
    "No effort data" = all(catch_rows[["effort"]] == 0),
    "Catch is by sex or for both sexes (sex 0)" =
      all(catch_rows[["sex"]] %in% c(0, seq_len(n_sexes))),
    "Female F deviations for the pot fleet only" =
      all(lengths(female_f_years[-1]) == 0),
    "Survey timing is 0" = all(index[["timing"]] == 0),
    "Survey catchability is fixed at 1" =
      all(catchability[["phase"]] < 0 & catchability[["initial"]] == 1),
    "Index is mature biomass of 1 sex" =
      all(index[["maturity"]] == 1 & index[["units"]] == 1 &
        index[["sex"]] %in% seq_len(n_sexes)),
    "Length compositions are by sex (no sex 0)" =
      all(composition_sex %in% seq_len(n_sexes)),
    "Growth increments are by sex" =
      all(gmacs_data[["growth"]][["sex"]] %in% seq_len(n_sexes)),
    "Logistic pot and trawl selectivity and per-class survey selectivity" =
      all(selectivity_type[, 1:2] == 2) && all(selectivity_type[, 3:4] == 0),
    "Sex-specific pot and survey selectivity and shared trawl selectivity" =
      n_sexes == 1 || identical(
        as.numeric(gmacs_control[["selectivity_sex_specific"]]),
        c(1, 0, 1, 1)
      ),
    "Logistic retention for males in the pot fleet, uniform 0 otherwise" =
      identical(as.numeric(retention_type[1, ]), c(2, 5, 5, 5)) &&
        all(retention_type[-1, ] == 5),
    "Only males are retained" =
      all(gmacs_control[["retention_flag"]][-1, ] == 0),
    "Length compositions use the robust multinomial (type 2)" =
      all(gmacs_control[["composition_likelihood"]] == 2),
    "No tail compression" = all(gmacs_control[["composition_tail"]] == 0),
    "Each length composition matrix is its own series" = identical(
      as.numeric(gmacs_control[["composition_series"]]),
      as.numeric(seq_along(gmacs_data[["compositions"]]))
    ),
    "Effective sample size multipliers are fixed at 1" = all(
      sample_size_multiplier[["phase"]] < 0 &
        sample_size_multiplier[["initial"]] == 1
    ),
    "Lambdas and emphases are 1" = all(c(
      gmacs_control[["composition_lambda"]],
      gmacs_control[["composition_emphasis"]],
      gmacs_control[["catch_emphasis"]],
      gmacs_control[["catchability_controls"]][, 2:3]
    ) == 1),
    "Mean F, F deviation and selectivity deviation penalties are off" = all(
      penalty_emphasis[c(
        "mean_f", "f_deviations", "f_deviations_other",
        "selectivity_deviations"
      )] == 0
    ),
    "Only log mean recruitment and initial numbers are estimated in theta" =
      theta[3, "phase"] > 0 && all(theta[-theta_rows, "phase"] <= 0)
  ))

  # Observed length compositions, each row scaled to sum to 1.
  compositions <- purrr::map2(
    gmacs_data[["compositions"]], gmacs_control[["composition_catch_like"]],
    function(composition, catch_like) {
      observed <- composition[["observed"]]
      list(
        info = composition[["info"]],
        observed = observed / rowSums(observed),
        catch_like = catch_like == 1
      )
    }
  )

  list(
    years = years,
    n_years = length(years),
    n_lengths = n_lengths,
    n_sexes = n_sexes,
    length_edges = gmacs_data[["length_edges"]],
    length_midpoints = gmacs_data[["length_midpoints"]],
    m_season_fraction = gmacs_data[["m_season_fraction"]],
    # 1 row per group.
    weight_at_length = gmacs_control[["weight_at_length"]],
    # 1 matrix per sex.
    terminal_molt_probability = terminal_molt_probability,
    m_block = block_index(years, m_blocks),
    m_parameter_rows = m_parameter_rows,
    # 1 value per sex.
    recruitment_max_length_class =
      gmacs_control[["recruitment_max_length_class"]],
    fishing_fleets = fishing_fleets,
    f_years = f_years,
    female_f_years = female_f_years,
    discard_mortality = unlist(discard_mortality),
    # 1 row per sex.
    retention_flag = gmacs_control[["retention_flag"]],
    catch = gmacs_data[["catch"]],
    index = index,
    compositions = compositions,
    growth = gmacs_data[["growth"]],
    theta = theta,
    n_theta_leading = n_theta_leading,
    theta_rows = theta_rows,
    # Which values GMACS estimates (positive phase): initial numbers by
    # group, and survey selectivity by sex, then survey.
    initial_numbers_estimated = purrr::map(
      seq_len(2 * n_sexes),
      function(group) {
        rows <- n_theta_leading + (group - 1) * n_lengths + seq_len(n_lengths)
        theta[rows, "phase"] > 0
      }
    ),
    survey_selectivity_estimated = purrr::map(seq_len(n_sexes), function(sex) {
      purrr::map(3:4, function(fleet) {
        rows <- gmacs_selectivity_rows(
          gmacs_control[["selectivity_layout"]], "selectivity", sex, fleet
        )
        gmacs_control[["selectivity_parameters"]][rows, "phase"] > 0
      })
    }),
    growth_parameters = gmacs_control[["growth_parameters"]],
    m_parameters = gmacs_control[["m_parameters"]],
    selectivity_parameters = gmacs_control[["selectivity_parameters"]],
    selectivity_layout = gmacs_control[["selectivity_layout"]],
    penalty_emphasis = penalty_emphasis,
    f_emphasis = gmacs_control[["f_emphasis"]],
    f_controls = gmacs_control[["f_controls"]]
  )
}

# Estimated parameters (GMACS parameterization) from gmacs.par values. Each
# comment gives the GMACS name or the meaning.
gmacs_parameters <- function(par_values, model_data) {
  theta <- par_vector(par_values, "T_pars_est") |> unlist()
  growth <- par_vector(par_values, "G_pars_est") |> unlist()
  m_values <- par_vector(par_values, "M_pars_est") |> unlist()
  selectivity <- par_vector(par_values, "S_pars_est") |> unlist()
  layout <- model_data[["selectivity_layout"]]
  selectivity_values <- function(kind, sex, fleet) {
    selectivity[gmacs_selectivity_rows(layout, kind, sex, fleet)]
  }
  initial_numbers <- function(sex, maturity) {
    theta[gmacs_initial_numbers_rows(model_data, sex, maturity)]
  }
  m_group <- function(sex, maturity) {
    group <- gmacs_group_index(sex, maturity)
    m_values[model_data[["m_parameter_rows"]][[group]]]
  }
  n_fishing_fleets <- length(model_data[["fishing_fleets"]])
  log_f_deviations <- par_vector(par_values, "log_fdev")
  log_mean_f <- par_vector(par_values, "log_fbar") |> unlist()
  parameters <- list(
    # logRbar
    log_mean_recruitment = theta[3],
    # logN0 by maturity group
    log_initial_numbers_mature = initial_numbers(1, 1),
    log_initial_numbers_immature = initial_numbers(1, 2),
    # Mean molt increment alpha - beta * premolt length
    growth_alpha = growth[1],
    growth_beta = growth[2],
    # M0, its block offsets, and the immature offset and its block offsets
    m_mature = m_group(1, 1)[1],
    m_mature_block = m_group(1, 1)[-1],
    m_immature_offset = m_group(1, 2)[1],
    m_immature_block = m_group(1, 2)[-1],
    # Logistic: log inflection point and log scale (1 / slope)
    selectivity_pot = selectivity_values("selectivity", 1, 1),
    selectivity_trawl = selectivity_values("selectivity", 1, 2),
    # Per-class log selectivity of the 2 NMFS survey eras
    log_selectivity_nmfs_1982 = selectivity_values("selectivity", 1, 3),
    log_selectivity_nmfs_1989 = selectivity_values("selectivity", 1, 4),
    # Logistic: log inflection point and log scale (1 / slope)
    retention_pot = selectivity_values("retention", 1, 1),
    # log_fbar and log_fdev
    log_mean_f = log_mean_f[seq_len(n_fishing_fleets)],
    log_f_deviations_pot = log_f_deviations[[1]],
    log_f_deviations_trawl = log_f_deviations[[2]],
    # rec_dev_est
    recruitment_deviations = par_values[["rec_dev_est"]]
  )
  if (model_data[["n_sexes"]] == 2) {
    parameters <- c(parameters, list(
      log_initial_numbers_mature_female = initial_numbers(2, 1),
      log_initial_numbers_immature_female = initial_numbers(2, 2),
      growth_alpha_female = growth[4],
      growth_beta_female = growth[5],
      m_mature_female = m_group(2, 1)[1],
      m_mature_block_female = m_group(2, 1)[-1],
      m_immature_offset_female = m_group(2, 2)[1],
      m_immature_block_female = m_group(2, 2)[-1],
      selectivity_pot_female = selectivity_values("selectivity", 2, 1),
      log_selectivity_nmfs_1982_female =
        selectivity_values("selectivity", 2, 3),
      log_selectivity_nmfs_1989_female =
        selectivity_values("selectivity", 2, 4),
      # log_foff: female F is male F times exp(offset), by fleet
      log_f_offset_female = unlist(par_vector(par_values, "log_foff"))[
        seq_len(n_fishing_fleets)
      ],
      # log_fdov of the pot fleet: 1 per year with female catch
      log_f_deviations_female_pot = par_vector(par_values, "log_fdov")[[1]],
      # logit_rec_prop_est: logit of the proportion of recruits that are
      # male
      logit_recruitment_proportion = par_values[["logit_rec_prop_est"]]
    ))
  }
  parameters
}

# Values that GMACS holds constant in this model.
gmacs_constants <- function(par_values, model_data) {
  theta <- par_vector(par_values, "T_pars_est") |> unlist()
  growth <- par_vector(par_values, "G_pars_est") |> unlist()
  n_theta_leading <- model_data[["n_theta_leading"]]
  constants <- list(
    # ra and rb: the recruitment length distribution is a gamma with mean ra
    # and scale rb.
    recruitment_length_mean = theta[4],
    recruitment_length_scale = theta[5],
    # log(sigmaR)
    log_recruitment_sd = theta[n_theta_leading - 2],
    recruitment_rho = theta[n_theta_leading],
    # Scale of the gamma postmolt length distribution
    growth_scale = growth[3],
    log_additional_cv = par_vector(par_values, "log_add_cv") |> unlist()
  )
  if (model_data[["n_sexes"]] == 2) {
    constants <- c(constants, list(
      # Log offsets of the female ra and rb from the male ones
      recruitment_length_offset_female = theta[6:7],
      growth_scale_female = growth[6]
    ))
  }
  constants
}

# Switches for the GMACS-specific choices. The defaults are the GMACS forms.
# Each other value is the FIMS form of that choice.
gmacs_options <- function(...) {
  defaults <- list(
    # TRUE adds 0.5 log(2 pi) per index point
    index_constant = FALSE,
    # FALSE drops the additional survey CV from the index sd
    index_additional_cv = TRUE,
    # FALSE drops + sigma_R^2 / 2
    recruitment_bias_correction = TRUE,
    # FALSE drops the log(upper - lower) constants
    uniform_priors = TRUE,
    # FALSE leaves logistic selectivity unscaled
    normalize_logistic = TRUE,
    # FALSE: Baranov catch with F and the Z of each maturity group
    gmacs_catch_compositions = TRUE,
    # FALSE drops the penalty on mean(log F deviations)^2, male and female
    mean_f_deviation_penalty = TRUE,
    # FALSE drops dnorm(diff(recruitment deviations), 1)
    recruitment_first_difference = TRUE,
    # Or "logit": smooth logit selectivity
    smoothing_scale = "log",
    # FALSE drops the penalty on the log ratio of total female to total
    # male recruits (2 sexes only)
    sex_ratio_penalty = TRUE,
    # FALSE drops the ADMB dev vector constraint (sum 0) on the sex-ratio
    # logits (2 sexes only)
    sex_ratio_sum_to_zero = TRUE,
    # FALSE leaves values that are not estimated out of the smoothness
    # penalties on survey selectivity and initial numbers
    smooth_fixed_values = TRUE,
    # 1 number per sex: immature M is this base times exp(immature block),
    # with no link to mature M, as when immature M has its own parameter in
    # FIMS
    immature_m_base = NULL
  )
  changes <- list(...)
  unknown <- setdiff(names(changes), names(defaults))
  if (length(unknown) > 0) {
    cli::cli_abort("Unknown option{?s} {.val {unknown}}.")
  }
  utils::modifyList(defaults, changes)
}

# The objective function and its parts.
gmacs_objective <- function(parameters, model_data, constants,
                            options = gmacs_options()) {
  # RTMB needs these overloads to assign AD values into plain vectors.
  "[<-" <- RTMB::ADoverload("[<-")
  "c" <- RTMB::ADoverload("c")
  n_lengths <- model_data[["n_lengths"]]
  n_years <- model_data[["n_years"]]
  n_sexes <- model_data[["n_sexes"]]
  sexes <- seq_len(n_sexes)
  n_groups <- 2 * n_sexes
  group_sex <- rep(sexes, each = 2)
  years <- model_data[["years"]]
  length_midpoints <- model_data[["length_midpoints"]]
  length_edges <- model_data[["length_edges"]]
  m_season_fraction <- model_data[["m_season_fraction"]]
  weight_at_length <- model_data[["weight_at_length"]]
  terminal_molt_probability <- model_data[["terminal_molt_probability"]]
  fishing_fleets <- model_data[["fishing_fleets"]]
  f_years <- model_data[["f_years"]]
  female_f_years <- model_data[["female_f_years"]]
  # Survey years can include the year after the last model year.
  survey_years <- c(years, max(years) + 1)
  # A parameter or constant of 1 sex: the male name for sex 1, and the name
  # with "_female" for sex 2.
  by_sex <- function(values, name, sex) {
    values[[if (sex == 1) name else paste0(name, "_female")]]
  }

  # Selectivity (calc_selectivities) ----------------------------------------
  # Logistic: log(plogis(L, exp(p1), exp(p2))), forced to 1 in the last
  # class by subtracting its log value. Per-class (NMFS): the parameter is
  # log selectivity, with no rescaling. Pot and survey selectivity can
  # differ by sex. Trawl selectivity is shared.
  logistic_selectivity <- function(values) {
    log_selectivity_at_length <- log_logistic(
      length_midpoints, exp(values[1]), exp(values[2])
    )
    if (options[["normalize_logistic"]]) {
      log_selectivity_at_length <- log_selectivity_at_length -
        log_selectivity_at_length[n_lengths]
    }
    log_selectivity_at_length
  }
  log_selectivity_trawl <- logistic_selectivity(
    parameters[["selectivity_trawl"]]
  )
  # By sex, then fishing fleet or survey.
  log_selectivity <- list()
  log_selectivity_survey <- list()
  for (sex in sexes) {
    log_selectivity[[sex]] <- list(
      logistic_selectivity(by_sex(parameters, "selectivity_pot", sex)),
      log_selectivity_trawl
    )
    log_selectivity_survey[[sex]] <- list(
      by_sex(parameters, "log_selectivity_nmfs_1982", sex),
      by_sex(parameters, "log_selectivity_nmfs_1989", sex)
    )
  }
  # Retention: logistic for males in the pot fleet, not rescaled. Every
  # other sex and fleet has "uniform 0" retention: log retention -100 and
  # discard fraction 1 - TINY.
  log_retention_pot <- log_logistic(
    length_midpoints,
    exp(parameters[["retention_pot"]][1]),
    exp(parameters[["retention_pot"]][2])
  )
  log_retention_uniform_0 <- rep(-100, n_lengths)
  discard_uniform_0 <- rep(1 - gmacs_tiny, n_lengths)
  log_retention <- list(list(log_retention_pot, log_retention_uniform_0))
  discard_selectivity <- list(list(
    1 - exp(log_retention_pot) + gmacs_tiny,
    discard_uniform_0
  ))
  if (n_sexes == 2) {
    log_retention[[2]] <- list(log_retention_uniform_0, log_retention_uniform_0)
    discard_selectivity[[2]] <- list(discard_uniform_0, discard_uniform_0)
  }
  # GMACS smooths log selectivity. On the logit scale (FIMS LengthSpecific)
  # the same penalty is on log(s / (1 - s)) = log s - log(1 - s).
  smoothed_value <- function(log_selectivity_at_length) {
    if (options[["smoothing_scale"]] == "logit") {
      log_selectivity_at_length - log(1 - exp(log_selectivity_at_length))
    } else {
      log_selectivity_at_length
    }
  }
  # GMACS smooths every value. A FIMS process leaves out values that are not
  # estimated, which here are only at the end of a curve, so the steps
  # between the estimated values stay 1.
  smoothed_estimates <- function(values, estimated) {
    if (options[["smooth_fixed_values"]]) values else values[estimated]
  }
  selectivity_smoothness <- 0
  for (sex in sexes) {
    for (survey in 1:2) {
      selectivity_smoothness <- selectivity_smoothness + negative_log_dnorm(
        diff(smoothed_estimates(
          smoothed_value(log_selectivity_survey[[sex]][[survey]]),
          model_data[["survey_selectivity_estimated"]][[sex]][[survey]]
        )),
        1
      )
    }
  }

  # Fishing mortality (calc_fishing_mortality) ------------------------------
  # F by sex, year and class in season 2, summed over fleets. Female F is
  # male F times exp(log_foff), and times exp(log_fdov) in years with female
  # catch. Vulnerability adds 1e-10 to capture selectivity as GMACS does.
  log_f_deviations <- list(
    parameters[["log_f_deviations_pot"]],
    parameters[["log_f_deviations_trawl"]]
  )
  female_log_f_deviations <- list(
    parameters[["log_f_deviations_female_pot"]], NULL
  )
  f_by_fleet <- list()
  fishing_mortality <- list()
  for (sex in sexes) {
    f_by_fleet[[sex]] <- list()
    fishing_mortality[[sex]] <- matrix(0, n_years, n_lengths)
    for (fleet_index in seq_along(fishing_fleets)) {
      log_f <- parameters[["log_mean_f"]][fleet_index] +
        log_f_deviations[[fleet_index]]
      if (sex == 2) {
        log_f <- log_f + parameters[["log_f_offset_female"]][fleet_index]
        female_years <- female_f_years[[fleet_index]]
        if (length(female_years) > 0) {
          female_rows <- match(female_years, f_years[[fleet_index]])
          log_f[female_rows] <- log_f[female_rows] +
            female_log_f_deviations[[fleet_index]]
        }
      }
      f_by_year <- rep(0, n_years)
      f_by_year[match(f_years[[fleet_index]], years)] <- exp(log_f)
      f_by_fleet[[sex]][[fleet_index]] <- f_by_year
      capture <- exp(log_selectivity[[sex]][[fleet_index]]) + 1e-10
      retention <- exp(log_retention[[sex]][[fleet_index]]) *
        model_data[["retention_flag"]][sex, fleet_index]
      vulnerability <- capture * (retention + (1 - retention) *
        model_data[["discard_mortality"]][fleet_index])
      # Row by row: outer() drops the RTMB AD class.
      for (year_index in seq_len(n_years)) {
        fishing_mortality[[sex]][year_index, ] <-
          fishing_mortality[[sex]][year_index, ] +
          f_by_year[year_index] * vulnerability
      }
    }
  }

  # Natural mortality (timevarparM, block_fn = 1) ---------------------------
  # Immature M is the mature base M of the same sex times
  # exp(offset + immature block), not the mature block value. With
  # immature_m_base, immature M is immature_m_base times exp(immature block).
  block_value <- function(block_offsets) {
    out <- rep(0, n_years)
    in_block <- which(model_data[["m_block"]] > 0)
    out[in_block] <- block_offsets[model_data[["m_block"]][in_block]]
    out
  }
  m_by_group <- list()
  for (sex in sexes) {
    m_base <- by_sex(parameters, "m_mature", sex)
    m_by_group[[gmacs_group_index(sex, 1)]] <- m_base *
      exp(block_value(by_sex(parameters, "m_mature_block", sex)))
    m_immature_block <- block_value(
      by_sex(parameters, "m_immature_block", sex)
    )
    m_by_group[[gmacs_group_index(sex, 2)]] <- if (
      is.null(options[["immature_m_base"]])) {
      m_base * exp(
        by_sex(parameters, "m_immature_offset", sex) + m_immature_block
      )
    } else {
      options[["immature_m_base"]][sex] * exp(m_immature_block)
    }
  }

  # Total mortality by group, season, year and class (calc_total_mortality).
  total_mortality <- purrr::map(seq_len(n_groups), function(group) {
    purrr::map(seq_along(m_season_fraction), function(season) {
      out <- matrix(0, n_years, n_lengths)
      for (year_index in seq_len(n_years)) {
        out[year_index, ] <- m_season_fraction[season] *
          m_by_group[[group]][year_index]
      }
      if (season == 2) {
        out <- out + fishing_mortality[[group_sex[group]]]
      }
      out
    })
  })

  # Growth transition (calc_growth_transition, GROWTH_SIZEGAMMA) ------------
  # Row l: gamma postmolt length with shape (L_l + increment_l) / scale over
  # the edges at and above l. Mass below edge l and above the last edge is
  # dropped, and the row is rescaled to sum to 1. 1 matrix per sex.
  growth_transition <- function(alpha, beta, scale) {
    increment <- alpha - beta * length_midpoints
    growth_shape <- (length_midpoints + increment) / scale
    scaled_edges <- length_edges / scale
    out <- matrix(0, n_lengths, n_lengths)
    for (premolt in seq_len(n_lengths)) {
      cumulative <- RTMB::pgamma(
        scaled_edges[premolt:(n_lengths + 1)],
        shape = growth_shape[premolt]
      )
      probability <- diff(cumulative)
      out[premolt, premolt:n_lengths] <- probability / sum(probability)
    }
    out
  }
  growth_matrix <- purrr::map(sexes, function(sex) {
    growth_transition(
      by_sex(parameters, "growth_alpha", sex),
      by_sex(parameters, "growth_beta", sex),
      by_sex(constants, "growth_scale", sex)
    )
  })

  # Recruitment (calc_recruitment_size_distribution, calc_recruitment) ------
  # The female ra and rb are the male ones times exp(offset).
  recruitment_size <- purrr::map(sexes, function(sex) {
    length_mean <- constants[["recruitment_length_mean"]]
    length_scale <- constants[["recruitment_length_scale"]]
    if (sex == 2) {
      offset <- constants[["recruitment_length_offset_female"]]
      length_mean <- length_mean * exp(offset[1])
      length_scale <- length_scale * exp(offset[2])
    }
    size <- diff(RTMB::pgamma(
      length_edges / length_scale,
      shape = length_mean / length_scale
    ))
    size[(model_data[["recruitment_max_length_class"]][sex] + 1):n_lengths] <- 0
    size / sum(size)
  })
  recruits <- exp(
    parameters[["log_mean_recruitment"]] +
      parameters[["recruitment_deviations"]]
  )
  # With 2 sexes, GMACS doubles mean recruitment and splits it by the
  # proportion male, 1 / (1 + exp(-logit)). The logits are an ADMB dev
  # vector (init_bounded_dev_vector): the model uses them minus their mean,
  # and a penalty of 10000 mean^2 holds the mean at 0.
  sex_ratio_mean_penalty <- 0
  if (n_sexes == 1) {
    recruits_by_sex <- list(recruits)
  } else {
    logit_proportion_male <- parameters[["logit_recruitment_proportion"]]
    if (options[["sex_ratio_sum_to_zero"]]) {
      logit_mean <- mean(logit_proportion_male)
      logit_proportion_male <- logit_proportion_male - logit_mean
      sex_ratio_mean_penalty <- 10000 * logit_mean^2
    }
    proportion_male <- 1 / (1 + exp(-logit_proportion_male))
    recruits_by_sex <- list(
      2 * recruits * proportion_male,
      2 * recruits * (1 - proportion_male)
    )
  }

  # Numbers at length by group, season and year -----------------------------
  # (update_population_numbers_at_length_season). Survival first. In season
  # 3 immature crabs molt (probability 1), the share given by the terminal
  # molt probability at postmolt length becomes mature, and recruits join
  # the immature group. Mature crabs only survive.
  numbers <- purrr::map(seq_len(n_groups), function(group) {
    purrr::map(
      seq_along(m_season_fraction),
      function(season) matrix(0, n_years + 1, n_lengths)
    )
  })
  initial_log_numbers <- list()
  for (sex in sexes) {
    initial_log_numbers[[gmacs_group_index(sex, 1)]] <-
      by_sex(parameters, "log_initial_numbers_mature", sex)
    initial_log_numbers[[gmacs_group_index(sex, 2)]] <-
      by_sex(parameters, "log_initial_numbers_immature", sex)
  }
  current <- purrr::map(initial_log_numbers, exp)
  for (year_index in seq_len(n_years)) {
    for (season in seq_along(m_season_fraction)) {
      for (group in seq_len(n_groups)) {
        numbers[[group]][[season]][year_index, ] <- current[[group]]
      }
      survived <- purrr::map(seq_len(n_groups), function(group) {
        current[[group]] *
          exp(-total_mortality[[group]][[season]][year_index, ])
      })
      if (season == 3) {
        for (sex in sexes) {
          mature <- gmacs_group_index(sex, 1)
          immature <- gmacs_group_index(sex, 2)
          molted <- as.vector(survived[[immature]] %*% growth_matrix[[sex]])
          molt_probability <- terminal_molt_probability[[sex]][year_index, ]
          maturing <- molted * molt_probability
          survived[[immature]] <- molted * (1 - molt_probability) +
            recruits_by_sex[[sex]][year_index] * recruitment_size[[sex]]
          survived[[mature]] <- survived[[mature]] + maturing
        }
      }
      current <- survived
    }
  }
  for (group in seq_len(n_groups)) {
    numbers[[group]][[1]][n_years + 1, ] <- current[[group]]
  }

  # Expected catch (calc_predicted_catch) -----------------------------------
  # Baranov per group with that group's Z, times weight. Retained, discarded
  # (all discards, alive or dead) or total by catch type. Sex 0 is both
  # sexes.
  expected_catch <- function(fleet, year, catch_type, catch_sex) {
    fleet_index <- match(fleet, fishing_fleets)
    year_index <- match(year, years)
    catch_sexes <- if (catch_sex == 0) sexes else catch_sex
    total <- 0
    for (sex in catch_sexes) {
      capture <- exp(log_selectivity[[sex]][[fleet_index]])
      capture <- switch(as.character(catch_type),
        "1" = exp(
          log_selectivity[[sex]][[fleet_index]] +
            log_retention[[sex]][[fleet_index]]
        ),
        "2" = capture * (1 - exp(log_retention[[sex]][[fleet_index]])),
        "0" = capture
      )
      for (maturity in 1:2) {
        group <- gmacs_group_index(sex, maturity)
        z_at_length <- total_mortality[[group]][[2]][year_index, ]
        total <- total + sum(
          numbers[[group]][[2]][year_index, ] * weight_at_length[group, ] *
            f_by_fleet[[sex]][[fleet_index]][year_index] * capture *
            (1 - exp(-z_at_length)) / z_at_length
        )
      }
    }
    total
  }
  catch_negative_log_likelihood <- numeric(length(model_data[["catch"]]))
  catch_expected <- list()
  for (series in seq_along(model_data[["catch"]])) {
    catch_rows <- model_data[["catch"]][[series]]
    expected <- numeric(nrow(catch_rows))
    for (row in seq_len(nrow(catch_rows))) {
      expected[row] <- expected_catch(
        catch_rows[["fleet"]][row], catch_rows[["year"]][row],
        catch_rows[["type"]][row], catch_rows[["sex"]][row]
      )
    }
    catch_expected[[series]] <- expected
    catch_sd <- sqrt(log(1 + catch_rows[["cv"]]^2))
    catch_negative_log_likelihood[series] <- negative_log_dnorm(
      log(catch_rows[["observed"]]) - log(expected), catch_sd
    )
  }

  # Survey index (calc_relative_abundance, index_likelihood) ----------------
  # Mature biomass of 1 sex at the start of season 1, q = 1. The likelihood
  # leaves out 0.5 log(2 pi) (index_constant adds it).
  index <- model_data[["index"]]
  survey_fleets <- sort(unique(index[["fleet"]]))
  index_expected <- numeric(nrow(index))
  for (row in seq_len(nrow(index))) {
    year_index <- match(index[["year"]][row], survey_years)
    survey <- match(index[["fleet"]][row], survey_fleets)
    sex <- index[["sex"]][row]
    group <- gmacs_group_index(sex, 1)
    index_expected[row] <- sum(
      numbers[[group]][[1]][year_index, ] * weight_at_length[group, ] *
        exp(log_selectivity_survey[[sex]][[survey]])
    )
  }
  additional_cv <- exp(constants[["log_additional_cv"]][
    index[["catchability_index"]]
  ])
  index_sd <- sqrt(log(1 + index[["cv"]]^2) +
    options[["index_additional_cv"]] * log(1 + additional_cv^2))
  index_residual <- log(index[["observed"]]) - log(index_expected)
  index_terms <- log(index_sd) + 0.5 * (index_residual / index_sd)^2 +
    options[["index_constant"]] * 0.5 * log(2 * pi)
  index_series <- sort(unique(index[["index_series"]]))
  index_negative_log_likelihood <- numeric(length(index_series))
  for (series in index_series) {
    index_negative_log_likelihood[series] <- sum(
      index_terms[index[["index_series"]] == series]
    )
  }

  # Length compositions (calc_predicted_composition, robust_multi) ----------
  # Each composition is for 1 sex. Catch-like compositions use
  # (1 - exp(-Z)) / Z of the mature group of that sex for both groups and
  # leave out F. Survey-like compositions are N times selectivity. The
  # likelihood is the robust normal approximation to the multinomial, with
  # TINY = 1e-8.
  composition_negative_log_likelihood <- numeric(
    length(model_data[["compositions"]])
  )
  composition_expected <- list()
  for (series in seq_along(model_data[["compositions"]])) {
    composition <- model_data[["compositions"]][[series]]
    info <- composition[["info"]]
    negative_log_likelihood <- 0
    expected_rows <- list()
    for (row in seq_len(nrow(info))) {
      year_index <- match(info[["year"]][row], survey_years)
      season <- info[["season"]][row]
      fleet <- info[["fleet"]][row]
      sex <- info[["sex"]][row]
      if (fleet %in% fishing_fleets) {
        fleet_index <- match(fleet, fishing_fleets)
        capture <- exp(log_selectivity[[sex]][[fleet_index]])
        capture <- switch(as.character(info[["type"]][row]),
          "1" = capture * exp(log_retention[[sex]][[fleet_index]]),
          "2" = capture * discard_selectivity[[sex]][[fleet_index]],
          "0" = capture
        )
      } else {
        capture <- exp(
          log_selectivity_survey[[sex]][[match(fleet, survey_fleets)]]
        )
      }
      # With F in the prediction, a catch composition from a year with no
      # fishing has no expected catch. GMACS keeps those rows (retained
      # compositions in 2022 and 2023) because it leaves F out.
      if (composition[["catch_like"]] &&
        !options[["gmacs_catch_compositions"]] &&
        !(info[["year"]][row] %in% f_years[[fleet_index]])) {
        next
      }
      maturity <- info[["maturity"]][row]
      groups <- gmacs_group_index(sex, if (maturity == 0) 1:2 else maturity)
      expected <- rep(0, n_lengths)
      for (group in groups) {
        if (!composition[["catch_like"]]) {
          timing <- 1
        } else if (options[["gmacs_catch_compositions"]]) {
          z_mature <- total_mortality[[gmacs_group_index(sex, 1)]][[season]][
            year_index,
          ] + 1e-10
          timing <- (1 - exp(-z_mature)) / z_mature
        } else {
          # Baranov catch at length: each group's own Z, times F.
          z_at_length <- total_mortality[[group]][[season]][year_index, ]
          timing <- f_by_fleet[[sex]][[fleet_index]][year_index] *
            (1 - exp(-z_at_length)) / z_at_length
        }
        expected <- expected +
          numbers[[group]][[season]][year_index, ] * capture * timing
      }
      expected <- expected / sum(expected)
      expected_rows[[row]] <- expected
      sample_size <- info[["sample_size"]][row]
      # acl::robust_multi::pdf
      observed <- composition[["observed"]][row, ] + gmacs_tiny
      observed <- observed / sum(observed)
      expected_tiny <- expected + gmacs_tiny
      expected_tiny <- expected_tiny / sum(expected_tiny)
      variance <- 0.1 / n_lengths + observed * (1 - observed)
      residual_term <- 0.5 * (expected_tiny - observed)^2 / variance
      negative_log_likelihood <- negative_log_likelihood -
        sum(log(exp(-sample_size * residual_term) + 0.01)) +
        0.5 * sum(log(variance / sample_size))
    }
    composition_expected[[series]] <- expected_rows
    composition_negative_log_likelihood[series] <- negative_log_likelihood
  }

  # Recruitment (calc_stock_recruitment_relationship, recruitment_likelihood)
  # Residual: dev_y - rho dev_(y-1) + sigma_R^2 / 2, with full bias
  # correction in every model year. With 2 sexes, a normal penalty on the
  # sex-ratio logits, plus the dev vector penalty on their mean.
  recruitment_deviations <- parameters[["recruitment_deviations"]]
  recruitment_sd <- exp(constants[["log_recruitment_sd"]])
  recruitment_residual <- recruitment_deviations
  recruitment_residual[-1] <- recruitment_deviations[-1] -
    constants[["recruitment_rho"]] * recruitment_deviations[-n_years]
  recruitment_residual <- recruitment_residual +
    options[["recruitment_bias_correction"]] * 0.5 * recruitment_sd^2
  recruitment_negative_log_likelihood <- negative_log_dnorm(
    recruitment_residual, recruitment_sd
  )
  sex_ratio_negative_log_likelihood <- 0
  if (n_sexes == 2) {
    sex_ratio_negative_log_likelihood <- negative_log_dnorm(
      logit_proportion_male, gmacs_sex_ratio_sd
    ) + sex_ratio_mean_penalty
  }

  # Growth increments by sex (growth_likelihood) ----------------------------
  growth <- model_data[["growth"]]
  growth_negative_log_likelihood <- rep(0, n_sexes) *
    parameters[["growth_alpha"]]
  for (sex in sexes) {
    rows <- growth[["sex"]] == sex
    expected_increment <- by_sex(parameters, "growth_alpha", sex) -
      by_sex(parameters, "growth_beta", sex) *
        growth[["premolt_length"]][rows]
    growth_negative_log_likelihood[sex] <- negative_log_dnorm(
      log(growth[["increment"]][rows]) - log(expected_increment),
      growth[["cv"]][rows]
    )
  }

  # Penalties (calc_objective_function) -------------------------------------
  # 1: mean log F deviation (male, then female), 6: first differences of
  # recruitment deviations, 7: log ratio of total female to total male
  # recruits, 9: selectivity smoothness, 10: first differences of initial
  # log N. The product with an AD parameter makes the vector an AD vector.
  penalty <- rep(0, 13) * parameters[["log_mean_recruitment"]]
  for (fleet_index in seq_along(fishing_fleets)) {
    penalty[1] <- penalty[1] + model_data[["f_emphasis"]][fleet_index, 1] *
      mean(log_f_deviations[[fleet_index]])^2
  }
  if (n_sexes == 2) {
    for (fleet_index in seq_along(fishing_fleets)) {
      if (length(female_f_years[[fleet_index]]) > 0) {
        penalty[1] <- penalty[1] +
          model_data[["f_emphasis"]][fleet_index, 2] *
            mean(female_log_f_deviations[[fleet_index]])^2
      }
    }
    penalty[7] <- (log(sum(recruits_by_sex[[2]])) -
      log(sum(recruits_by_sex[[1]])))^2
  }
  penalty[6] <- negative_log_dnorm(diff(recruitment_deviations), 1)
  penalty[9] <- selectivity_smoothness
  for (group in seq_len(n_groups)) {
    penalty[10] <- penalty[10] + negative_log_dnorm(
      diff(smoothed_estimates(
        initial_log_numbers[[group]],
        model_data[["initial_numbers_estimated"]][[group]]
      )),
      1
    )
  }
  if (!options[["mean_f_deviation_penalty"]]) {
    penalty[1] <- 0
  }
  if (!options[["recruitment_first_difference"]]) {
    penalty[6] <- 0
  }
  if (!options[["sex_ratio_penalty"]]) {
    penalty[7] <- 0
  }
  penalty_weighted <- penalty * model_data[["penalty_emphasis"]]

  # Priors (calc_prior_densities) -------------------------------------------
  # Only estimated parameters have priors. Uniform: log(upper - lower).
  # Normal: full dnorm. Selectivity priors are on exp(parameter).
  prior <- function(value, controls) {
    out <- 0
    for (row in seq_len(nrow(controls))) {
      prior_type <- controls[["prior_type"]][row]
      prior_1 <- controls[["prior_1"]][row]
      prior_2 <- controls[["prior_2"]][row]
      if (prior_type == 0) {
        if (options[["uniform_priors"]]) {
          out <- out + log(controls[["upper"]][row] - controls[["lower"]][row])
        }
      } else if (prior_type == 1) {
        out <- out + negative_log_dnorm(value[row] - prior_1, prior_2)
      } else {
        cli::cli_abort(
          "Prior type {prior_type} is not covered by the R version of GMACS."
        )
      }
    }
    out
  }
  active_prior <- function(value, controls) {
    active <- controls[["phase"]] > 0
    prior(value[active], controls[active, ])
  }
  theta_value <- parameters[["log_mean_recruitment"]]
  for (group in seq_len(n_groups)) {
    theta_value <- c(theta_value, initial_log_numbers[[group]])
  }
  growth_value <- c(
    parameters[["growth_alpha"]], parameters[["growth_beta"]],
    constants[["growth_scale"]]
  )
  m_value <- c(
    parameters[["m_mature"]], parameters[["m_mature_block"]],
    parameters[["m_immature_offset"]], parameters[["m_immature_block"]]
  )
  selectivity_value <- c(
    parameters[["selectivity_pot"]], parameters[["selectivity_trawl"]],
    parameters[["log_selectivity_nmfs_1982"]],
    parameters[["log_selectivity_nmfs_1989"]]
  )
  if (n_sexes == 2) {
    growth_value <- c(
      growth_value, parameters[["growth_alpha_female"]],
      parameters[["growth_beta_female"]], constants[["growth_scale_female"]]
    )
    m_value <- c(
      m_value, parameters[["m_mature_female"]],
      parameters[["m_mature_block_female"]],
      parameters[["m_immature_offset_female"]],
      parameters[["m_immature_block_female"]]
    )
    selectivity_value <- c(
      selectivity_value, parameters[["selectivity_pot_female"]],
      parameters[["log_selectivity_nmfs_1982_female"]],
      parameters[["log_selectivity_nmfs_1989_female"]]
    )
  }
  # In the order of the selectivity parameter table: selectivity by sex,
  # then retention.
  selectivity_value <- exp(c(selectivity_value, parameters[["retention_pot"]]))
  theta_controls <- model_data[["theta"]][model_data[["theta_rows"]], ]
  priors <- active_prior(theta_value, theta_controls) +
    active_prior(growth_value, model_data[["growth_parameters"]]) +
    active_prior(m_value, model_data[["m_parameters"]]) +
    active_prior(selectivity_value, model_data[["selectivity_parameters"]])

  total <- sum(catch_negative_log_likelihood) +
    sum(index_negative_log_likelihood) +
    sum(composition_negative_log_likelihood) +
    recruitment_negative_log_likelihood + sex_ratio_negative_log_likelihood +
    sum(growth_negative_log_likelihood) +
    sum(penalty_weighted) + priors

  list(
    total = total,
    components = list(
      catch = catch_negative_log_likelihood,
      index = index_negative_log_likelihood,
      compositions = composition_negative_log_likelihood,
      recruitment = recruitment_negative_log_likelihood,
      sex_ratio = sex_ratio_negative_log_likelihood,
      growth = growth_negative_log_likelihood,
      penalties = penalty,
      penalties_weighted = penalty_weighted,
      priors = priors
    ),
    quantities = list(
      # Mature male biomass at the start of season 3 (season_ssb = 3).
      mature_male_biomass = as.vector(
        numbers[[1]][[3]][seq_len(n_years), ] %*% weight_at_length[1, ]
      ),
      numbers = numbers,
      growth_matrix = growth_matrix,
      recruitment_size = recruitment_size,
      recruits = recruits,
      recruits_by_sex = recruits_by_sex,
      m_by_group = m_by_group,
      f_by_fleet = f_by_fleet,
      log_selectivity = log_selectivity,
      log_retention = log_retention,
      log_selectivity_survey = log_selectivity_survey,
      catch_expected = catch_expected,
      index_expected = index_expected,
      composition_expected = composition_expected
    )
  )
}
