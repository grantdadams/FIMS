# Catch-at-length model: predictions
#
# catch_at_length() predicts biology, mortality, population numbers at length
# by maturity stage, and each fleet's catch, index, and length compositions.
# fims_model() (R/model.R) calls it, then adds the likelihood and reports.
#
# Within-year order (3 seasons with natural mortality fractions m_fractions):
# 1. Season 1 (start of year): survey index and survey length compositions,
#    followed by natural mortality M * m_fractions[1].
# 2. Season 2 (fishery): continuous fishing mortality F and natural mortality
#    M * m_fractions[2]. Baranov catch (total, retained, and discarded) and
#    fishery length compositions come from season 2 numbers and mortality.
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

#' Predictions of the catch-at-length model
#'
#' @param module_parameters Parameters grouped by module (group_parameters()).
#' @param model_data The `model_data` element of initialize_fims().
#' @return A list with `biology`, `population`, and `fleets` (a list by fleet).
#'   `population` and each fleet hold the values of both sexes together, and
#'   with 2 sexes also `by_sex`. With 2 sexes, `biology` holds each sex's
#'   values in `by_sex`.
#' @noRd
catch_at_length <- function(module_parameters, model_data) {
  population_data <- model_data[["populations"]][[1]]
  biology <- catch_at_length_biology(
    module_parameters, model_data, population_data
  )
  population <- catch_at_length_dynamics(
    module_parameters, model_data, population_data, biology
  )
  list(
    biology = biology,
    population = population,
    fleets = catch_at_length_fleet_predictions(
      module_parameters, model_data, biology, population
    )
  )
}

# Biology and mortality ------------------------------------------------------

#' Natural mortality, growth transition, selectivity, retention, and fishing
#' mortality for the catch-at-length model
#'
#' @return A list with each fleet's `annual_f` and `discard_mortality`.
#'   With 2 sexes, it also has `by_sex`, 1 list per sex. With 1 sex, that
#'   sex's values are at the top level instead.
#' @noRd
catch_at_length_biology <- function(module_parameters, model_data,
                                    population_data) {
  n_years <- model_data[["n_years"]]
  sexes <- population_data[["sexes"]]

  # F and discard mortality belong to the fleet, so both sexes share them.
  annual_f <- list()
  discard_mortality <- list()
  for (fleet in names(model_data[["fleets"]])) {
    fleet_parameters <- module_parameters[["Fleet"]][[fleet]]
    annual_f[[fleet]] <- per_year(
      exp(c(fleet_parameters[["log_Fmort"]])), n_years
    )
    # A fleet with no discard_mortality row has a discard mortality of 1.
    has_discard_mortality <- utils::hasName(
      fleet_parameters, "discard_mortality"
    )
    discard_mortality[[fleet]] <- if (has_discard_mortality) {
      c(fleet_parameters[["discard_mortality"]])[1]
    } else {
      1
    }
  }

  by_sex <- lapply(seq_along(sexes), function(sex_index) {
    catch_at_length_biology_for_sex(
      module_parameters, model_data, population_data, sex_index,
      annual_f, discard_mortality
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
catch_at_length_biology_for_sex <- function(module_parameters, model_data,
                                            population_data, sex_index,
                                            annual_f, discard_mortality) {
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  n_lengths <- model_data[["n_lengths"]]
  length_midpoints <- population_data[["length_midpoints"]]
  module_types <- population_data[["module_types"]]
  sex <- population_data[["sexes"]][sex_index]
  population_parameters <- parameters_for_sex(
    module_parameters[["Population"]], sex
  )

  # Each maturity stage has its own M, by year or as 1 value: log_M for
  # mature and log_M_immature for immature.
  mortality_m_mature <- exp(
    per_year(c(population_parameters[["log_M"]]), n_years)
  )
  mortality_m_immature <- exp(
    per_year(c(population_parameters[["log_M_immature"]]), n_years)
  )
  mortality_M <- list(
    immature = RTMB::matrix(mortality_m_immature, n_years, n_lengths),
    mature = RTMB::matrix(mortality_m_mature, n_years, n_lengths)
  )

  growth <- do.call(
    growth_modules[[module_types[["growth"]]]][["evaluate"]],
    c(
      population_data[["growth_inputs"]][[sex_index]],
      parameters_for_sex(module_parameters[["Growth"]], sex)
    )
  )
  # Each row of the growth transition is a population length bin before a
  # molt, and each column a bin after it. R would recycle a transition with
  # the wrong number of columns into numbers at length without an error.
  growth_transition <- growth[["growth_transition"]]
  transition_size <- c(NROW(growth_transition), NCOL(growth_transition))
  if (any(transition_size != n_lengths)) {
    growth_type <- module_types[["growth"]]
    cli::cli_abort(c(
      "x" = "Growth module type {.val {growth_type}} returned
      {.code growth_transition} of size {.val {transition_size[1]}} x
      {.val {transition_size[2]}}.",
      "i" = "It needs 1 row and 1 column per population length bin
      ({.val {n_lengths}} x {.val {n_lengths}}).",
      "i" = "Check what its {.code evaluate} function in
      {.code growth_modules} in {.file R/growth.R} returns."
    ))
  }
  # R would also recycle a recruit length distribution of the wrong length.
  n_recruit_bins <- length(growth[["recruit_length_distribution"]])
  if (n_recruit_bins != n_lengths) {
    cli::cli_abort(c(
      "x" = "Growth module type {.val {module_types[['growth']]}} returned
      {.code recruit_length_distribution} of length {.val {n_recruit_bins}}.",
      "i" = "It needs 1 value per population length bin
      ({.val {n_lengths}}).",
      "i" = "Check what its {.code evaluate} function in
      {.code growth_modules} in {.file R/growth.R} returns."
    ))
  }
  weight_at_length <- population_data[["weight_at_length"]][[sex_index]]
  terminal_molt_probability <-
    population_data[["terminal_molt_probability"]][[sex_index]]

  selectivity <- list()
  selectivity_extended <- list()
  retention <- list()
  catchability_extended <- list()
  fishing_mortality_at_length <- list()

  for (fleet in names(model_data[["fleets"]])) {
    fleet_data <- model_data[["fleets"]][[fleet]]
    fleet_module_types <- fleet_data[["module_types"]]
    selectivity_fleet <- evaluate_by_year(
      selectivity_functions, fleet_module_types[["selectivity"]][[sex_index]],
      length_midpoints,
      parameters_for_sex(module_parameters[["Selectivity"]][[fleet]], sex),
      n_years
    )
    selectivity[[fleet]] <- selectivity_fleet
    # A survey in the year after the last model year (the terminal molt data
    # run 1 year longer) uses the last model year's selectivity and q.
    selectivity_extended[[fleet]] <- rbind(
      selectivity_fleet, selectivity_fleet[n_years, ]
    )

    retention_type <- fleet_module_types[["retention"]][[sex_index]]
    # Without Retention rows, a fleet with only discarded catch discards all
    # of it and any other fleet keeps all of it (see
    # initialize_catch_at_length_fleet()).
    retention[[fleet]] <- if (length(retention_type) > 0) {
      evaluate_by_year(
        retention_functions, retention_type, length_midpoints,
        parameters_for_sex(module_parameters[["Retention"]][[fleet]], sex),
        n_years
      )
    } else if (isTRUE(fleet_data[["has_catch_discarded"]]) &&
      !isTRUE(fleet_data[["has_catch_retained"]])) {
      matrix(0, n_years, n_lengths)
    } else {
      matrix(1, n_years, n_lengths)
    }

    # Retained crabs all die, and discarded crabs die at the discard
    # mortality rate. Only the crabs that die count toward fishing mortality.
    vulnerability <- selectivity_fleet * (
      retention[[fleet]] +
        (1 - retention[[fleet]]) * discard_mortality[[fleet]]
    )
    fishing_mortality_at_length[[fleet]] <- annual_f[[fleet]] * vulnerability

    # A sex's own log_q, if it has one, or the fleet's.
    fleet_parameters <- parameters_for_sex(
      module_parameters[["Fleet"]][[fleet]], sex
    )
    fleet_catchability <- per_year(exp(c(fleet_parameters[["log_q"]])), n_years)
    catchability_extended[[fleet]] <- c(
      fleet_catchability, fleet_catchability[n_years]
    )
  }

  mortality_F <- Reduce(`+`, fishing_mortality_at_length)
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
    weight_at_length = weight_at_length,
    terminal_molt_probability = terminal_molt_probability,
    selectivity = selectivity,
    selectivity_extended = selectivity_extended,
    retention = retention,
    catchability_extended = catchability_extended,
    fishing_mortality_at_length = fishing_mortality_at_length,
    mortality_F = mortality_F,
    mortality_Z = mortality_Z,
    mortality_Z_seasons = mortality_Z_seasons,
    sum_selectivity = Reduce(`+`, selectivity)
  )
}

# Population dynamics --------------------------------------------------------

#' Numbers at length by sex and maturity stage, recruitment, and mature
#' biomass
#'
#' @return A list of both sexes' totals and `by_sex`, 1 list per sex. With 1
#'   sex, it is that sex's list.
#' @noRd
catch_at_length_dynamics <- function(module_parameters, model_data,
                                     population_data, biology) {
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  sexes <- population_data[["sexes"]]
  recruitment_parameters <- module_parameters[["Recruitment"]]

  expected_recruitment <- per_year(
    exp(c(recruitment_parameters[["log_r"]])), n_years
  )
  recruitment_share <- if (length(sexes) == 1) {
    list(1)
  } else {
    # The proportion of each year's recruits that are female
    # (check_catch_at_length_sexes()).
    population_parameters <- module_parameters[["Population"]]
    is_input <- utils::hasName(population_parameters, "proportion_female")
    proportion_female <- if (is_input) {
      per_year(c(population_parameters[["proportion_female"]]), n_years)
    } else {
      inv_logit(
        0, 1,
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
    catch_at_length_dynamics_for_sex(
      module_parameters, model_data, population_data, biology_for_sex,
      sex_index, expected_recruitment, recruitment_share[[sex_index]]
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
    Reduce(`+`, lapply(by_sex, function(x) x[["numbers_at_length"]][[stage]]))
  }
  numbers_at_length <- list(
    immature = stage_over_sexes("immature"),
    mature = stage_over_sexes("mature")
  )
  list(
    numbers_at_length = numbers_at_length,
    numbers_at_length_immature = numbers_at_length[["immature"]],
    numbers_at_length_mature = numbers_at_length[["mature"]],
    total_numbers_at_length = sum_over_sexes("total_numbers_at_length"),
    expected_recruitment = expected_recruitment,
    spawning_biomass = sum_over_sexes("spawning_biomass"),
    biomass = sum_over_sexes("biomass"),
    by_sex = by_sex
  )
}

#' Numbers at length by maturity stage for 1 sex
#'
#' @param recruitment_share The share of each year's recruits of this sex
#'   (1 with 1 sex).
#' @noRd
catch_at_length_dynamics_for_sex <- function(module_parameters, model_data,
                                             population_data, biology,
                                             sex_index, expected_recruitment,
                                             recruitment_share) {
  "[<-" <- RTMB::ADoverload("[<-")
  "c" <- RTMB::ADoverload("c")
  n_years <- model_data[["n_years"]]
  n_lengths <- model_data[["n_lengths"]]
  sex <- population_data[["sexes"]][sex_index]
  population_parameters <- parameters_for_sex(
    module_parameters[["Population"]], sex
  )
  mortality_Z_seasons <- biology[["mortality_Z_seasons"]]
  growth_transition <- biology[["growth"]][["growth_transition"]]
  weight_at_length <- biology[["weight_at_length"]]
  terminal_molt_probability <- biology[["terminal_molt_probability"]]

  recruit_length_distribution <- biology[["growth"]][["recruit_length_distribution"]]
  recruits <- expected_recruitment * recruitment_share
  # Spawning biomass is each sex's mature biomass times its
  # spawning_biomass_weight. Without a weight, it is the mature biomass.
  has_spawning_weight <- utils::hasName(
    population_parameters, "spawning_biomass_weight"
  )
  spawning_weight <- if (has_spawning_weight) {
    c(population_parameters[["spawning_biomass_weight"]])[1]
  }

  numbers_at_length <- list(
    immature = matrix(0, n_years + 1, n_lengths),
    mature = matrix(0, n_years + 1, n_lengths)
  )
  numbers_season2 <- list(
    immature = matrix(0, n_years, n_lengths),
    mature = matrix(0, n_years, n_lengths)
  )
  spawning_biomass <- numeric(n_years)

  current_immature <- exp(c(population_parameters[["log_init_nal_immature"]]))
  current_mature <- exp(c(population_parameters[["log_init_nal_mature"]]))

  for (year in seq_len(n_years)) {
    # Season 1: survey at the start of the year, then pre-fishery M.
    numbers_at_length[["immature"]][year, ] <- current_immature
    numbers_at_length[["mature"]][year, ] <- current_mature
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
      mature_after_season2 * weight_at_length[year, ]
    )
    immature_survived <- immature_after_season2 *
      exp(-mortality_Z_seasons[["immature"]][[3]][year, ])
    mature_survived <- mature_after_season2 *
      exp(-mortality_Z_seasons[["mature"]][[3]][year, ])

    molted <- c(immature_survived %*% growth_transition)
    maturing <- molted * terminal_molt_probability[year, ]
    current_immature <- molted * (1 - terminal_molt_probability[year, ]) +
      recruits[year] * recruit_length_distribution
    current_mature <- mature_survived + maturing
  }
  numbers_at_length[["immature"]][n_years + 1, ] <- current_immature
  numbers_at_length[["mature"]][n_years + 1, ] <- current_mature
  if (!is.null(spawning_weight)) {
    spawning_biomass <- spawning_weight * spawning_biomass
  }

  total_numbers_at_length <- numbers_at_length[["immature"]] +
    numbers_at_length[["mature"]]
  population <- list(
    numbers_at_length = numbers_at_length,
    numbers_at_length_immature = numbers_at_length[["immature"]],
    numbers_at_length_mature = numbers_at_length[["mature"]],
    total_numbers_at_length = total_numbers_at_length,
    numbers_season2 = numbers_season2,
    expected_recruitment = recruits,
    recruit_length_distribution = recruit_length_distribution,
    spawning_biomass = spawning_biomass,
    biomass = RTMB::rowSums(total_numbers_at_length * weight_at_length)
  )
  if (utils::hasName(biology[["growth"]], "growth_increment_expected")) {
    population[["growth_increment_expected"]] <-
      biology[["growth"]][["growth_increment_expected"]]
    population[["log_growth_increment_expected"]] <-
      biology[["growth"]][["log_growth_increment_expected"]]
  }
  population
}

# Fleet predictions ----------------------------------------------------------

#' Catch, index, and length compositions by fleet for the catch-at-length model
#'
#' Each fleet's list has the predictions of both sexes together, and, with 2
#' sexes, `by_sex` with each sex's predictions. Weights are applied by sex
#' before the sexes are added, as each sex has its own weight at length.
#' @noRd
catch_at_length_fleet_predictions <- function(module_parameters, model_data,
                                              biology, population) {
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
    at_length <- lapply(seq_along(sexes), function(sex_index) {
      catch_at_length_fleet_at_length(
        biology_by_sex[[sex_index]], population_by_sex[[sex_index]],
        fleet, fleet_data, annual_f, n_years
      )
    })
    # Series are named by sex, and "both" for a series of both sexes
    # together (sex NA), which is every series of a model with 1 sex.
    series_by_sex <- stats::setNames(
      fleet_data[["series"]],
      vapply(fleet_data[["series"]], function(series) {
        if (is.na(series[["sex"]])) "both" else series[["sex"]]
      }, character(1))
    )
    series_for <- function(sex_name) {
      if (utils::hasName(series_by_sex, sex_name)) {
        series_by_sex[[sex_name]]
      } else {
        list(length_comp = list())
      }
    }
    fleet_predictions <- catch_at_length_series_predictions(
      at_length, series_for("both"), fleet_data
    )
    if (length(sexes) > 1) {
      fleet_predictions[["by_sex"]] <- lapply(
        stats::setNames(seq_along(sexes), sexes),
        function(sex_index) {
          catch_at_length_series_predictions(
            at_length[sex_index], series_for(sexes[sex_index]), fleet_data
          )
        }
      )
    }
    predictions[[fleet]] <- fleet_predictions
  }
  predictions
}

#' 1 fleet's catch and index numbers and weights at length for 1 sex
#' @noRd
catch_at_length_fleet_at_length <- function(biology, population, fleet,
                                            fleet_data, annual_f, n_years) {
  weight_model_years <- biology[["weight_at_length"]][seq_len(n_years), , drop = FALSE]
  numbers_season2_immature <- population[["numbers_season2"]][["immature"]]
  numbers_season2_mature <- population[["numbers_season2"]][["mature"]]
  mortality_Z_season2_immature <- biology[["mortality_Z_seasons"]][["immature"]][[2]]
  mortality_Z_season2_mature <- biology[["mortality_Z_seasons"]][["mature"]][[2]]

  baranov_catch <- function(capture_selectivity) {
    fishing_mortality_at_length <- annual_f * capture_selectivity
    numbers_season2_immature * fishing_mortality_at_length *
      (1 - exp(-mortality_Z_season2_immature)) / mortality_Z_season2_immature +
      numbers_season2_mature * fishing_mortality_at_length *
        (1 - exp(-mortality_Z_season2_mature)) / mortality_Z_season2_mature
  }
  selectivity_fleet <- biology[["selectivity"]][[fleet]]
  retention_fleet <- biology[["retention"]][[fleet]]
  catch_numbers_at_length <- baranov_catch(selectivity_fleet)
  catch_retained_numbers_at_length <- baranov_catch(
    selectivity_fleet * retention_fleet
  )
  catch_discarded_numbers_at_length <- baranov_catch(
    selectivity_fleet * (1 - retention_fleet)
  )

  index_years <- seq_len(fleet_data[["n_index_years"]])
  selectivity_index <-
    biology[["selectivity_extended"]][[fleet]][index_years, , drop = FALSE]
  catchability <- biology[["catchability_extended"]][[fleet]][index_years]
  index_numbers <- function(stage) {
    numbers <- population[["numbers_at_length"]][[stage]]
    catchability * selectivity_index * numbers[index_years, , drop = FALSE]
  }
  list(
    catch_numbers_at_length = catch_numbers_at_length,
    catch_weight_at_length = catch_numbers_at_length * weight_model_years,
    catch_retained_numbers_at_length = catch_retained_numbers_at_length,
    catch_retained_weight_at_length =
      catch_retained_numbers_at_length * weight_model_years,
    catch_discarded_numbers_at_length = catch_discarded_numbers_at_length,
    catch_discarded_weight_at_length =
      catch_discarded_numbers_at_length * weight_model_years,
    index_numbers_immature = index_numbers("immature"),
    index_numbers_mature = index_numbers("mature"),
    weight_index = biology[["weight_at_length"]][index_years, , drop = FALSE]
  )
}

#' Predictions of 1 data series of 1 fleet: 1 sex, or the sexes added
#'
#' @param at_length The fleet's numbers and weights at length of each sex in
#'   the series (catch_at_length_fleet_at_length()). With 1 sex, the sum is
#'   that sex's values.
#' @param series The series' observed `length_comp`.
#' @param fleet_data The fleet's model data: its units, whether it has catch,
#'   and `index_maturity`, the stage of every index of the fleet.
#' @noRd
catch_at_length_series_predictions <- function(at_length, series, fleet_data) {
  sum_over_sexes <- function(name) Reduce(`+`, lapply(at_length, `[[`, name))
  catch_numbers_at_length <- sum_over_sexes("catch_numbers_at_length")
  catch_retained_numbers_at_length <-
    sum_over_sexes("catch_retained_numbers_at_length")
  catch_discarded_numbers_at_length <-
    sum_over_sexes("catch_discarded_numbers_at_length")
  catch_weight_at_length <- sum_over_sexes("catch_weight_at_length")
  catch_retained_weight_at_length <-
    sum_over_sexes("catch_retained_weight_at_length")
  catch_discarded_weight_at_length <-
    sum_over_sexes("catch_discarded_weight_at_length")

  catch_numbers <- RTMB::rowSums(catch_numbers_at_length)
  catch_weight <- RTMB::rowSums(catch_weight_at_length)
  catch_retained_numbers <- RTMB::rowSums(catch_retained_numbers_at_length)
  catch_retained_weight <- RTMB::rowSums(catch_retained_weight_at_length)
  catch_discarded_numbers <- RTMB::rowSums(catch_discarded_numbers_at_length)
  catch_discarded_weight <- RTMB::rowSums(catch_discarded_weight_at_length)

  catch_expected <- if (fleet_data[["observed_catch_units"]] == "number") {
    catch_numbers
  } else {
    catch_weight
  }
  catch_retained_expected <- if (fleet_data[["observed_catch_retained_units"]] == "number") {
    catch_retained_numbers
  } else {
    catch_retained_weight
  }
  catch_discarded_expected <- if (fleet_data[["observed_catch_discarded_units"]] == "number") {
    catch_discarded_numbers
  } else {
    catch_discarded_weight
  }

  index_maturity <- fleet_data[["index_maturity"]]
  index_numbers_by_sex <- lapply(at_length, function(sex_at_length) {
    if (identical(index_maturity, "mature")) {
      sex_at_length[["index_numbers_mature"]]
    } else if (identical(index_maturity, "immature")) {
      sex_at_length[["index_numbers_immature"]]
    } else {
      sex_at_length[["index_numbers_immature"]] +
        sex_at_length[["index_numbers_mature"]]
    }
  })
  index_numbers_at_length <- Reduce(`+`, index_numbers_by_sex)
  index_weight_at_length <- Reduce(`+`, lapply(
    seq_along(at_length),
    function(i) index_numbers_by_sex[[i]] * at_length[[i]][["weight_index"]]
  ))
  index_numbers_immature <- sum_over_sexes("index_numbers_immature")
  index_numbers_mature <- sum_over_sexes("index_numbers_mature")
  index_numbers <- RTMB::rowSums(index_numbers_at_length)
  index_weight <- RTMB::rowSums(index_weight_at_length)
  index_expected <- if (fleet_data[["observed_index_units"]] == "number") {
    index_numbers
  } else {
    index_weight
  }

  # A series has only the length compositions in its data, such as retained
  # and discarded, or immature and mature.
  observed_compositions <- series[["length_comp"]]
  observed_composition <- function(name) {
    if (utils::hasName(observed_compositions, name)) {
      observed_compositions[[name]]
    }
  }
  total_numbers_for_composition <- if (fleet_data[["has_catch"]]) {
    catch_numbers_at_length
  } else {
    index_numbers_immature + index_numbers_mature
  }
  # evaluate_age_comp() normalizes each year's numbers across bins and scales
  # by the observed sample size, which applies directly to length bins.
  composition_total <- evaluate_age_comp(
    total_numbers_for_composition,
    observed_composition("lengthcomp_proportion")
  )
  composition_retained <- evaluate_age_comp(
    catch_retained_numbers_at_length,
    observed_composition("lengthcomp_retained_proportion")
  )
  composition_discarded <- evaluate_age_comp(
    catch_discarded_numbers_at_length,
    observed_composition("lengthcomp_discarded_proportion")
  )
  composition_immature <- evaluate_age_comp(
    index_numbers_immature,
    observed_composition("lengthcomp_immature_proportion")
  )
  composition_mature <- evaluate_age_comp(
    index_numbers_mature,
    observed_composition("lengthcomp_mature_proportion")
  )

  list(
    catch_numbers_at_length = catch_numbers_at_length,
    catch_weight_at_length = catch_weight_at_length,
    catch_retained_numbers_at_length = catch_retained_numbers_at_length,
    catch_retained_weight_at_length = catch_retained_weight_at_length,
    catch_discarded_numbers_at_length = catch_discarded_numbers_at_length,
    catch_discarded_weight_at_length = catch_discarded_weight_at_length,
    index_numbers_at_length = index_numbers_at_length,
    index_weight_at_length = index_weight_at_length,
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
    lengthcomp_expected = composition_total[["expected"]],
    lengthcomp_proportion = composition_total[["proportion"]],
    lengthcomp_retained_expected = composition_retained[["expected"]],
    lengthcomp_retained_proportion = composition_retained[["proportion"]],
    lengthcomp_discarded_expected = composition_discarded[["expected"]],
    lengthcomp_discarded_proportion = composition_discarded[["proportion"]],
    lengthcomp_immature_expected = composition_immature[["expected"]],
    lengthcomp_immature_proportion = composition_immature[["proportion"]],
    lengthcomp_mature_expected = composition_mature[["expected"]],
    lengthcomp_mature_proportion = composition_mature[["proportion"]]
  )
}
