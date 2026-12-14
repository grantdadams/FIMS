# GMACS size-structured model: predictions
#
# gmacs_predictions is based on [catch_at_length()] and predicts
# biology, mortality, population numbers at size by population category
# and for each fleet's catch, index, and length compositions.
# fims_model() (R/model.R) calls it, then adds the likelihood and reports.
#
# Within-year order (3 seasons with natural mortality fractions m_fractions):
# 1. Season 1 (start of year): survey index and survey size compositions,
#    followed by natural mortality M * m_fractions[1].
# 2. Season 2 (fishery): continuous fishing mortality F and natural mortality
#    M * m_fractions[2]. Baranov catch (total, retained, and discarded) and
#    fishery size compositions come from season 2 numbers and mortality.
# 3. Season 3 (spawning, molting, and recruitment): mature biomass
#    (spawning_biomass) at the start of season 3, followed by natural
#    mortality M * m_fractions[3], immature molting (LinearGammaIncrement
#    growth transition), terminal molt to mature, and recruitment into the
#    immature stage.
#
# Sexes: a model with 2 sexes ("female" and "male", from the data's `sex`
# column) follows each sex separately, with numbers by sex, then maturity
# stage. A fleet has 1 annual F for both sexes. Selectivity, retention,
# catchability, M, growth and initial numbers can differ by sex
# (parameters_for_sex()). Recruits are split by the proportion female. A
# model with 1 sex has sexes NA.

#' Predictions of the GMACS model
#'
#' @param module_parameters Parameters grouped by module (group_parameters()).
#' @param model_data The `model_data` element of initialize_fims().
#' @return A list with `biology`, `population`, and `fleets` (a list by fleet).
#'   `population` and each fleet hold the values of both sexes together, and
#'   with 2 sexes also `by_sex`. With 2 sexes, `biology` holds each sex's
#'   values in `by_sex`.
#' @noRd
gmacs_predictions <- function(module_parameters, model_data) {
  population_data <- model_data[["populations"]][[1]]
  biology <- gmacs_biology(
    module_parameters,
    model_data,
    population_data
  )
  population <- gmacs_dynamics(
    module_parameters,
    model_data,
    population_data,
    biology
  )
  list(
    biology = biology,
    population = population,
    fleets = gmacs_fleet_predictions(
      module_parameters,
      model_data,
      biology,
      population
    )
  )
}

# Biology and mortality ------------------------------------------------------

#' Natural mortality, growth transition, selectivity, retention, and fishing
#' mortality for the gmacs model
#'
#' @return A list with each fleet's `annual_f` and `discard_mortality`.
#'   With 2 sexes, it also has `by_sex`, 1 list per sex. With 1 sex, that
#'   sex's values are at the top level instead.
#' @noRd
gmacs_biology <- function(module_parameters, model_data, population_data) {
  n_years <- model_data[["n_years"]]
  sexes <- population_data[["sexes"]]

  # F and discard mortality belong to the fleet, so both sexes share them.
  annual_f <- list()
  discard_mortality <- list()
  for (fleet in names(model_data[["fleets"]])) {
    fleet_parameters <- module_parameters[["Fleet"]][[fleet]]
    annual_f[[fleet]] <- per_year(
      exp(c(fleet_parameters[["log_Fmort"]])),
      n_years
    )
    # A fleet with no discard_mortality row has a discard mortality of 1.
    has_discard_mortality <- utils::hasName(
      fleet_parameters,
      "discard_mortality"
    )
    discard_mortality[[fleet]] <- if (has_discard_mortality) {
      c(fleet_parameters[["discard_mortality"]])[1]
    } else {
      1
    }
  }

  by_sex <- lapply(seq_along(sexes), function(sex_index) {
    gmacs_biology_for_sex(
      module_parameters,
      model_data,
      population_data,
      sex_index,
      annual_f,
      discard_mortality
    )
  })
  biology <- list(annual_f = annual_f, discard_mortality = discard_mortality)
  if (length(sexes) == 1) {
    return(c(by_sex[[1]], biology))
  }
  c(biology, list(by_sex = stats::setNames(by_sex, sexes)))
}

#' Biology and mortality of 1 sex
#' @noRd
gmacs_biology_for_sex <- function(
  module_parameters,
  model_data,
  population_data,
  sex_index,
  annual_f,
  discard_mortality
) {
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  n_sizes <- model_data[["n_sizes"]]
  size_midpoints <- population_data[["size_midpoints"]]
  module_types <- population_data[["module_types"]]
  sex <- population_data[["sexes"]][sex_index]
  population_parameters <- parameters_for_sex(
    module_parameters[["Population"]],
    sex
  )

  log_m_mature <- per_year(c(population_parameters[["log_M"]]), n_years)
  mortality_m_mature <- exp(log_m_mature)
  # As in GMACS, immature M is the first-year mature M times
  # exp(log_M_immature_offset), so blocks on mature M do not carry over to
  # immature M.
  mortality_m_immature <- if (
    utils::hasName(population_parameters, "log_M_immature_offset")
  ) {
    exp(
      c(population_parameters[["log_M"]])[1] +
        per_year(c(population_parameters[["log_M_immature_offset"]]), n_years)
    )
  } else {
    mortality_m_mature
  }
  mortality_M <- list(
    immature = RTMB::matrix(mortality_m_immature, n_years, n_sizes),
    mature = RTMB::matrix(mortality_m_mature, n_years, n_sizes)
  )

  growth <- do.call(
    growth_modules[[module_types[["growth"]]]][["evaluate"]],
    c(
      population_data[["growth_inputs"]][[sex_index]],
      parameters_for_sex(module_parameters[["Growth"]], sex)
    )
  )
  # Each row of the growth transition is a population size bin before a
  # molt, and each column a bin after it. R would recycle a transition with
  # the wrong number of columns into numbers at size without an error.
  growth_transition <- growth[["growth_transition"]]
  transition_size <- c(NROW(growth_transition), NCOL(growth_transition))
  if (any(transition_size != n_sizes)) {
    growth_type <- module_types[["growth"]]
    found_size <- paste(transition_size, collapse = " x ")
    cli::cli_abort(c(
      "x" = "Growth module type {.val {growth_type}} returned
      {.code growth_transition} of size {found_size}.",
      "i" = "It needs 1 row and 1 column per population size bin
      ({.val {n_sizes}} x {.val {n_sizes}}).",
      "i" = "Check what its {.code evaluate} function in
      {.code growth_modules} in {.file R/growth.R} returns."
    ))
  }
  weight_at_size <- population_data[["weight_at_size"]][[sex_index]]
  terminal_molt_probability <-
    population_data[["terminal_molt_probability"]][[sex_index]]

  selectivity <- list()
  selectivity_extended <- list()
  retention <- list()
  catchability_extended <- list()
  fishing_mortality_at_size <- list()

  for (fleet in names(model_data[["fleets"]])) {
    fleet_data <- model_data[["fleets"]][[fleet]]
    fleet_module_types <- fleet_data[["module_types"]]
    selectivity_fleet <- evaluate_by_year(
      selectivity_functions,
      fleet_module_types[["selectivity"]][[sex_index]],
      size_midpoints,
      parameters_for_sex(module_parameters[["Selectivity"]][[fleet]], sex),
      n_years
    )
    selectivity[[fleet]] <- selectivity_fleet
    selectivity_extended[[fleet]] <- rbind(
      selectivity_fleet,
      selectivity_fleet[n_years, ]
    )

    retention_type <- fleet_module_types[["retention"]][[sex_index]]
    retention[[fleet]] <- if (
      !is.null(retention_type) && length(retention_type) > 0
    ) {
      evaluate_by_year(
        retention_functions,
        retention_type,
        size_midpoints,
        parameters_for_sex(module_parameters[["Retention"]][[fleet]], sex),
        n_years
      )
    } else if (
      isTRUE(fleet_data[["has_catch_discarded"]]) &&
        !isTRUE(fleet_data[["has_catch_retained"]])
    ) {
      matrix(0, n_years, n_sizes)
    } else {
      matrix(1, n_years, n_sizes)
    }

    vulnerability <- selectivity_fleet *
      (retention[[fleet]] +
        (1 - retention[[fleet]]) * discard_mortality[[fleet]])
    fishing_mortality_at_size[[fleet]] <- annual_f[[fleet]] * vulnerability

    # A sex's own log_q, if it has one, or the fleet's.
    fleet_parameters <- parameters_for_sex(
      module_parameters[["Fleet"]][[fleet]],
      sex
    )
    fleet_catchability <- per_year(exp(c(fleet_parameters[["log_q"]])), n_years)
    catchability_extended[[fleet]] <- c(
      fleet_catchability,
      fleet_catchability[n_years]
    )
  }

  mortality_F <- Reduce(`+`, fishing_mortality_at_size)
  m_fractions <- population_data[["m_fractions"]]
  mortality_Z_seasons <- lapply(mortality_M, function(stage_m) {
    list(
      m_fractions[1] * stage_m,
      m_fractions[2] * stage_m + mortality_F,
      m_fractions[3] * stage_m
    )
  })
  mortality_Z <- list(
    immature = mortality_M[["immature"]] + mortality_F,
    mature = mortality_M[["mature"]] + mortality_F
  )

  list(
    mortality_M = mortality_M,
    growth = growth,
    weight_at_size = weight_at_size,
    terminal_molt_probability = terminal_molt_probability,
    selectivity = selectivity,
    selectivity_extended = selectivity_extended,
    retention = retention,
    catchability_extended = catchability_extended,
    fishing_mortality_at_size = fishing_mortality_at_size,
    mortality_F = mortality_F,
    mortality_Z = mortality_Z,
    mortality_Z_seasons = mortality_Z_seasons,
    sum_selectivity = Reduce(`+`, selectivity)
  )
}

# Population dynamics --------------------------------------------------------

#' Numbers at size by sex and maturity stage, recruitment, and mature
#' biomass
#'
#' @return A list of both sexes' totals and `by_sex`, 1 list per sex. With 1
#'   sex, it is that sex's list.
#' @noRd
gmacs_dynamics <- function(
  module_parameters,
  model_data,
  population_data,
  biology
) {
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  sexes <- population_data[["sexes"]]
  recruitment_parameters <- module_parameters[["Recruitment"]]

  expected_recruitment <- per_year(
    exp(c(recruitment_parameters[["log_r"]])),
    n_years
  )
  recruitment_share <- if (length(sexes) == 1) {
    list(1)
  } else {
    # The proportion of each year's recruits that are female
    # (check_gmacs_sexes()).
    population_parameters <- module_parameters[["Population"]]
    is_input <- utils::hasName(population_parameters, "proportion_female")
    proportion_female <- if (is_input) {
      per_year(c(population_parameters[["proportion_female"]]), n_years)
    } else {
      inv_logit(
        0,
        1,
        per_year(c(population_parameters[["logit_proportion_female"]]), n_years)
      )
    }
    lapply(sexes, function(sex) {
      if (sex == "female") proportion_female else 1 - proportion_female
    })
  }

  by_sex <- lapply(seq_along(sexes), function(sex_index) {
    biology_for_sex <- if (length(sexes) == 1) {
      biology
    } else {
      biology[["by_sex"]][[sex_index]]
    }
    gmacs_dynamics_for_sex(
      module_parameters,
      model_data,
      population_data,
      biology_for_sex,
      sex_index,
      expected_recruitment,
      recruitment_share[[sex_index]]
    )
  })
  if (length(sexes) == 1) {
    return(by_sex[[1]])
  }
  names(by_sex) <- sexes
  sum_over_sexes <- function(name) {
    Reduce(`+`, lapply(by_sex, `[[`, name))
  }
  stage_over_sexes <- function(stage) {
    Reduce(`+`, lapply(by_sex, function(x) x[["numbers_at_size"]][[stage]]))
  }
  numbers_at_size <- list(
    immature = stage_over_sexes("immature"),
    mature = stage_over_sexes("mature")
  )
  list(
    numbers_at_size = numbers_at_size,
    numbers_at_size_immature = numbers_at_size[["immature"]],
    numbers_at_size_mature = numbers_at_size[["mature"]],
    total_numbers_at_size = sum_over_sexes("total_numbers_at_size"),
    expected_recruitment = expected_recruitment,
    spawning_biomass = sum_over_sexes("spawning_biomass"),
    biomass = sum_over_sexes("biomass"),
    by_sex = by_sex
  )
}

#' Numbers at size by maturity stage for 1 sex
#'
#' @param recruitment_share The share of each year's recruits of this sex
#'   (1 with 1 sex).
#' @noRd
gmacs_dynamics_for_sex <- function(
  module_parameters,
  model_data,
  population_data,
  biology,
  sex_index,
  expected_recruitment,
  recruitment_share
) {
  "[<-" <- RTMB::ADoverload("[<-")
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  n_sizes <- model_data[["n_sizes"]]
  sex <- population_data[["sexes"]][sex_index]
  population_parameters <- parameters_for_sex(
    module_parameters[["Population"]],
    sex
  )
  recruitment_parameters <- parameters_for_sex(
    module_parameters[["Recruitment"]],
    sex
  )

  mortality_Z_seasons <- biology[["mortality_Z_seasons"]]
  growth_transition <- biology[["growth"]][["growth_transition"]]
  weight_at_size <- biology[["weight_at_size"]]
  terminal_molt_probability <- biology[["terminal_molt_probability"]]

  recruit_size_distribution <- gamma_size_recruitment_distribution(
    size_edges = population_data[["size_edges"]],
    recruit_gamma_shape = exp(recruitment_parameters[["log_recruit_alpha"]]),
    recruit_gamma_scale = exp(recruitment_parameters[["log_recruit_beta"]]),
    max_recruit_size_bin = population_data[["max_recruit_size_bin"]]
  )
  recruits <- expected_recruitment * recruitment_share
  # Spawning biomass is each sex's mature biomass times its
  # spawning_biomass_weight. Without a weight, it is the mature biomass.
  has_spawning_weight <- utils::hasName(
    population_parameters,
    "spawning_biomass_weight"
  )
  spawning_weight <- if (has_spawning_weight) {
    c(population_parameters[["spawning_biomass_weight"]])[1]
  }

  numbers_at_size <- list(
    immature = matrix(0, n_years + 1, n_sizes),
    mature = matrix(0, n_years + 1, n_sizes)
  )
  numbers_season2 <- list(
    immature = matrix(0, n_years, n_sizes),
    mature = matrix(0, n_years, n_sizes)
  )
  spawning_biomass <- numeric(n_years)

  current_immature <- exp(c(population_parameters[["log_init_nal_immature"]]))
  current_mature <- exp(c(population_parameters[["log_init_nal_mature"]]))

  for (year in seq_len(n_years)) {
    # Season 1: survey at the start of the year, then pre-fishery M.
    numbers_at_size[["immature"]][year, ] <- current_immature
    numbers_at_size[["mature"]][year, ] <- current_mature
    immature_after_season1 <- current_immature *
      exp(-mortality_Z_seasons[["immature"]][[1]][year, ])
    mature_after_season1 <- current_mature *
      exp(-mortality_Z_seasons[["mature"]][[1]][year, ])

    # Season 2: fishery and concurrent natural mortality.
    numbers_season2[["immature"]][year, ] <- immature_after_season1
    numbers_season2[["mature"]][year, ] <- mature_after_season1
    immature_after_season2 <- immature_after_season1 *
      exp(-mortality_Z_seasons[["immature"]][[2]][year, ])
    mature_after_season2 <- mature_after_season1 *
      exp(-mortality_Z_seasons[["mature"]][[2]][year, ])

    # Season 3: mature biomass at the start of season 3, then post-fishery M,
    # molting, terminal molt, and recruitment.
    spawning_biomass[year] <- sum(
      mature_after_season2 * weight_at_size[year, ]
    )
    immature_survived <- immature_after_season2 *
      exp(-mortality_Z_seasons[["immature"]][[3]][year, ])
    mature_survived <- mature_after_season2 *
      exp(-mortality_Z_seasons[["mature"]][[3]][year, ])

    molted <- c(immature_survived %*% growth_transition)
    maturing <- molted * terminal_molt_probability[year, ]
    current_immature <- molted *
      (1 - terminal_molt_probability[year, ]) +
      recruits[year] * recruit_size_distribution
    current_mature <- mature_survived + maturing
  }
  numbers_at_size[["immature"]][n_years + 1, ] <- current_immature
  numbers_at_size[["mature"]][n_years + 1, ] <- current_mature
  if (!is.null(spawning_weight)) {
    spawning_biomass <- spawning_weight * spawning_biomass
  }

  total_numbers_at_size <- numbers_at_size[["immature"]] +
    numbers_at_size[["mature"]]
  population <- list(
    numbers_at_size = numbers_at_size,
    numbers_at_size_immature = numbers_at_size[["immature"]],
    numbers_at_size_mature = numbers_at_size[["mature"]],
    total_numbers_at_size = total_numbers_at_size,
    numbers_season2 = numbers_season2,
    expected_recruitment = recruits,
    recruit_size_distribution = recruit_size_distribution,
    spawning_biomass = spawning_biomass,
    biomass = RTMB::rowSums(total_numbers_at_size * weight_at_size)
  )
  if (!is.null(biology[["growth"]][["growth_increment_expected"]])) {
    population[["growth_increment_expected"]] <-
      biology[["growth"]][["growth_increment_expected"]]
    population[["log_growth_increment_expected"]] <-
      biology[["growth"]][["log_growth_increment_expected"]]
  }
  population
}

# Fleet predictions ----------------------------------------------------------

#' Catch, index, and size compositions by fleet for the GMACS model
#'
#' Each fleet's list has the predictions of both sexes together, and, with 2
#' sexes, `by_sex` with each sex's predictions. Weights are applied by sex
#' before the sexes are added, as each sex has its own weight at length.
#' @noRd
gmacs_fleet_predictions <- function(
  module_parameters,
  model_data,
  biology,
  population
) {
  n_years <- model_data[["n_years"]]
  sexes <- model_data[["populations"]][[1]][["sexes"]]
  biology_by_sex <- if (length(sexes) == 1) {
    list(biology)
  } else {
    biology[["by_sex"]]
  }
  population_by_sex <- if (length(sexes) == 1) {
    list(population)
  } else {
    population[["by_sex"]]
  }

  predictions <- list()
  for (fleet in names(model_data[["fleets"]])) {
    fleet_data <- model_data[["fleets"]][[fleet]]
    annual_f <- biology[["annual_f"]][[fleet]]
    at_size <- lapply(seq_along(sexes), function(sex_index) {
      gmacs_fleet_at_size(
        biology_by_sex[[sex_index]],
        population_by_sex[[sex_index]],
        fleet,
        fleet_data,
        annual_f,
        n_years
      )
    })
    # Series are named by sex, and "both" for a series of both sexes
    # together (sex NA), which is every series of a model with 1 sex.
    series_by_sex <- stats::setNames(
      fleet_data[["series"]],
      vapply(
        fleet_data[["series"]],
        function(series) {
          if (is.na(series[["sex"]])) "both" else series[["sex"]]
        },
        character(1)
      )
    )
    series_for <- function(sex_name) {
      if (utils::hasName(series_by_sex, sex_name)) {
        series_by_sex[[sex_name]]
      } else {
        list(index_maturity = NA_character_, size_comp = list())
      }
    }
    fleet_predictions <- gmacs_series_predictions(
      at_size,
      series_for("both"),
      fleet_data
    )
    if (length(sexes) > 1) {
      fleet_predictions[["by_sex"]] <- lapply(
        stats::setNames(seq_along(sexes), sexes),
        function(sex_index) {
          gmacs_series_predictions(
            at_size[sex_index],
            series_for(sexes[sex_index]),
            fleet_data
          )
        }
      )
    }
    predictions[[fleet]] <- fleet_predictions
  }
  predictions
}

#' 1 fleet's catch and index numbers and weights at size for 1 sex
#' @noRd
gmacs_fleet_at_size <- function(
  biology,
  population,
  fleet,
  fleet_data,
  annual_f,
  n_years
) {
  weight_model_years <- biology[["weight_at_size"]][
    seq_len(n_years),
    ,
    drop = FALSE
  ]
  numbers_season2_immature <- population[["numbers_season2"]][["immature"]]
  numbers_season2_mature <- population[["numbers_season2"]][["mature"]]
  mortality_Z_season2_immature <- biology[["mortality_Z_seasons"]][[
    "immature"
  ]][[2]]
  mortality_Z_season2_mature <- biology[["mortality_Z_seasons"]][["mature"]][[
    2
  ]]

  baranov_catch <- function(capture_selectivity) {
    fishing_mortality_at_size <- annual_f * capture_selectivity
    numbers_season2_immature *
      fishing_mortality_at_size *
      (1 - exp(-mortality_Z_season2_immature)) /
      mortality_Z_season2_immature +
      numbers_season2_mature *
        fishing_mortality_at_size *
        (1 - exp(-mortality_Z_season2_mature)) /
        mortality_Z_season2_mature
  }
  selectivity_fleet <- biology[["selectivity"]][[fleet]]
  retention_fleet <- biology[["retention"]][[fleet]]
  catch_numbers_at_size <- baranov_catch(selectivity_fleet)
  catch_retained_numbers_at_size <- baranov_catch(
    selectivity_fleet * retention_fleet
  )
  catch_discarded_numbers_at_size <- baranov_catch(
    selectivity_fleet * (1 - retention_fleet)
  )

  index_years <- seq_len(fleet_data[["n_index_years"]])
  selectivity_index <-
    biology[["selectivity_extended"]][[fleet]][index_years, , drop = FALSE]
  catchability <- biology[["catchability_extended"]][[fleet]][index_years]
  index_numbers <- function(stage) {
    numbers <- population[["numbers_at_size"]][[stage]]
    catchability * selectivity_index * numbers[index_years, , drop = FALSE]
  }
  list(
    catch_numbers_at_size = catch_numbers_at_size,
    catch_weight_at_size = catch_numbers_at_size * weight_model_years,
    catch_retained_numbers_at_size = catch_retained_numbers_at_size,
    catch_retained_weight_at_size = catch_retained_numbers_at_size *
      weight_model_years,
    catch_discarded_numbers_at_size = catch_discarded_numbers_at_size,
    catch_discarded_weight_at_size = catch_discarded_numbers_at_size *
      weight_model_years,
    index_numbers_immature = index_numbers("immature"),
    index_numbers_mature = index_numbers("mature"),
    weight_index = biology[["weight_at_size"]][index_years, , drop = FALSE]
  )
}

#' Predictions of 1 data series of 1 fleet: 1 sex, or the sexes added
#'
#' @param at_size The fleet's numbers and weights at size of each sex in
#'   the series (gmacs_fleet_at_size()). With 1 sex, the sum is
#'   that sex's values.
#' @param series The series' `index_maturity` and observed `size_comp`.
#' @noRd
gmacs_series_predictions <- function(at_size, series, fleet_data) {
  sum_over_sexes <- function(name) Reduce(`+`, lapply(at_size, `[[`, name))
  catch_numbers_at_size <- sum_over_sexes("catch_numbers_at_size")
  catch_retained_numbers_at_size <-
    sum_over_sexes("catch_retained_numbers_at_size")
  catch_discarded_numbers_at_size <-
    sum_over_sexes("catch_discarded_numbers_at_size")
  catch_weight_at_size <- sum_over_sexes("catch_weight_at_size")
  catch_retained_weight_at_size <-
    sum_over_sexes("catch_retained_weight_at_size")
  catch_discarded_weight_at_size <-
    sum_over_sexes("catch_discarded_weight_at_size")

  catch_numbers <- RTMB::rowSums(catch_numbers_at_size)
  catch_weight <- RTMB::rowSums(catch_weight_at_size)
  catch_retained_numbers <- RTMB::rowSums(catch_retained_numbers_at_size)
  catch_retained_weight <- RTMB::rowSums(catch_retained_weight_at_size)
  catch_discarded_numbers <- RTMB::rowSums(catch_discarded_numbers_at_size)
  catch_discarded_weight <- RTMB::rowSums(catch_discarded_weight_at_size)

  catch_expected <- if (fleet_data[["observed_catch_units"]] == "number") {
    catch_numbers
  } else {
    catch_weight
  }
  catch_retained_expected <- if (
    fleet_data[["observed_catch_retained_units"]] == "number"
  ) {
    catch_retained_numbers
  } else {
    catch_retained_weight
  }
  catch_discarded_expected <- if (
    fleet_data[["observed_catch_discarded_units"]] == "number"
  ) {
    catch_discarded_numbers
  } else {
    catch_discarded_weight
  }

  index_maturity <- series[["index_maturity"]]
  index_numbers_by_sex <- lapply(at_size, function(sex_at_size) {
    if (identical(index_maturity, "mature")) {
      sex_at_size[["index_numbers_mature"]]
    } else if (identical(index_maturity, "immature")) {
      sex_at_size[["index_numbers_immature"]]
    } else {
      sex_at_size[["index_numbers_immature"]] +
        sex_at_size[["index_numbers_mature"]]
    }
  })
  index_numbers_at_size <- Reduce(`+`, index_numbers_by_sex)
  index_weight_at_size <- Reduce(
    `+`,
    lapply(
      seq_along(at_size),
      function(i) index_numbers_by_sex[[i]] * at_size[[i]][["weight_index"]]
    )
  )
  index_numbers_immature <- sum_over_sexes("index_numbers_immature")
  index_numbers_mature <- sum_over_sexes("index_numbers_mature")
  index_numbers <- RTMB::rowSums(index_numbers_at_size)
  index_weight <- RTMB::rowSums(index_weight_at_size)
  index_expected <- if (fleet_data[["observed_index_units"]] == "number") {
    index_numbers
  } else {
    index_weight
  }

  # A series has only the size compositions in its data, such as retained
  # and discarded, or immature and mature.
  observed_compositions <- series[["size_comp"]]
  observed_composition <- function(name) {
    if (utils::hasName(observed_compositions, name)) {
      observed_compositions[[name]]
    }
  }
  total_numbers_for_composition <- if (fleet_data[["has_catch"]]) {
    catch_numbers_at_size
  } else {
    index_numbers_immature + index_numbers_mature
  }
  # evaluate_age_comp() normalizes each year's numbers across bins and scales
  # by the observed sample size, which applies directly to length bins.
  composition_total <- evaluate_age_comp(
    #--TODO: want to create a size-specific version
    total_numbers_for_composition,
    observed_composition("sizecomp_proportion")
  )
  composition_retained <- evaluate_age_comp(
    catch_retained_numbers_at_size,
    observed_composition("sizecomp_retained_proportion")
  )
  composition_discarded <- evaluate_age_comp(
    catch_discarded_numbers_at_size,
    observed_composition("sizecomp_discarded_proportion")
  )
  composition_immature <- evaluate_age_comp(
    index_numbers_immature,
    observed_composition("sizecomp_immature_proportion")
  )
  composition_mature <- evaluate_age_comp(
    index_numbers_mature,
    observed_composition("sizecomp_mature_proportion")
  )

  list(
    catch_numbers_at_size = catch_numbers_at_size,
    catch_weight_at_size = catch_weight_at_size,
    catch_retained_numbers_at_size = catch_retained_numbers_at_size,
    catch_retained_weight_at_size = catch_retained_weight_at_size,
    catch_discarded_numbers_at_size = catch_discarded_numbers_at_size,
    catch_discarded_weight_at_size = catch_discarded_weight_at_size,
    index_numbers_at_size = index_numbers_at_size,
    index_weight_at_size = index_weight_at_size,
    catch_numbers = catch_numbers,
    catch_weight = catch_weight,
    catch_retained_numbers = catch_retained_numbers,
    catch_retained_weight = catch_retained_weight,
    catch_discarded_numbers = catch_discarded_numbers,
    catch_discarded_weight = catch_discarded_weight,
    index_numbers = index_numbers,
    index_weight = index_weight,
    catch_expected = catch_expected,
    catch_retained_expected = catch_retained_expected,
    catch_discarded_expected = catch_discarded_expected,
    index_expected = index_expected,
    log_catch_expected = log(catch_expected),
    log_catch_retained_expected = log(catch_retained_expected),
    log_catch_discarded_expected = log(catch_discarded_expected),
    log_index_expected = log(index_expected),
    sizecomp_expected = composition_total[["expected"]],
    sizecomp_proportion = composition_total[["proportion"]],
    sizecomp_retained_expected = composition_retained[["expected"]],
    sizecomp_retained_proportion = composition_retained[["proportion"]],
    sizecomp_discarded_expected = composition_discarded[["expected"]],
    sizecomp_discarded_proportion = composition_discarded[["proportion"]],
    sizecomp_immature_expected = composition_immature[["expected"]],
    sizecomp_immature_proportion = composition_immature[["proportion"]],
    sizecomp_mature_expected = composition_mature[["expected"]],
    sizecomp_mature_proportion = composition_mature[["proportion"]]
  )
}
