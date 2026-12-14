# Model data: what the model reads besides parameters
#
# The data are read with the FIMSFrame helpers (model_catch(),
# model_age_comp(), resolve_*(), parse_data_distribution()), so the rules for
# missing values, units and length bins are kept in 1 place. They are stored
# by population and by fleet:
# - `populations`: module types and growth inputs. The model has 1 population.
# - `fleets`: per fleet, its selectivity type, data units, observed
#   compositions, length bins, age-to-length key or rebin weights, and ageing
#   error.
# - `likelihoods`: 1 entry per data set, in the order of the data components
#   of nll_components.
# A surplus production model stores the total catch in `populations` and has
# 1 likelihood per index (initialize_surplus_production_data()).

#' Read the data and module types the model needs
#'
#' @param parameters The parameter tibble.
#' @param data A FIMSFrame.
#' @return The model data list (the `model_data` element of initialize_fims()).
#' @noRd
initialize_model_data <- function(parameters, data) {
  model_type <- parameters_model_type(parameters)
  if (model_type == "SurplusProduction") {
    return(initialize_surplus_production_data(parameters, data))
  }
  if (model_type == "CatchAtLength") {
    return(initialize_catch_at_length_data(parameters, data))
  }
  if (model_type == "GMACS") {
    return(initialize_gmacs_data(parameters, data))
  }
  ##--continue if none of above
  fleet_names <- parameters |>
    dplyr::pull(.data[["fleet"]]) |>
    unique() |>
    stats::na.omit() |>
    as.character()
  growth_type <- module_type(parameters, "Growth")
  if (is.null(growth_modules[[growth_type]])) {
    cli::cli_abort(c(
      "x" = "There is no growth module {.val {growth_type}}.",
      "i" = "The growth modules are {.val {names(growth_modules)}}.",
      "i" = "Check the module types with {.code dplyr::distinct(parameters,
      module_name, module_type)}."
    ))
  }
  # When growth models length, fleets' age-to-length keys come from growth,
  # otherwise from the fixed key in the data.
  growth_models_length <- growth_modules[[growth_type]][["models_length"]]
  length_bins <- resolve_fleet_length_bins(
    get_data(data),
    allow_global_conversion_fallback = !growth_models_length
  )
  # Only fleets with length bins set the range of the default population
  # length grid.
  fleets_with_bins <- Filter(function(bins) length(bins) > 0, length_bins)
  fleet_edges <- Map(
    edges_from_lower_edges,
    fleets_with_bins,
    names(fleets_with_bins)
  )
  # length_bin rows with fleet = NA set the population length bins, in place
  # of the default grid. FIMSFrame() checked that they cover every fleet's
  # bins and that none is wider than a fleet bin it overlaps. With neither,
  # there are no population length bins (NULL), and growth gives the weight
  # at mean length.
  population_lengths <- population_length_bins(get_data(data))
  population_edges <- if (!growth_models_length) {
    NULL
  } else if (length(population_lengths) > 0) {
    length_bin_edges(population_lengths)
  } else {
    default_population_edges(fleet_edges)
  }
  if (!growth_models_length && length(population_lengths) > 0) {
    cli::cli_warn(c(
      "!" = "The population length bins ({.var length_bin} rows with
      {.code fleet = NA}) are not used because growth is {.val {growth_type}}.",
      "i" = "Population length bins need a growth module that gives length at
      age, such as {.code setup_default_Growth(module_type =
      \"VonBertalanffySchnute\")}."
    ))
  }
  recruitment_labels <- parameters |>
    dplyr::filter(.data[["module_name"]] == "Recruitment") |>
    dplyr::pull(.data[["label"]])

  populations <- list(
    population = list(
      module_types = list(
        maturity = module_type(parameters, "Maturity"),
        growth = growth_type,
        recruitment = module_type(parameters, "Recruitment"),
        recruitment_process = recruitment_process_type(recruitment_labels)
      ),
      growth_inputs = growth_modules[[growth_type]][["inputs"]](
        data,
        parameters,
        population_edges
      ),
      fleets = fleet_names
    )
  )
  fleets <- lapply(stats::setNames(fleet_names, fleet_names), function(fleet) {
    edges <- fleet_edges[[fleet]]
    initialize_fleet(
      data,
      parameters,
      fleet,
      length_bins[[fleet]],
      edges,
      rebin = if (growth_models_length && !is.null(edges)) {
        rebin_weights(population_edges, edges)
      }
    )
  })
  likelihoods <- do.call(
    c,
    lapply(fleet_names, function(fleet) {
      initialize_likelihoods(data, fleet, fleets[[fleet]])
    })
  )

  list(
    model_type = "CatchAtAge",
    n_years = get_n_years(data),
    start_year = get_start_year(data),
    ages = get_ages(data),
    n_ages = get_n_ages(data),
    populations = populations,
    fleets = fleets,
    likelihoods = likelihoods,
    # Report settings, which fit_fims() sets from its arguments.
    adreport = FALSE,
    report_age_to_length_conversion_derived_tensor = FALSE
  )
}

#' The module type of a module family (and fleet) in the parameter tibble
#'
#' @param parameters The parameter tibble.
#' @param module_name The module family, e.g., "Selectivity".
#' @param fleet The fleet, or NA for population modules.
#' @noRd
module_type <- function(parameters, module_name, fleet = NA) {
  rows <- dplyr::filter(
    parameters,
    .data[["module_name"]] == .env[["module_name"]]
  )
  if (!is.na(fleet)) {
    rows <- dplyr::filter(rows, .data[["fleet"]] %in% .env[["fleet"]])
  }
  unique(stats::na.omit(rows[["module_type"]]))
}

#' The recruitment process: log_devs or log_r
#'
#' When the tibble has both, the model uses log_devs and says so.
#'
#' @param recruitment_labels The labels of the Recruitment rows.
#' @noRd
recruitment_process_type <- function(recruitment_labels) {
  process <- intersect(names(recruitment_process_functions), recruitment_labels)
  if (all(c("log_devs", "log_r") %in% process)) {
    cli::cli_warn(c(
      "!" = "Both {.val log_devs} and {.val log_r} are in the Recruitment
      rows, but there can be only 1 recruitment process. The model uses
      {.val log_devs}.",
      "i" = "When fitting an AR1 to recruitment, use {.val log_r} for
      improved performance.",
      "i" = "Remove the unused rows. Find them with
      {.code dplyr::filter(parameters, label %in% c(\"log_devs\",
      \"log_r\"))}."
    ))
    process <- "log_devs"
  }
  process
}

# Surplus production ------------------------------------------------------------

#' The model type of a parameter tibble
#'
#' A tibble with Depletion rows, as from
#' `setup_default_parameters(model_type = "SurplusProduction")`, is a surplus
#' production model. A tibble with `LinearGammaIncrement` growth or initial
#' numbers at length (`log_init_nal_immature`, `log_init_nal_mature`) is a
#' catch-at-length model. Any other is a catch-at-age model.
#'
#' @param parameters The parameter tibble.
#' @return `"SurplusProduction"`, `"CatchAtLength"`, "CatchAtAge"`, or "GMACS",
#' the `model_type` of the model data.
#' @noRd
parameters_model_type <- function(parameters) {
  model_type <- attr(parameters, "model_type", exact = TRUE)
  if (!is.null(model_type)) {
    return(model_type)
  }
  #--otherwise
  if ("Depletion" %in% parameters[["module_name"]]) {
    "SurplusProduction"
  } else if (
    "LinearGammaIncrement" %in%
      parameters[["module_type"]] ||
      any(
        c("log_init_nal_immature", "log_init_nal_mature") %in%
          parameters[["label"]]
      )
  ) {
    "CatchAtLength"
  } else {
    "CatchAtAge"
  }
}

#' Read the data the surplus production model needs
#'
#' The model uses the total catch of all fleets in each year, without error,
#' and fits each index with a lognormal likelihood. Other data are not used.
#'
#' @inheritParams initialize_model_data
#' @return The model data list (the `model_data` element of initialize_fims()).
#' @noRd
initialize_surplus_production_data <- function(parameters, data) {
  fleet_names <- get_fleets(data)
  catch_rows <- dplyr::filter(get_data(data), .data[["type"]] == "catch")
  catch_units <- unique(catch_rows[["unit"]])
  if (length(catch_units) != 1) {
    cli::cli_abort(c(
      "x" = "The catch data are in {length(catch_units)} unit{?s}:
      {.val {catch_units}}.",
      "i" = "The surplus production model adds the catch of all fleets, in the
      units of biomass, so it needs catch data in 1 unit.",
      "i" = "Count the catch rows by fleet and unit with
      {.code dplyr::count(dplyr::filter(get_data(data), type == \"catch\"),
      fleet, unit)}."
    ))
  }
  # Missing catch is -999, so a year with a missing catch for any fleet is
  # found before the catch is added.
  missing_catch <- dplyr::filter(catch_rows, .data[["observed"]] == -999)
  if (nrow(missing_catch) > 0) {
    missing_labels <- paste(missing_catch[["fleet"]], missing_catch[["timing"]])
    cli::cli_abort(c(
      "x" = "The catch is missing for the following {.var fleet} and
      {.var timing} combinations: {.val {missing_labels}}.",
      "i" = "The surplus production model needs the catch of every fleet in
      every year. Use 0 for a year with no catch.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      type == \"catch\", observed == -999)}."
    ))
  }
  catch <- catch_rows |>
    dplyr::summarize(
      catch = sum(.data[["observed"]]),
      .by = dplyr::all_of("timing")
    ) |>
    dplyr::arrange(.data[["timing"]]) |>
    dplyr::pull(.data[["catch"]])

  index_fleets <- get_data(data) |>
    dplyr::filter(.data[["type"]] == "index") |>
    dplyr::pull(.data[["fleet"]]) |>
    unique()
  likelihoods <- do.call(
    c,
    lapply(index_fleets, function(fleet) {
      initialize_likelihoods(data, fleet, list(), data_types = "index")
    })
  )
  not_lognormal <- index_fleets[
    vapply(likelihoods, `[[`, character(1), "family") != "dlnorm" |
      vapply(likelihoods, `[[`, character(1), "link") != "log_index_expected"
  ]
  if (length(not_lognormal) > 0) {
    cli::cli_abort(c(
      "x" = "The index of {.val {not_lognormal}} is not lognormal on
      {.code log_index_expected}.",
      "i" = "In the surplus production model, q is the maximum likelihood
      estimate under a lognormal index, so each index needs
      {.code ~ dlnorm(meanlog = log_index_expected, sdlog = )}.",
      "i" = "Check the {.var uncertainty} column with
      {.code dplyr::distinct(dplyr::filter(get_data(data), type == \"index\"),
      fleet, uncertainty)}."
    ))
  }
  # A row the model does not read, such as a log_q or a misspelled
  # index_log_sd, would leave its value out of the fit without an error. Data
  # rows replace an index parameter by name (link_estimated_family_parameters()).
  index_parameter_names <- unlist(lapply(likelihoods, function(likelihood) {
    paste(
      "Data",
      likelihood[["fleet"]],
      paste(
        likelihood[["data_type"]],
        names(likelihood[["parameters"]]),
        sep = "_"
      ),
      sep = "."
    )
  }))
  unused_rows <- parameters |>
    dplyr::mutate(
      name = dplyr::if_else(
        is.na(.data[["fleet"]]),
        paste(.data[["module_name"]], .data[["label"]], sep = "."),
        paste(
          .data[["module_name"]],
          .data[["fleet"]],
          dplyr::coalesce(.data[["target_label"]], .data[["label"]]),
          sep = "."
        )
      )
    ) |>
    dplyr::filter(
      !.data[["module_name"]] %in% c("Depletion", "Data") |
        (.data[["module_name"]] == "Data" &
          !.data[["name"]] %in% index_parameter_names)
    )
  if (nrow(unused_rows) > 0) {
    cli::cli_abort(c(
      "x" = "The surplus production model does not use the parameter
      row{?s} {.val {unique(unused_rows[['name']])}}.",
      "i" = "It uses the {.val Depletion} rows and {.val Data} rows for the
      index parameters {.val {index_parameter_names}}.",
      "i" = "Check the rows with {.code dplyr::distinct(parameters,
      module_name, fleet, label)}."
    ))
  }
  unused_types <- setdiff(unique(get_data(data)[["type"]]), c("catch", "index"))
  if (length(unused_types) > 0) {
    cli::cli_inform(c(
      "i" = "The surplus production model does not use the
      {.val {unused_types}} data.",
      "i" = "It uses the catch, without error, and the indices."
    ))
  }

  list(
    model_type = "SurplusProduction",
    n_years = get_n_years(data),
    start_year = get_start_year(data),
    populations = list(
      population = list(
        module_types = list(depletion = module_type(parameters, "Depletion")),
        catch = catch,
        fleets = fleet_names
      )
    ),
    fleets = lapply(stats::setNames(fleet_names, fleet_names), function(fleet) {
      list()
    }),
    likelihoods = likelihoods,
    adreport = FALSE
  )
}

# Fleets ------------------------------------------------------------------------

#' 1 fleet's data and settings
#'
#' @param data A FIMSFrame.
#' @param parameters The parameter tibble.
#' @param fleet The fleet name.
#' @param length_bins The fleet's length bins (lower edges), or NULL.
#' @param edges The fleet's length bin edges from edges_from_lower_edges(), or
#'   NULL when it has no length bins.
#' @param rebin Rebin weights from the population length grid to the fleet's
#'   bins when its key comes from growth, otherwise NULL.
#' @return A list of the fleet's module types, units, observations and key.
#' @noRd
initialize_fleet <- function(
  data,
  parameters,
  fleet,
  length_bins,
  edges,
  rebin
) {
  n_years <- get_n_years(data)
  n_ages <- get_n_ages(data)
  fleet_rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] %in% .env[["fleet"]]
  )
  data_types <- unique(fleet_rows[["type"]])
  check_composition_sizes(fleet_rows, fleet)
  fleet_data <- list(
    module_types = list(
      selectivity = module_type(parameters, "Selectivity", fleet)
    ),
    has_catch = "catch" %in% data_types,
    observed_catch_units = fleet_units(fleet_rows, "catch"),
    observed_index_units = fleet_units(fleet_rows, "index"),
    length_bins = length_bins
  )
  if (!is.null(edges)) {
    fleet_data[["length_bin_midpoints"]] <- (edges[-1] +
      edges[-length(edges)]) /
      2
  }
  if ("weight_at_age" %in% data_types) {
    weight_at_age <- model_weight_at_age(data, fleet = fleet)
    check_weight_at_age_dimensions(
      weight_at_age,
      c(n_years, n_years + 1),
      n_ages,
      fleet
    )
    # Fleet predictions are for the model years only, so a row for the year
    # after the last model year is not used.
    fleet_data[["weight_at_age"]] <- matrix(
      weight_at_age,
      ncol = n_ages,
      byrow = TRUE
    )[seq_len(n_years), ]
  }
  if ("age_comp" %in% data_types) {
    age_comp <- model_age_comp(data, fleet)
    check_comp_dimensions(
      age_comp,
      n_years,
      n_ages,
      "age_comp",
      fleet,
      dplyr::filter(fleet_rows, .data[["type"]] == "age_comp")
    )
    fleet_data[["age_comp"]] <- matrix(
      missing_to_na(age_comp),
      n_years,
      n_ages,
      byrow = TRUE
    )
  }
  # Age compositions and conditional age-at-length give read ages, so these
  # fleets use ageing error.
  if (any(c("age_comp", "conditional_age_at_length") %in% data_types)) {
    fleet_data[["ageing_error"]] <- ageing_error_matrices(data, fleet)
  }
  if ("length_comp" %in% data_types) {
    fleet_data[["length_comp"]] <- matrix(
      missing_to_na(read_length_comp(data, fleet, length_bins)),
      n_years,
      length(length_bins),
      byrow = TRUE
    )
  }
  if ("conditional_age_at_length" %in% data_types) {
    if (length(length_bins) == 0) {
      cli::cli_abort(c(
        "x" = "Fleet {.val {fleet}} has conditional age-at-length data but no
        length bins.",
        "i" = "Conditional age-at-length needs length bins, from an
        age-to-length conversion or a growth module that models length.",
        "i" = "Check the data types of each fleet with
        {.code dplyr::count(get_data(data), fleet, type)}."
      ))
    }
    fleet_data[["conditional_age_at_length"]] <- read_conditional_age_at_length(
      fleet_rows,
      get_ages(data),
      length_bins,
      get_start_year(data)
    )
  }
  # A fleet with length compositions or length_bin rows needs an
  # age-to-length key, and so does conditional age-at-length. The key comes
  # from growth when growth models length, otherwise from the fixed key in
  # the data.
  has_length_bins <- any(c("length_comp", "length_bin") %in% data_types)
  has_fixed_key <- any(get_data(data)[["type"]] == "age_to_length_conversion")
  needs_key <- has_length_bins || "conditional_age_at_length" %in% data_types
  if (needs_key && !is.null(rebin)) {
    fleet_data[["rebin_weights"]] <- rebin
  } else if (needs_key && has_fixed_key) {
    fleet_data[["age_to_length_conversion"]] <- age_to_length_conversion_fixed(
      data,
      fleet,
      length_bins
    )
  } else if (needs_key) {
    cli::cli_abort(c(
      "x" = "Fleet {.val {fleet}} has length data but no age-to-length
      conversion.",
      "i" = "Length data need an age-to-length key. It comes from
      {.val age_to_length_conversion} rows in the data, or from a growth
      module that models length, such as {.val VonBertalanffySchnute}.",
      "i" = "Check the data types of each fleet with
      {.code dplyr::count(get_data(data), fleet, type)}."
    ))
  }
  fleet_data
}

#' 1 likelihood entry per data set of a fleet
#'
#' Data sets are in the order index, catch, age composition, length
#' composition, then conditional age-at-length. The data components of
#' nll_components follow this order. Each entry has the observations, the
#' likelihood family
#' and its parameters from the data's uncertainty column, and the name of the
#' predicted quantity it is compared with (`link`).
#'
#' @param data A FIMSFrame.
#' @param fleet The fleet name.
#' @param fleet_data The fleet's entry from initialize_fleet().
#' @param data_types The data types the model fits, in order.
#' @noRd
initialize_likelihoods <- function(
  data,
  fleet,
  fleet_data,
  data_types = c(
    "index",
    "catch",
    "age_comp",
    "length_comp",
    "size_comp",
    "conditional_age_at_length"
  )
) {
  fleet_rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] %in% .env[["fleet"]]
  )
  data_types <- intersect(data_types, unique(fleet_rows[["type"]]))
  lapply(data_types, function(data_type) {
    observed <- switch(
      data_type,
      index = missing_to_na(model_index(data, fleet)),
      catch = initialize_catch(data, fleet),
      age_comp = fleet_data[["age_comp"]],
      length_comp = fleet_data[["length_comp"]],
      size_comp = fleet_data[["size_comp"]],
      conditional_age_at_length = fleet_data[["conditional_age_at_length"]][[
        "observed"
      ]]
    )
    data_type_rows <- dplyr::filter(fleet_rows, .data[["type"]] == data_type)
    if (data_type == "length_comp") {
      # The same rows, in the same order, as the length compositions.
      data_type_rows <- data_type_rows |>
        dplyr::filter(.data[["length"]] %in% fleet_data[["length_bins"]]) |>
        dplyr::arrange(
          .data[["timing"]],
          match(.data[["length"]], fleet_data[["length_bins"]])
        )
    }
    if (data_type == "size_comp") {
      # The same rows, in the same order, as the size compositions.
      data_type_rows <- data_type_rows |>
        dplyr::filter(.data[["size"]] %in% fleet_data[["size_bins"]]) |>
        dplyr::arrange(
          .data[["timing"]],
          match(.data[["size"]], fleet_data[["size_bins"]])
        )
    }
    if (data_type == "conditional_age_at_length") {
      # The same order as the observed matrix: by year and length bin, then
      # by age.
      data_type_rows <- dplyr::arrange(
        data_type_rows,
        .data[["timing"]],
        .data[["length"]],
        .data[["age"]]
      )
    }
    uncertainty <- parse_data_distribution(data_type_rows[["uncertainty"]])
    likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
    if (is.null(likelihood_families[[likelihood_family]])) {
      cli::cli_abort(c(
        "x" = "There is no likelihood for family {.val {likelihood_family}}
        ({.val {fleet}} {data_type}).",
        "i" = "The families are {.val {names(likelihood_families)}}.",
        "i" = "Check the {.var uncertainty} column with
        {.code dplyr::distinct(get_data(data), fleet, type, uncertainty)}."
      ))
    }
    list(
      # The data set's name, used to match simulated values to their rows.
      name = make.names(paste(fleet, data_type, sep = "_")),
      fleet = fleet,
      data_type = data_type,
      family = likelihood_family,
      link = unique(stats::na.omit(uncertainty[["link"]])),
      observed = observed,
      # The family's own parameters, by the names its log density uses.
      parameters = shape_like_observed(
        likelihood_families[[likelihood_family]][["parameters"]](uncertainty),
        observed
      ),
      # The flat names of the parameters that replace these family
      # parameters, filled by link_estimated_family_parameters().
      estimated_parameters = list()
    )
  })
}

#' Shape a likelihood's parameters like its observations
#'
#' Compositions are a years-by-ages (or bins) matrix, while a parameter with
#' 1 value per data row, such as a normal sd for each cell, comes in data row
#' order: by year, then age or bin. Each such parameter is made a matrix
#' filled by row, so its values pair with their own cells.
#'
#' @param parameters A named list of the family's parameters.
#' @param observed The observations, a vector or a matrix.
#' @return The parameters, with each 1-per-observation parameter shaped like
#'   `observed`.
#' @noRd
shape_like_observed <- function(parameters, observed) {
  if (!is.matrix(observed)) {
    return(parameters)
  }
  lapply(parameters, function(parameter) {
    if (length(parameter) == length(observed)) {
      matrix(parameter, nrow(observed), ncol(observed), byrow = TRUE)
    } else {
      parameter
    }
  })
}

# Readers -----------------------------------------------------------------------

#' Observed catch for a fleet, NA where missing
#'
#' A catch of 0 is left out of the likelihood, because the lognormal is not
#' defined at 0. setup_default_parameters() fixes F near 0 in that year.
#' @noRd
initialize_catch <- function(data, fleet) {
  catch <- missing_to_na(model_catch(data, fleet))
  catch[catch %in% 0] <- NA
  catch
}

#' Read 1 fleet's length compositions in its length bins
#'
#' Rows outside the fleet's bins are dropped with a warning, and the rest are
#' ordered by year and bin. Proportions are turned into counts with the
#' multinomial `size` in the uncertainty column.
#'
#' @param data A FIMSFrame.
#' @param fleet The fleet name.
#' @param length_bins The fleet's length bins (lower edges).
#' @return The counts by year, then length bin, with -999 where missing.
#' @noRd
read_length_comp <- function(data, fleet, length_bins) {
  rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] == .env[["fleet"]],
    .data[["type"]] == "length_comp"
  )
  out_of_bin <- dplyr::filter(
    rows,
    !is.na(.data[["length"]]),
    !(.data[["length"]] %in% length_bins),
    !is.na(.data[["observed"]]),
    .data[["observed"]] != -999
  )
  if (nrow(out_of_bin) > 0) {
    out_of_bin_lengths <- sort(unique(out_of_bin[["length"]]))
    out_of_bin_timings <- sort(unique(out_of_bin[["timing"]]))
    cli::cli_warn(c(
      "!" = "Fleet {.val {fleet}} has {.val {nrow(out_of_bin)}}
      {.val length_comp} row{?s} outside its resolved length bins, at lengths
      {.val {out_of_bin_lengths}} in years {.val {out_of_bin_timings}}.",
      "i" = "Only rows in the fleet's length bins are used.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      type == \"length_comp\", fleet == \"{fleet}\")}."
    ))
  }
  rows <- rows |>
    dplyr::filter(.data[["length"]] %in% length_bins) |>
    dplyr::arrange(.data[["timing"]], match(.data[["length"]], length_bins))
  counts <- rows |>
    dplyr::mutate(
      sample_size = ifelse(
        .data[["observed"]] == -999,
        1,
        unlist(parse_data_distribution(.data[["uncertainty"]])[["size"]])
      ),
      count = ifelse(
        .data[["unit"]] == "number",
        .data[["observed"]],
        .data[["observed"]] * .data[["sample_size"]]
      )
    ) |>
    dplyr::pull(.data[["count"]])
  check_comp_dimensions(
    counts,
    get_n_years(data),
    length(length_bins),
    "length_comp",
    fleet,
    rows
  )
  counts
}

#' Read 1 fleet's size compositions in its size bins
#'
#' Rows outside the fleet's bins are dropped with a warning, and the rest are
#' ordered by year and bin. Proportions are turned into counts with the
#' multinomial `size` in the uncertainty column.
#'
#' @param data A FIMSFrame.
#' @param fleet The fleet name.
#' @param size_bins The fleet's size bins (lower edges).
#' @return The counts by year, then size bin, with -999 where missing.
#' @noRd
read_size_comp <- function(data, fleet, size_bins) {
  rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] == .env[["fleet"]],
    .data[["type"]] == "size_comp"
  )
  out_of_bin <- dplyr::filter(
    rows,
    !is.na(.data[["size"]]),
    !(.data[["size"]] %in% size_bins),
    !is.na(.data[["observed"]]),
    .data[["observed"]] != -999
  )
  if (nrow(out_of_bin) > 0) {
    out_of_bin_sizes <- sort(unique(out_of_bin[["size"]]))
    out_of_bin_timings <- sort(unique(out_of_bin[["timing"]]))
    cli::cli_warn(c(
      "!" = "Fleet {.val {fleet}} has {.val {nrow(out_of_bin)}}
      {.val size_comp} row{?s} outside its resolved size bins, at sizes
      {.val {out_of_bin_sizes}} in years {.val {out_of_bin_timings}}.",
      "i" = "Only rows in the fleet's size bins are used.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      type == \"size_comp\", fleet == \"{fleet}\")}."
    ))
  }
  rows <- rows |>
    dplyr::filter(.data[["size"]] %in% size_bins) |>
    dplyr::arrange(.data[["timing"]], match(.data[["size"]], size_bins))
  counts <- rows |>
    dplyr::mutate(
      sample_size = ifelse(
        .data[["observed"]] == -999,
        1,
        unlist(parse_data_distribution(.data[["uncertainty"]])[["size"]])
      ),
      count = ifelse(
        .data[["unit"]] == "number",
        .data[["observed"]],
        .data[["observed"]] * .data[["sample_size"]]
      )
    ) |>
    dplyr::pull(.data[["count"]])
  check_comp_dimensions(
    counts,
    get_n_years(data),
    length(size_bins),
    "size_comp",
    fleet,
    rows
  )
  counts
}

#' Stop when compositions given as proportions have no sample size
#'
#' Proportions are turned into counts with the `size` in the uncertainty
#' column. Without it the counts would be NA, and the rows would add nothing
#' to the likelihood.
#'
#' @param fleet_rows The fleet's data rows.
#' @param fleet The fleet name.
#' @noRd
check_composition_sizes <- function(fleet_rows, fleet) {
  proportions <- dplyr::filter(
    fleet_rows,
    .data[["type"]] %in%
      c("age_comp", "length_comp", "size_comp", "conditional_age_at_length"),
    .data[["unit"]] != "number",
    .data[["observed"]] != -999
  )
  if (nrow(proportions) == 0) {
    return(invisible(TRUE))
  }
  size <- unlist(
    parse_data_distribution(proportions[["uncertainty"]])[["size"]],
    use.names = FALSE
  )
  if (length(size) != nrow(proportions) || anyNA(size)) {
    no_size <- if (length(size) == nrow(proportions)) {
      proportions[is.na(size), ]
    } else {
      proportions
    }
    cli::cli_abort(c(
      "x" = "Fleet {.val {fleet}} has {.val {unique(no_size[['type']])}}
      rows given as proportions with no {.var size} in the uncertainty
      column.",
      "i" = "Proportions become counts with the multinomial sample size, as
      in {.code ~ dmultinom(prob = agecomp_proportion, size = 200)}. For
      another likelihood, give the compositions as counts, with
      {.var unit} {.val number}.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      fleet == \"{fleet}\", unit != \"number\")}."
    ))
  }
  invisible(TRUE)
}

#' Stop when compositions do not have 1 value per year and age or bin
#'
#' Without this check, R would recycle the values to fill the years-by-ages
#' matrix, moving them to the wrong years and ages.
#'
#' @param values The composition values, by year then age or bin.
#' @param n_years,n_columns The number of model years, and of ages or bins.
#' @param data_type "age_comp" or "length_comp".
#' @param fleet The fleet name.
#' @param rows The data rows the values came from, to name the years with
#'   too few or too many.
#' @noRd
check_comp_dimensions <- function(
  values,
  n_years,
  n_columns,
  data_type,
  fleet,
  rows
) {
  expected_length <- n_years * n_columns
  if (length(values) == expected_length) {
    return(invisible(values))
  }
  bad_data_years <- rows |>
    dplyr::count(.data[["timing"]]) |>
    dplyr::filter(.data[["n"]] != n_columns) |>
    dplyr::pull(.data[["timing"]])
  cli::cli_abort(c(
    "x" = "The length of the {.val {data_type}} data for fleet
    {.val {fleet}} does not match the expected dimensions:
    {.val {length(values)}} values, {.val {sum(values == -999)}} of them
    -999, in years {.val {bad_data_years}}.",
    "i" = "The data need 1 value per year and age or length bin
    ({.val {expected_length}}). Use -999 for a missing value.",
    "i" = "Count the rows in each year with
    {.code dplyr::count(get_data(data), fleet, type, timing)}."
  ))
}

#' Stop when weight at age does not have 1 value per year and age
#'
#' Without this check, R would recycle the values to fill the years-by-ages
#' matrix.
#'
#' @param values Weight at age, by year then age.
#' @param n_years The numbers of years allowed: the model years, with or
#'   without 1 more, for a fleet, and the model years and 1 more for the
#'   population.
#' @param n_ages The number of ages.
#' @param fleet The fleet name, or NA for the population.
#' @noRd
check_weight_at_age_dimensions <- function(
  values,
  n_years,
  n_ages,
  fleet = NA
) {
  if (length(values) %in% (n_years * n_ages)) {
    return(invisible(values))
  }
  owner <- if (is.na(fleet)) {
    "the population"
  } else {
    cli::format_inline("fleet {.val {fleet}}")
  }
  cli::cli_abort(c(
    "x" = "Weight at age for {owner} has {.val {length(values)}} values,
    which is not 1 per year and age.",
    "i" = "Give 1 weight for each of the {.val {n_ages}} ages in each year.",
    "i" = "Count the weight-at-age rows in each year with
    {.code dplyr::count(get_data(data), type, fleet, timing)}."
  ))
}

#' Read 1 fleet's conditional age-at-length rows
#'
#' Each (year, length bin) with data becomes 1 row of an observed matrix
#' with 1 column per age. Values given as proportions are turned into counts
#' with the multinomial `size` in the uncertainty column, as for age and
#' length compositions. Missing values (-999) become NA.
#'
#' @return A list with `observed` (rows by ages) and the `year` and
#'   `length_bin` index of each row.
#' @noRd
read_conditional_age_at_length <- function(
  fleet_rows,
  ages,
  length_bins,
  start_year
) {
  rows <- dplyr::filter(
    fleet_rows,
    .data[["type"]] == "conditional_age_at_length"
  )
  if (!all(rows[["length"]] %in% length_bins)) {
    cli::cli_abort(c(
      "x" = "Conditional age-at-length lengths
      {.val {setdiff(rows[['length']], length_bins)}} are not the fleet's
      length bins.",
      "i" = "Use the fleet's length bins: {.val {length_bins}}.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      type == \"conditional_age_at_length\")}."
    ))
  }
  repeated <- dplyr::filter(
    dplyr::count(rows, .data[["timing"]], .data[["length"]], .data[["age"]]),
    .data[["n"]] > 1
  )
  if (nrow(repeated) > 0) {
    cli::cli_abort(c(
      "x" = "Fleet {.val {unique(rows[['fleet']])}} has more than 1
      conditional age-at-length row for the same year, length and age, in
      the year{?s} {.val {unique(repeated[['timing']])}}.",
      "i" = "Each year, length bin and age needs 1 row. A repeated row would
      replace the other, and its sd would be paired with another cell.",
      "i" = "Find the rows with {.code dplyr::count(get_data(data), fleet,
      type, timing, length, age) |> dplyr::filter(n > 1)}."
    ))
  }
  size <- unlist(parse_data_distribution(rows[["uncertainty"]])[["size"]])
  rows[["count"]] <- dplyr::case_when(
    rows[["observed"]] == -999 ~ NA_real_,
    rows[["unit"]] == "proportion" ~ rows[["observed"]] * size,
    .default = rows[["observed"]]
  )
  groups <- dplyr::distinct(rows, .data[["timing"]], .data[["length"]]) |>
    dplyr::arrange(.data[["timing"]], .data[["length"]])
  observed <- matrix(0, nrow(groups), length(ages))
  row_index <- match(
    paste(rows[["timing"]], rows[["length"]]),
    paste(groups[["timing"]], groups[["length"]])
  )
  observed[cbind(row_index, match(rows[["age"]], ages))] <- rows[["count"]]
  list(
    observed = observed,
    year = groups[["timing"]] - start_year + 1,
    length_bin = match(groups[["length"]], length_bins)
  )
}

#' FIMSFrame units "mt" and "number" become the model's "weight" and "number"
#' @noRd
fleet_units <- function(fleet_rows, data_type) {
  unit <- unique(fleet_rows[["unit"]][fleet_rows[["type"]] == data_type])
  if (length(unit) == 0) {
    return("weight")
  }
  model_unit <- c(mt = "weight", number = "number")[unit]
  # A unit with no rule here would otherwise be fit as the wrong quantity.
  if (anyNA(model_unit)) {
    cli::cli_abort(c(
      "x" = "Fleet {.val {unique(fleet_rows[['fleet']])}} has the catch or
      index unit {.val {unit[is.na(model_unit)]}}, which the model cannot
      use.",
      "i" = "Catch and index units must be {.val mt} (weight) or
      {.val number}.",
      "i" = "Check the units with
      {.code dplyr::count(get_data(data), fleet, type, unit)}."
    ))
  }
  unname(model_unit)
}

#' Missing data are marked with -999
#' @noRd
missing_to_na <- function(x) {
  x[x == -999] <- NA
  x
}

#' Fixed age-to-length key for 1 fleet, ages by length bins
#'
#' Read with resolve_age_to_length_conversion(): 1 matrix if the key has no
#' timing, otherwise 1 per model year.
#' @noRd
age_to_length_conversion_fixed <- function(data, fleet, length_bins) {
  ages <- get_ages(data)
  years <- get_start_year(data):get_end_year(data)
  key <- get_data(data) |>
    resolve_age_to_length_conversion(
      years = years,
      fleet = fleet,
      lengths = length_bins
    ) |>
    dplyr::mutate(
      age_order = match(.data[["age"]], ages),
      length_order = match(.data[["length"]], length_bins)
    ) |>
    dplyr::arrange(
      .data[["timing"]],
      .data[["age_order"]],
      .data[["length_order"]]
    )
  one_matrix <- function(values) {
    matrix(values, length(ages), length(length_bins), byrow = TRUE)
  }
  if (all(is.na(key[["timing"]]))) {
    return(one_matrix(key[["value"]]))
  }
  lapply(years, function(year) {
    one_matrix(key[["value"]][key[["timing"]] == year])
  })
}

#' A fleet's ageing-error matrices, true age (rows) by read age (columns)
#'
#' Read with resolve_ageing_error(): 1 matrix if the same in every year,
#' otherwise 1 per model year. NULL if the fleet has no ageing error.
#' @noRd
ageing_error_matrices <- function(data, fleet) {
  ages <- get_ages(data)
  years <- get_start_year(data):get_end_year(data)
  rows <- resolve_ageing_error(
    get_data(data),
    fleets = fleet,
    ages = ages,
    years = years
  )
  if (NROW(rows) == 0) {
    return(NULL)
  }
  # Rows are sorted by timing, true age, then read age.
  one_matrix <- function(values) {
    matrix(values, length(ages), length(ages), byrow = TRUE)
  }
  if (all(is.na(rows[["timing"]]))) {
    return(one_matrix(rows[["observed"]]))
  }
  lapply(years, function(year) {
    one_matrix(rows[["observed"]][rows[["timing"]] == year])
  })
}

# Catch at length or size models -----------------------------------------------
#' A FIMSFrame with only the rows of 1 sex
#'
#' Rows with `sex` NA are of both sexes together. For a sex, rows of
#' `shared_types` with `sex` NA are kept when that sex has no rows of that
#' type, so a life-history input given once applies to both sexes. The rows
#' are filtered in the `data` slot, so the FIMSFrame is not checked again.
#'
#' @param data A FIMSFrame.
#' @param sex A sex, or NA for the rows of both sexes together.
#' @param shared_types Data types whose rows with `sex` NA apply to each sex.
#' @noRd
rows_of_sex <- function(data, sex, shared_types = character(0)) {
  rows <- get_data(data)
  if (!"sex" %in% colnames(rows)) {
    return(data)
  }
  keep <- rows[["sex"]] %in% sex
  if (!is.na(sex)) {
    own_types <- unique(rows[["type"]][keep])
    keep <- keep |
      (is.na(rows[["sex"]]) &
        rows[["type"]] %in% setdiff(shared_types, own_types))
  }
  data@data <- rows[keep, ]
  data
}

#' A module's type for 1 sex
#'
#' A sex's own rows give its type. Otherwise the rows shared by both sexes
#' (`sex` NA) do. A sex's module uses its own rows and the shared rows
#' (parameters_for_sex()), so it stops when the 2 are of different types. It
#' also stops when the module has rows of the other sex only, so a sex is
#' never given a module by default.
#' @noRd
module_type_for_sex <- function(parameters, module_name, fleet, sex) {
  parameters <- add_process_columns(parameters)
  rows <- dplyr::filter(
    parameters,
    .data[["module_name"]] == .env[["module_name"]],
    .data[["fleet"]] %in% .env[["fleet"]]
  )
  module_types <- function(type_rows) {
    unique(stats::na.omit(type_rows[["module_type"]]))
  }
  shared_types <- module_types(dplyr::filter(rows, is.na(.data[["sex"]])))
  own_types <- module_types(
    dplyr::filter(rows, .data[["sex"]] %in% .env[["sex"]])
  )
  if (length(own_types) == 0 && length(shared_types) == 0 && nrow(rows) > 0) {
    other_sexes <- unique(rows[["sex"]])
    cli::cli_abort(c(
      "x" = "{.val {module_name}} of {.val {fleet}} has rows of {.var sex}
      {.val {other_sexes}} but none for {.val {sex}}.",
      "i" = "Give {.val {sex}} its own rows, or give rows for both sexes
      with {.var sex} NA.",
      "i" = "Count the rows with {.code dplyr::filter(parameters,
      module_name == \"{module_name}\", fleet == \"{fleet}\") |>
      dplyr::count(sex, module_type)}."
    ))
  }
  if (length(own_types) == 0) {
    return(shared_types)
  }
  if (length(shared_types) > 0 && !identical(own_types, shared_types)) {
    cli::cli_abort(c(
      "x" = "{.val {module_name}} of {.val {fleet}} has {.val {sex}} rows of
      type {.val {own_types}} and rows for both sexes of type
      {.val {shared_types}}.",
      "i" = "A sex uses its own rows and the rows both sexes share, so they
      must be of 1 type. To give 1 sex its own type, give each sex its own
      rows, with no rows of {.var sex} NA.",
      "i" = "Count the rows with {.code dplyr::filter(parameters,
      module_name == \"{module_name}\", fleet == \"{fleet}\") |>
      dplyr::count(sex, module_type)}."
    ))
  }
  own_types
}

#' Refuse catch composition observations in years where a fishing fleet has 0
#' catch
#' @noRd
check_zero_catch_compositions <- function(fleet_rows, fleet) {
  zero_catch_years <- fleet_rows |>
    dplyr::filter(
      .data[["type"]] %in% c("catch", "catch_retained", "catch_discarded")
    ) |>
    dplyr::group_by(.data[["timing"]]) |>
    dplyr::summarize(
      all_zero = all(.data[["observed"]] == 0),
      .groups = "drop"
    ) |>
    dplyr::filter(.data[["all_zero"]]) |>
    dplyr::pull(.data[["timing"]])
  if (length(zero_catch_years) == 0) {
    return(invisible(TRUE))
  }
  zero_catch_composition_years <- fleet_rows |>
    dplyr::filter(
      .data[["type"]] == "length_comp",
      .data[["timing"]] %in% zero_catch_years,
      !is.na(.data[["observed"]]),
      .data[["observed"]] != -999
    ) |>
    dplyr::pull(.data[["timing"]]) |>
    unique()
  if (length(zero_catch_composition_years) > 0) {
    cli::cli_abort(c(
      "x" = "Fleet {.val {fleet}} has observed {.val length_comp} data in
      year{?s} {.val {zero_catch_composition_years}}, when catch is 0.",
      "i" = "Catch compositions come from Baranov catch numbers at length, so
      a year with 0 catch has 0 expected catch at every length. Set
      {.var observed} to {.val -999} or remove the composition rows in years
      with 0 catch.",
      "i" = "Find the rows with {.code dplyr::filter(get_data(data),
      fleet == \"{fleet}\", type == \"length_comp\", timing %in%
      c({paste(zero_catch_composition_years, collapse = ', ')}))}."
    ))
  }
  invisible(TRUE)
}

#' Population-level likelihood entries (fleet = NA, such as growth_increment)
#'
#' @param data A FIMSFrame, with only the rows of 1 sex in a model with 2
#'   sexes (rows_of_sex()).
#' @param sex The sex, or NA for a model with 1 sex.
#' @noRd
initialize_population_likelihoods <- function(data, sex = NA_character_) {
  population_rows <- dplyr::filter(
    get_data(data),
    is.na(.data[["fleet"]]),
    .data[["type"]] == "growth_increment"
  )
  if (nrow(population_rows) == 0) {
    return(list())
  }
  observed <- missing_to_na(population_rows[["observed"]])
  uncertainty <- parse_data_distribution(population_rows[["uncertainty"]])
  likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
  list(list(
    name = make.names(paste(
      c("population", stats::na.omit(sex), "growth_increment"),
      collapse = "_"
    )),
    fleet = NA_character_,
    sex = sex,
    data_type = "growth_increment",
    family = likelihood_family,
    link = unique(stats::na.omit(uncertainty[["link"]])),
    observed = observed,
    parameters = shape_like_observed(
      likelihood_families[[likelihood_family]][["parameters"]](uncertainty),
      observed
    ),
    # Filled by link_estimated_family_parameters().
    estimated_parameters = list()
  ))
}

##--Catch at length----

#' Read the data and module types the catch-at-length model needs
#'
#' With a `sex` column, the model has 2 sexes ("female" and "male") and
#' reads each sex's life-history rows and data series. Weight at length and
#' terminal molt rows with `sex` NA apply to a sex with none of its own
#' (rows_of_sex()). Fleet rows with `sex` NA are a data series of both sexes
#' together.
#'
#' @inheritParams initialize_model_data
#' @return The model data list (the `model_data` element of initialize_fims()).
#' @noRd
initialize_catch_at_length_data <- function(parameters, data) {
  fleet_names <- parameters |>
    dplyr::pull(.data[["fleet"]]) |>
    unique() |>
    stats::na.omit() |>
    as.character()
  n_years <- get_n_years(data)
  lengths <- get_lengths(data)
  n_lengths <- get_n_lengths(data)
  growth_type <- module_type(parameters, "Growth")
  if (is.null(growth_modules[[growth_type]])) {
    cli::cli_abort(c(
      "x" = "There is no growth module {.val {growth_type}}.",
      "i" = "The growth modules are {.val {names(growth_modules)}}.",
      "i" = "Check the module types with {.code dplyr::distinct(parameters,
      module_name, module_type)}."
    ))
  }
  length_edges <- edges_from_lower_edges(lengths)
  length_midpoints <- (length_edges[-1] + length_edges[-length(length_edges)]) /
    2

  sexes <- catch_at_length_sexes(data)
  check_catch_at_length_sexes(parameters, data, sexes)
  # Each sex's population rows (rows_of_sex()).
  sex_data <- lapply(sexes, function(sex) {
    rows_of_sex(
      data,
      sex,
      shared_types = c(
        "weight_at_length",
        "terminal_molt_probability_at_length"
      )
    )
  })

  recruitment_rows <- dplyr::filter(
    parameters,
    .data[["module_name"]] == "Recruitment"
  )
  max_recruit_length_bin <- min(3L, n_lengths)

  populations <- list(
    population = list(
      module_types = list(
        growth = growth_type,
        recruitment = module_type(parameters, "Recruitment"),
        recruitment_process = recruitment_process_type(
          recruitment_rows[["label"]]
        )
      ),
      sexes = sexes,
      # 1 element per sex.
      growth_inputs = lapply(sex_data, function(sex_frame) {
        growth_modules[[growth_type]][["inputs"]](
          sex_frame,
          parameters,
          length_edges
        )
      }),
      length_edges = length_edges,
      length_midpoints = length_midpoints,
      weight_at_length = lapply(
        sex_data,
        catch_at_length_weight_at_length,
        n_years,
        n_lengths
      ),
      terminal_molt_probability = lapply(
        sex_data,
        catch_at_length_terminal_molt_probability,
        n_years,
        n_lengths
      ),
      m_fractions = c(0.62, 0.01, 0.37),
      max_recruit_length_bin = max_recruit_length_bin,
      fleets = fleet_names
    )
  )

  fleets <- lapply(stats::setNames(fleet_names, fleet_names), function(fleet) {
    initialize_catch_at_length_fleet(
      data,
      parameters,
      fleet,
      lengths,
      length_midpoints,
      sexes
    )
  })
  fleet_likelihoods <- do.call(
    c,
    lapply(fleet_names, function(fleet) {
      initialize_catch_at_length_likelihoods(data, fleet, fleets[[fleet]])
    })
  )
  population_likelihoods <- do.call(
    c,
    lapply(seq_along(sexes), function(i) {
      initialize_population_likelihoods(sex_data[[i]], sexes[i])
    })
  )

  list(
    model_type = "CatchAtLength",
    n_years = n_years,
    start_year = get_start_year(data),
    ages = numeric(0),
    n_ages = 0L,
    lengths = lengths,
    n_lengths = n_lengths,
    populations = populations,
    fleets = fleets,
    likelihoods = c(fleet_likelihoods, population_likelihoods),
    adreport = FALSE
  )
}

#' The sexes of a catch-at-length model
#'
#' The sexes in the data's `sex` column, such as "female" and "male". NA when
#' there is no such column or every value is NA: a model with 1 sex, or with
#' the sexes together.
#' @noRd
catch_at_length_sexes <- function(data) {
  rows <- get_data(data)
  if (!"sex" %in% colnames(rows) || all(is.na(rows[["sex"]]))) {
    return(NA_character_)
  }
  sort(unique(stats::na.omit(rows[["sex"]])))
}

#' Stop when the inputs of a model with 2 sexes are not given by sex
#'
#' Every parameter row of 1 sex must be read by the model. With 2 sexes,
#' growth increments must say whose growth they measure, the recruits must
#' be split by sex, and spawning biomass needs each sex's weight. FIMS
#' assumes none of these.
#' @noRd
check_catch_at_length_sexes <- function(parameters, data, sexes) {
  rows <- get_data(data)
  if (length(sexes) == 1 && !is.na(sexes)) {
    cli::cli_abort(c(
      "x" = "{.arg data} has rows of {.var sex} {.val {sexes}} only.",
      "i" = "A model with 2 sexes needs data of both {.val female} and
      {.val male}. For a model with 1 sex, give {.var sex} NA.",
      "i" = "Count the rows with {.code dplyr::count(data, sex)}."
    ))
  }
  parameters <- add_process_columns(parameters)
  # A parameter row of a sex the model does not have is not read
  # (parameters_for_sex()).
  unknown_sexes <- setdiff(
    stats::na.omit(parameters[["sex"]]),
    stats::na.omit(sexes)
  )
  if (length(unknown_sexes) > 0) {
    cli::cli_abort(c(
      "x" = "{.arg parameters} has rows of {.var sex}
      {.val {unknown_sexes}}, but the data have no rows of
      {?that sex/those sexes}.",
      "i" = "The data's {.var sex} column gives the model its sexes. A model
      with 1 sex needs {.var sex} NA on every parameter row.",
      "i" = "Count the rows with {.code dplyr::count(parameters, module_name,
      label, sex)}."
    ))
  }
  if (length(sexes) == 1) {
    return(invisible(TRUE))
  }
  if (any(rows[["type"]] == "growth_increment" & is.na(rows[["sex"]]))) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val growth_increment} rows with {.var sex}
      NA, in a model with 2 sexes.",
      "i" = "Each sex has its own growth, so give each growth increment the
      sex it was measured on.",
      "i" = "Find the rows with {.code dplyr::filter(data,
      type == \"growth_increment\", is.na(sex))}."
    ))
  }
  values <- dplyr::filter(parameters, is.na(.data[["target_label"]]))
  # The model reads F and discard mortality of the fleet, and the recruits
  # and their split by sex, for both sexes together.
  shared_labels <- c(
    "log_Fmort",
    "discard_mortality",
    "log_r",
    "proportion_female",
    "logit_proportion_female"
  )
  shared_by_sex <- dplyr::filter(
    values,
    .data[["label"]] %in% shared_labels,
    !is.na(.data[["sex"]])
  )
  if (nrow(shared_by_sex) > 0) {
    labels <- unique(shared_by_sex[["label"]])
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows of 1 sex.",
      "i" = "The model reads {.val {shared_labels}} for both sexes together,
      so their rows need {.var sex} NA.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      label == \"{labels[1]}\", !is.na(sex))}."
    ))
  }
  # A sex's own rows take the place of the shared rows of the same label
  # (parameters_for_sex()), so shared rows that each sex replaces are not
  # read.
  unused_shared <- values |>
    dplyr::group_by(dplyr::across(dplyr::all_of(
      c("module_name", "fleet", "label")
    ))) |>
    dplyr::filter(
      is.na(.data[["sex"]]),
      all(.env[["sexes"]] %in% .data[["sex"]])
    ) |>
    dplyr::ungroup()
  if (nrow(unused_shared) > 0) {
    labels <- unique(unused_shared[["label"]])
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows for both sexes and rows of
      each sex.",
      "i" = "Each sex reads its own rows, so the rows with {.var sex} NA are
      not used. Remove them.",
      "i" = "Count the rows with {.code dplyr::filter(parameters,
      label == \"{labels[1]}\") |> dplyr::count(module_name, fleet, sex)}."
    ))
  }
  # The proportion of each year's recruits that are female is 1 Population
  # parameter shared by both sexes: proportion_female, an input on the
  # natural scale, or logit_proportion_female, which can be estimated.
  is_population <- values[["module_name"]] == "Population"
  proportion_labels <- intersect(
    c("proportion_female", "logit_proportion_female"),
    values[["label"]][is_population]
  )
  if (length(proportion_labels) != 1) {
    given <- if (length(proportion_labels) == 2) {
      "both {.val proportion_female} and {.val logit_proportion_female}"
    } else {
      "neither {.val proportion_female} nor {.val logit_proportion_female}"
    }
    cli::cli_abort(c(
      "x" = paste(
        "A model with 2 sexes has",
        given,
        "in {.arg parameters}."
      ),
      "i" = "It needs 1 of them to split the recruits by sex:
      {.val proportion_female} (an input between 0 and 1) or
      {.val logit_proportion_female} (estimated or not), as 1 value or 1 per
      year, with {.var sex} NA.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      module_name == \"Population\")}."
    ))
  }
  check_constant_proportions(
    dplyr::filter(
      values,
      is_population,
      .data[["label"]] == "proportion_female"
    ),
    "It is an input on the natural scale. To estimate the proportion of
    recruits that are female, give {.val logit_proportion_female} instead."
  )
  spawning_weights <- dplyr::filter(
    values,
    is_population,
    .data[["label"]] == "spawning_biomass_weight"
  )
  if (!setequal(spawning_weights[["sex"]], sexes)) {
    found <- spawning_weights[["sex"]]
    cli::cli_abort(c(
      "x" = "A model with 2 sexes needs 1 Population
      {.val spawning_biomass_weight} row for each sex, but has rows of
      {.var sex} {.val {found}}.",
      "i" = "Spawning biomass is the sum over sexes of the weight times mature
      biomass. For mature male biomass, give 1 for males and 0 for females.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      label == \"spawning_biomass_weight\")}."
    ))
  }
  check_constant_proportions(
    spawning_weights,
    "It is the share of each sex's mature biomass in spawning biomass, a
    known value."
  )
  invisible(TRUE)
}

#' Weight at length of 1 sex, years by length bins
#'
#' The model applies 1 weight at length to both maturity stages, so
#' different immature weights would be dropped without a word.
#' @noRd
catch_at_length_weight_at_length <- function(data, n_years, n_lengths) {
  weight_values <- model_weight_at_length(data, maturity = "mature")
  if (length(weight_values) == 0) {
    weight_values <- model_weight_at_length(data)
  }
  immature_weight_values <- model_weight_at_length(data, maturity = "immature")
  if (
    length(immature_weight_values) > 0 &&
      !isTRUE(all.equal(immature_weight_values, weight_values))
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has different {.val weight_at_length} for immature
      and mature individuals.",
      "i" = "A catch-at-length model uses 1 weight at length for both
      stages. Give the same values for both, or rows with {.var maturity}
      NA."
    ))
  }
  if (
    length(weight_values) == 0 ||
      !length(weight_values) %in%
        c(n_lengths, n_years * n_lengths, (n_years + 1) * n_lengths)
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val {length(weight_values)}} {.val weight_at_length}
      values for {.val {n_lengths}} length bins and {.val {n_years}} years.",
      "i" = "Provide 1 row per length bin, or 1 row per year and length bin."
    ))
  }
  if (length(weight_values) == n_years * n_lengths) {
    weight_values <- c(
      weight_values,
      utils::tail(weight_values, n_lengths)
    )
  }
  matrix(
    weight_values,
    nrow = n_years + 1,
    ncol = n_lengths,
    byrow = TRUE
  )
}

#' Terminal molt probability of 1 sex, years (plus 1) by length bins
#' @noRd
catch_at_length_terminal_molt_probability <- function(
  data,
  n_years,
  n_lengths
) {
  terminal_molt_values <- model_terminal_molt_probability_at_length(data)
  if (
    length(terminal_molt_values) == 0 ||
      !length(terminal_molt_values) %in%
        c(n_lengths, n_years * n_lengths, (n_years + 1) * n_lengths)
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val {length(terminal_molt_values)}}
      {.val terminal_molt_probability_at_length} values for
      {.val {n_lengths}} length bins and {.val {n_years}} years.",
      "i" = "Provide 1 row per length bin, or 1 row per year and length bin."
    ))
  }
  if (length(terminal_molt_values) == n_years * n_lengths) {
    terminal_molt_values <- c(
      terminal_molt_values,
      utils::tail(terminal_molt_values, n_lengths)
    )
  }
  matrix(
    terminal_molt_values,
    nrow = n_years + 1,
    ncol = n_lengths,
    byrow = TRUE
  )
}

#' 1 fleet's data and settings for the catch-at-length model
#'
#' `series` has 1 element per sex in the fleet's data, with `sex` NA for both
#' sexes together. Each has the maturity stage of its index and its observed
#' length compositions.
#' @noRd
initialize_catch_at_length_fleet <- function(
  data,
  parameters,
  fleet,
  lengths,
  length_midpoints,
  sexes
) {
  n_years <- get_n_years(data)
  n_lengths <- length(lengths)
  fleet_rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] %in% .env[["fleet"]]
  )
  data_types <- unique(fleet_rows[["type"]])
  check_composition_sizes(fleet_rows, fleet)

  has_catch <- any(
    c("catch", "catch_retained", "catch_discarded") %in% data_types
  )
  has_catch_retained <- "catch_retained" %in% data_types
  has_catch_discarded <- "catch_discarded" %in% data_types

  if (has_catch && "length_comp" %in% data_types) {
    check_zero_catch_compositions(fleet_rows, fleet)
  }

  max_fleet_year <- max(fleet_rows[["timing"]], na.rm = TRUE)
  n_index_years <- if (
    is.finite(max_fleet_year) &&
      max_fleet_year > get_end_year(data)
  ) {
    n_years + 1L
  } else {
    n_years
  }
  n_composition_years <- if (has_catch) n_years else n_index_years

  series_sexes <- if ("sex" %in% colnames(fleet_rows)) {
    unique(fleet_rows[["sex"]])
  } else {
    NA_character_
  }
  series <- lapply(series_sexes, function(sex) {
    sex_rows <- if ("sex" %in% colnames(fleet_rows)) {
      dplyr::filter(fleet_rows, .data[["sex"]] %in% .env[["sex"]])
    } else {
      fleet_rows
    }
    list(
      sex = sex,
      index_maturity = if ("index" %in% sex_rows[["type"]]) {
        unique(sex_rows[["maturity"]][sex_rows[["type"]] == "index"])[1]
      } else {
        NA_character_
      },
      length_comp = read_catch_at_length_comps(
        sex_rows,
        fleet,
        lengths,
        n_composition_years
      )
    )
  })

  module_types_by_sex <- function(module_name) {
    lapply(sexes, function(sex) {
      module_type_for_sex(parameters, module_name, fleet, sex)
    })
  }
  list(
    module_types = list(
      selectivity = module_types_by_sex("Selectivity"),
      retention = module_types_by_sex("Retention")
    ),
    has_catch = has_catch,
    has_catch_retained = has_catch_retained,
    has_catch_discarded = has_catch_discarded,
    observed_catch_units = fleet_units(fleet_rows, "catch"),
    observed_catch_retained_units = fleet_units(fleet_rows, "catch_retained"),
    observed_catch_discarded_units = fleet_units(fleet_rows, "catch_discarded"),
    observed_index_units = fleet_units(fleet_rows, "index"),
    n_index_years = n_index_years,
    series = series,
    length_bins = lengths,
    length_bin_midpoints = length_midpoints
  )
}

#' The length composition series of 1 fleet's rows of 1 sex, by link
#' @noRd
read_catch_at_length_comps <- function(
  sex_rows,
  fleet,
  lengths,
  n_composition_years
) {
  n_lengths <- length(lengths)
  length_comp_series <- list()
  if (!"length_comp" %in% sex_rows[["type"]]) {
    return(length_comp_series)
  }
  composition_rows <- resolve_length_comp_links(
    dplyr::filter(sex_rows, .data[["type"]] == "length_comp")
  )
  series_links <- unique(stats::na.omit(composition_rows[["resolved_link"]]))
  for (link_name in series_links) {
    series_rows <- dplyr::filter(
      composition_rows,
      .data[["resolved_link"]] == .env[["link_name"]]
    ) |>
      dplyr::filter(.data[["length"]] %in% lengths) |>
      dplyr::arrange(.data[["timing"]], match(.data[["length"]], lengths))
    counts <- series_rows |>
      dplyr::mutate(
        sample_size = ifelse(
          .data[["observed"]] == -999,
          1,
          unlist(parse_data_distribution(.data[["uncertainty"]])[["size"]])
        ),
        count = ifelse(
          .data[["unit"]] == "number",
          .data[["observed"]],
          .data[["observed"]] * .data[["sample_size"]]
        )
      ) |>
      dplyr::pull(.data[["count"]])
    check_comp_dimensions(
      counts,
      n_composition_years,
      n_lengths,
      "length_comp",
      fleet,
      series_rows
    )
    length_comp_series[[link_name]] <- matrix(
      missing_to_na(counts),
      n_composition_years,
      n_lengths,
      byrow = TRUE
    )
  }
  length_comp_series
}

#' 1 likelihood entry per data set of a fleet in the catch-at-length model
#'
#' Each entry has the `sex` of its series (NA for both sexes together), and
#' the name of a series of 1 sex includes the sex.
#' @noRd
initialize_catch_at_length_likelihoods <- function(data, fleet, fleet_data) {
  likelihoods <- list()
  for (series in fleet_data[["series"]]) {
    sex <- series[["sex"]]
    sex_data <- rows_of_sex(data, sex)
    fleet_rows <- dplyr::filter(
      get_data(sex_data),
      .data[["fleet"]] %in% .env[["fleet"]]
    )
    series_name <- function(data_type) {
      make.names(
        paste(c(fleet, stats::na.omit(sex), data_type), collapse = "_")
      )
    }
    present_types <- unique(fleet_rows[["type"]])

    for (data_type in intersect(
      c("index", "catch", "catch_retained", "catch_discarded"),
      present_types
    )) {
      observed <- switch(
        data_type,
        index = missing_to_na(model_index(sex_data, fleet)),
        catch = initialize_catch(sex_data, fleet),
        catch_retained = {
          values <- missing_to_na(model_catch_retained(sex_data, fleet))
          values[values %in% 0] <- NA
          values
        },
        catch_discarded = {
          values <- missing_to_na(model_catch_discarded(sex_data, fleet))
          values[values %in% 0] <- NA
          values
        }
      )
      data_type_rows <- dplyr::filter(fleet_rows, .data[["type"]] == data_type)
      uncertainty <- parse_data_distribution(data_type_rows[["uncertainty"]])
      likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
      likelihoods[[length(likelihoods) + 1]] <- list(
        name = series_name(data_type),
        fleet = fleet,
        sex = sex,
        data_type = data_type,
        family = likelihood_family,
        link = unique(stats::na.omit(uncertainty[["link"]])),
        observed = observed,
        parameters = shape_like_observed(
          likelihood_families[[likelihood_family]][["parameters"]](
            uncertainty
          ),
          observed
        ),
        # Filled by link_estimated_family_parameters().
        estimated_parameters = list()
      )
    }

    if ("length_comp" %in% present_types) {
      composition_rows <- resolve_length_comp_links(
        dplyr::filter(fleet_rows, .data[["type"]] == "length_comp")
      )
      for (link_name in names(series[["length_comp"]])) {
        observed <- series[["length_comp"]][[link_name]]
        series_rows <- dplyr::filter(
          composition_rows,
          .data[["resolved_link"]] == .env[["link_name"]],
          .data[["length"]] %in% fleet_data[["length_bins"]]
        ) |>
          dplyr::arrange(
            .data[["timing"]],
            match(.data[["length"]], fleet_data[["length_bins"]])
          )
        uncertainty <- parse_data_distribution(series_rows[["uncertainty"]])
        likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
        likelihoods[[length(likelihoods) + 1]] <- list(
          name = series_name(link_name),
          fleet = fleet,
          sex = sex,
          data_type = "length_comp",
          family = likelihood_family,
          link = link_name,
          observed = observed,
          parameters = shape_like_observed(
            likelihood_families[[likelihood_family]][["parameters"]](
              uncertainty
            ),
            observed
          ),
          estimated_parameters = list()
        )
      }
    }
  }
  likelihoods
}

#' Resolve length composition link names per series and fill missing-year rows
#' @noRd
resolve_length_comp_links <- function(composition_rows) {
  composition_rows[["parsed_link"]] <- vapply(
    composition_rows[["uncertainty"]],
    function(uncertainty_value) {
      if (is.na(uncertainty_value)) {
        return(NA_character_)
      }
      parse_data_distribution(uncertainty_value)[["link"]]
    },
    character(1)
  )
  composition_rows[["resolved_link"]] <- dplyr::case_when(
    composition_rows[["parsed_link"]] == "lengthcomp_proportion" &
      composition_rows[["maturity"]] %in% "immature" ~
      "lengthcomp_immature_proportion",
    composition_rows[["parsed_link"]] == "lengthcomp_proportion" &
      composition_rows[["maturity"]] %in% "mature" ~
      "lengthcomp_mature_proportion",
    .default = composition_rows[["parsed_link"]]
  )
  composition_rows |>
    dplyr::group_by(.data[["maturity"]]) |>
    dplyr::mutate(
      resolved_link = if (
        length(unique(stats::na.omit(.data[["resolved_link"]]))) == 1L
      ) {
        dplyr::coalesce(
          .data[["resolved_link"]],
          unique(stats::na.omit(.data[["resolved_link"]]))
        )
      } else {
        .data[["resolved_link"]]
      }
    ) |>
    dplyr::ungroup()
}

##--GMACS (catch-at-size)----

#' Read the data and module types the catch-at-size model needs
#'
#' With a `sex` column, the model has 2 sexes ("female" and "male") and
#' reads each sex's life-history rows and data series. Weight at size and
#' terminal molt rows with `sex` NA apply to a sex with none of its own
#' (rows_of_sex()). Fleet rows with `sex` NA are a data series of both sexes
#' together.
#'
#' @inheritParams initialize_model_data
#' @return The model data list (the `model_data` element of initialize_fims()).
#' @noRd
initialize_gmacs_data <- function(parameters, data) {
  fleet_names <- parameters |>
    dplyr::pull(.data[["fleet"]]) |>
    unique() |>
    stats::na.omit() |>
    as.character()
  n_years <- get_n_years(data)
  sizes <- get_sizes(data)
  n_sizes <- get_n_sizes(data)
  growth_type <- module_type(parameters, "Growth")
  if (is.null(growth_modules[[growth_type]])) {
    cli::cli_abort(c(
      "x" = "There is no growth module {.val {growth_type}}.",
      "i" = "The growth modules are {.val {names(growth_modules)}}.",
      "i" = "Check the module types with {.code dplyr::distinct(parameters,
      module_name, module_type)}."
    ))
  }
  size_edges <- edges_from_lower_edges(sizes)
  size_midpoints <- (size_edges[-1] + size_edges[-length(size_edges)]) / 2

  sexes <- gmacs_sexes(data)
  check_gmacs_sexes(parameters, data, sexes)
  # Each sex's population rows (rows_of_sex()).
  sex_data <- lapply(sexes, function(sex) {
    rows_of_sex(
      data,
      sex,
      shared_types = c(
        "weight_at_size",
        "terminal_molt_probability_at_size"
      )
    )
  })

  recruitment_rows <- dplyr::filter(
    parameters,
    .data[["module_name"]] == "Recruitment"
  )
  max_recruit_size_bin <- min(3L, n_sizes)

  populations <- list(
    population = list(
      module_types = list(
        growth = growth_type,
        recruitment = module_type(parameters, "Recruitment"),
        recruitment_process = recruitment_process_type(
          recruitment_rows[["label"]]
        )
      ),
      sexes = sexes,
      # 1 element per sex.
      growth_inputs = lapply(sex_data, function(sex_frame) {
        growth_modules[[growth_type]][["inputs"]](
          sex_frame,
          parameters,
          size_edges
        )
      }),
      size_edges = size_edges,
      size_midpoints = size_midpoints,
      weight_at_size = lapply(
        sex_data,
        gmacs_weight_at_size,
        n_years,
        n_sizes
      ),
      terminal_molt_probability = lapply(
        sex_data,
        gmacs_terminal_molt_probability,
        n_years,
        n_sizes
      ),
      m_fractions = c(0.62, 0.01, 0.37),
      max_recruit_size_bin = max_recruit_size_bin,
      fleets = fleet_names
    )
  )

  fleets <- lapply(stats::setNames(fleet_names, fleet_names), function(fleet) {
    initialize_gmacs_fleet(
      data,
      parameters,
      fleet,
      sizes,
      size_midpoints,
      sexes
    )
  })
  fleet_likelihoods <- do.call(
    c,
    lapply(fleet_names, function(fleet) {
      initialize_gmacs_likelihoods(data, fleet, fleets[[fleet]])
    })
  )
  population_likelihoods <- do.call(
    c,
    lapply(seq_along(sexes), function(i) {
      initialize_population_likelihoods(sex_data[[i]], sexes[i])
    })
  )

  list(
    model_type = "GMACS",
    n_years = n_years,
    start_year = get_start_year(data),
    ages = numeric(0),
    n_ages = 0L,
    sizes = sizes,
    n_sizes = n_sizes,
    populations = populations,
    fleets = fleets,
    likelihoods = c(fleet_likelihoods, population_likelihoods),
    adreport = FALSE
  )
}

#' The sexes of a catch-at-size model
#'
#' The sexes in the data's `sex` column, such as "female" and "male". NA when
#' there is no such column or every value is NA: a model with 1 sex, or with
#' the sexes together.
#' @noRd
gmacs_sexes <- function(data) {
  rows <- get_data(data)
  if (!"sex" %in% colnames(rows) || all(is.na(rows[["sex"]]))) {
    return(NA_character_)
  }
  sort(unique(stats::na.omit(rows[["sex"]])))
}

#' Stop when the inputs of a model with 2 sexes are not given by sex
#'
#' Every parameter row of 1 sex must be read by the model. With 2 sexes,
#' growth increments must say whose growth they measure, the recruits must
#' be split by sex, and spawning biomass needs each sex's weight. FIMS
#' assumes none of these.
#' @noRd
check_gmacs_sexes <- function(parameters, data, sexes) {
  rows <- get_data(data)
  if (length(sexes) == 1 && !is.na(sexes)) {
    cli::cli_abort(c(
      "x" = "{.arg data} has rows of {.var sex} {.val {sexes}} only.",
      "i" = "A model with 2 sexes needs data of both {.val female} and
      {.val male}. For a model with 1 sex, give {.var sex} NA.",
      "i" = "Count the rows with {.code dplyr::count(data, sex)}."
    ))
  }
  parameters <- add_process_columns(parameters)
  # A parameter row of a sex the model does not have is not read
  # (parameters_for_sex()).
  unknown_sexes <- setdiff(
    stats::na.omit(parameters[["sex"]]),
    stats::na.omit(sexes)
  )
  if (length(unknown_sexes) > 0) {
    cli::cli_abort(c(
      "x" = "{.arg parameters} has rows of {.var sex}
      {.val {unknown_sexes}}, but the data have no rows of
      {?that sex/those sexes}.",
      "i" = "The data's {.var sex} column gives the model its sexes. A model
      with 1 sex needs {.var sex} NA on every parameter row.",
      "i" = "Count the rows with {.code dplyr::count(parameters, module_name,
      label, sex)}."
    ))
  }
  if (length(sexes) == 1) {
    return(invisible(TRUE))
  }
  if (any(rows[["type"]] == "growth_increment" & is.na(rows[["sex"]]))) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val growth_increment} rows with {.var sex}
      NA, in a model with 2 sexes.",
      "i" = "Each sex has its own growth, so give each growth increment the
      sex it was measured on.",
      "i" = "Find the rows with {.code dplyr::filter(data,
      type == \"growth_increment\", is.na(sex))}."
    ))
  }
  values <- dplyr::filter(parameters, is.na(.data[["target_label"]]))
  # The model reads F and discard mortality of the fleet, and the recruits
  # and their split by sex, for both sexes together.
  shared_labels <- c(
    "log_Fmort",
    "discard_mortality",
    "log_r",
    "proportion_female",
    "logit_proportion_female"
  )
  shared_by_sex <- dplyr::filter(
    values,
    .data[["label"]] %in% shared_labels,
    !is.na(.data[["sex"]])
  )
  if (nrow(shared_by_sex) > 0) {
    labels <- unique(shared_by_sex[["label"]])
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows of 1 sex.",
      "i" = "The model reads {.val {shared_labels}} for both sexes together,
      so their rows need {.var sex} NA.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      label == \"{labels[1]}\", !is.na(sex))}."
    ))
  }
  # A sex's own rows take the place of the shared rows of the same label
  # (parameters_for_sex()), so shared rows that each sex replaces are not
  # read.
  unused_shared <- values |>
    dplyr::group_by(dplyr::across(dplyr::all_of(
      c("module_name", "fleet", "label")
    ))) |>
    dplyr::filter(
      is.na(.data[["sex"]]),
      all(.env[["sexes"]] %in% .data[["sex"]])
    ) |>
    dplyr::ungroup()
  if (nrow(unused_shared) > 0) {
    labels <- unique(unused_shared[["label"]])
    cli::cli_abort(c(
      "x" = "{.val {labels}} {?has/have} rows for both sexes and rows of
      each sex.",
      "i" = "Each sex reads its own rows, so the rows with {.var sex} NA are
      not used. Remove them.",
      "i" = "Count the rows with {.code dplyr::filter(parameters,
      label == \"{labels[1]}\") |> dplyr::count(module_name, fleet, sex)}."
    ))
  }
  # The proportion of each year's recruits that are female is 1 Population
  # parameter shared by both sexes: proportion_female, an input on the
  # natural scale, or logit_proportion_female, which can be estimated.
  is_population <- values[["module_name"]] == "Population"
  proportion_labels <- intersect(
    c("proportion_female", "logit_proportion_female"),
    values[["label"]][is_population]
  )
  if (length(proportion_labels) != 1) {
    given <- if (length(proportion_labels) == 2) {
      "both {.val proportion_female} and {.val logit_proportion_female}"
    } else {
      "neither {.val proportion_female} nor {.val logit_proportion_female}"
    }
    cli::cli_abort(c(
      "x" = paste(
        "A model with 2 sexes has",
        given,
        "in {.arg parameters}."
      ),
      "i" = "It needs 1 of them to split the recruits by sex:
      {.val proportion_female} (an input between 0 and 1) or
      {.val logit_proportion_female} (estimated or not), as 1 value or 1 per
      year, with {.var sex} NA.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      module_name == \"Population\")}."
    ))
  }
  check_constant_proportions(
    dplyr::filter(
      values,
      is_population,
      .data[["label"]] == "proportion_female"
    ),
    "It is an input on the natural scale. To estimate the proportion of
    recruits that are female, give {.val logit_proportion_female} instead."
  )
  spawning_weights <- dplyr::filter(
    values,
    is_population,
    .data[["label"]] == "spawning_biomass_weight"
  )
  if (!setequal(spawning_weights[["sex"]], sexes)) {
    found <- spawning_weights[["sex"]]
    cli::cli_abort(c(
      "x" = "A model with 2 sexes needs 1 Population
      {.val spawning_biomass_weight} row for each sex, but has rows of
      {.var sex} {.val {found}}.",
      "i" = "Spawning biomass is the sum over sexes of the weight times mature
      biomass. For mature male biomass, give 1 for males and 0 for females.",
      "i" = "Find the rows with {.code dplyr::filter(parameters,
      label == \"spawning_biomass_weight\")}."
    ))
  }
  check_constant_proportions(
    spawning_weights,
    "It is the share of each sex's mature biomass in spawning biomass, a
    known value."
  )
  invisible(TRUE)
}

#' Weight at size of 1 sex, years by size bins
#'
#' The model applies 1 weight at size to both maturity stages, so
#' different immature weights would be dropped without a word.
#' @noRd
gmacs_weight_at_size <- function(data, n_years, n_sizes) {
  weight_values <- model_weight_at_size(data, maturity = "mature")
  if (length(weight_values) == 0) {
    weight_values <- model_weight_at_size(data)
  }
  immature_weight_values <- model_weight_at_size(data, maturity = "immature")
  if (
    length(immature_weight_values) > 0 &&
      !isTRUE(all.equal(immature_weight_values, weight_values))
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has different {.val weight_at_size} for immature
      and mature individuals.",
      "i" = "A GMACS catch-at-size model uses 1 weight at size for both
      stages. Give the same values for both, or rows with {.var maturity}
      NA."
    ))
  }
  if (
    length(weight_values) == 0 ||
      !length(weight_values) %in%
        c(n_sizes, n_years * n_sizes, (n_years + 1) * n_sizes)
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val {length(weight_values)}} {.val weight_at_size}
      values for {.val {n_sizes}} size bins and {.val {n_years}} years.",
      "i" = "Provide 1 row per size bin, or 1 row per year and size bin."
    ))
  }
  if (length(weight_values) == n_years * n_sizes) {
    weight_values <- c(
      weight_values,
      utils::tail(weight_values, n_sizes)
    )
  }
  matrix(
    weight_values,
    nrow = n_years + 1,
    ncol = n_sizes,
    byrow = TRUE
  )
}

#' Terminal molt probability of 1 sex, years (plus 1) by size bins
#' @noRd
gmacs_terminal_molt_probability <- function(data, n_years, n_sizes) {
  terminal_molt_values <- model_terminal_molt_probability_at_size(data)
  if (
    length(terminal_molt_values) == 0 ||
      !length(terminal_molt_values) %in%
        c(n_sizes, n_years * n_sizes, (n_years + 1) * n_sizes)
  ) {
    cli::cli_abort(c(
      "x" = "{.arg data} has {.val {length(terminal_molt_values)}}
      {.val terminal_molt_probability_at_size} values for
      {.val {n_sizes}} size bins and {.val {n_years}} years.",
      "i" = "Provide 1 row per size bin, or 1 row per year and size bin."
    ))
  }
  if (length(terminal_molt_values) == n_years * n_sizes) {
    terminal_molt_values <- c(
      terminal_molt_values,
      utils::tail(terminal_molt_values, n_sizes)
    )
  }
  matrix(
    terminal_molt_values,
    nrow = n_years + 1,
    ncol = n_sizes,
    byrow = TRUE
  )
}

#' 1 fleet's data and settings for the GMACS catch-at-size model
#'
#' `series` has 1 element per sex in the fleet's data, with `sex` NA for both
#' sexes together. Each has the maturity stage of its index and its observed
#' size compositions.
#' @noRd
initialize_gmacs_fleet <- function(
  data,
  parameters,
  fleet,
  sizes,
  size_midpoints,
  sexes
) {
  n_years <- get_n_years(data)
  n_sizes <- length(sizes)
  fleet_rows <- dplyr::filter(
    get_data(data),
    .data[["fleet"]] %in% .env[["fleet"]]
  )
  data_types <- unique(fleet_rows[["type"]])
  check_composition_sizes(fleet_rows, fleet)

  has_catch <- any(
    c("catch", "catch_retained", "catch_discarded") %in% data_types
  )
  has_catch_retained <- "catch_retained" %in% data_types
  has_catch_discarded <- "catch_discarded" %in% data_types

  if (has_catch && "size_comp" %in% data_types) {
    check_zero_catch_compositions(fleet_rows, fleet)
  }

  max_fleet_year <- max(fleet_rows[["timing"]], na.rm = TRUE)
  n_index_years <- if (
    is.finite(max_fleet_year) &&
      max_fleet_year > get_end_year(data)
  ) {
    n_years + 1L
  } else {
    n_years
  }
  n_composition_years <- if (has_catch) n_years else n_index_years

  series_sexes <- if ("sex" %in% colnames(fleet_rows)) {
    unique(fleet_rows[["sex"]])
  } else {
    NA_character_
  }
  series <- lapply(series_sexes, function(sex) {
    sex_rows <- if ("sex" %in% colnames(fleet_rows)) {
      dplyr::filter(fleet_rows, .data[["sex"]] %in% .env[["sex"]])
    } else {
      fleet_rows
    }
    list(
      sex = sex,
      index_maturity = if ("index" %in% sex_rows[["type"]]) {
        unique(sex_rows[["maturity"]][sex_rows[["type"]] == "index"])[1]
      } else {
        NA_character_
      },
      size_comp = read_gmacs_comps(
        sex_rows,
        fleet,
        sizes,
        n_composition_years
      )
    )
  })

  module_types_by_sex <- function(module_name) {
    lapply(sexes, function(sex) {
      module_type_for_sex(parameters, module_name, fleet, sex)
    })
  }
  list(
    module_types = list(
      selectivity = module_types_by_sex("Selectivity"),
      retention = module_types_by_sex("Retention")
    ),
    has_catch = has_catch,
    has_catch_retained = has_catch_retained,
    has_catch_discarded = has_catch_discarded,
    observed_catch_units = fleet_units(fleet_rows, "catch"),
    observed_catch_retained_units = fleet_units(fleet_rows, "catch_retained"),
    observed_catch_discarded_units = fleet_units(fleet_rows, "catch_discarded"),
    observed_index_units = fleet_units(fleet_rows, "index"),
    n_index_years = n_index_years,
    series = series,
    size_bins = sizes,
    size_bin_midpoints = size_midpoints
  )
}

#' The size composition series of 1 fleet's rows of 1 sex, by link
#' @noRd
read_gmacs_comps <- function(sex_rows, fleet, sizes, n_composition_years) {
  n_sizes <- length(sizes)
  size_comp_series <- list()
  if (!"size_comp" %in% sex_rows[["type"]]) {
    return(size_comp_series)
  }
  composition_rows <- resolve_size_comp_links(
    dplyr::filter(sex_rows, .data[["type"]] == "size_comp")
  )
  series_links <- unique(stats::na.omit(composition_rows[["resolved_link"]]))
  for (link_name in series_links) {
    series_rows <- dplyr::filter(
      composition_rows,
      .data[["resolved_link"]] == .env[["link_name"]]
    ) |>
      dplyr::filter(.data[["size"]] %in% sizes) |>
      dplyr::arrange(.data[["timing"]], match(.data[["size"]], sizes))
    counts <- series_rows |>
      dplyr::mutate(
        sample_size = ifelse(
          .data[["observed"]] == -999,
          1,
          unlist(parse_data_distribution(.data[["uncertainty"]])[["size"]])
        ),
        count = ifelse(
          .data[["unit"]] == "number",
          .data[["observed"]],
          .data[["observed"]] * .data[["sample_size"]]
        )
      ) |>
      dplyr::pull(.data[["count"]])
    check_comp_dimensions(
      counts,
      n_composition_years,
      n_sizes,
      "size_comp",
      fleet,
      series_rows
    )
    size_comp_series[[link_name]] <- matrix(
      missing_to_na(counts),
      n_composition_years,
      n_sizes,
      byrow = TRUE
    )
  }
  size_comp_series
}

#' 1 likelihood entry per data set of a fleet in the GMACS catch-at-size model
#'
#' Each entry has the `sex` of its series (NA for both sexes together), and
#' the name of a series of 1 sex includes the sex.
#' @noRd
initialize_gmacs_likelihoods <- function(data, fleet, fleet_data) {
  likelihoods <- list()
  for (series in fleet_data[["series"]]) {
    sex <- series[["sex"]]
    sex_data <- rows_of_sex(data, sex)
    fleet_rows <- dplyr::filter(
      get_data(sex_data),
      .data[["fleet"]] %in% .env[["fleet"]]
    )
    series_name <- function(data_type) {
      make.names(
        paste(c(fleet, stats::na.omit(sex), data_type), collapse = "_")
      )
    }
    present_types <- unique(fleet_rows[["type"]])

    for (data_type in intersect(
      c("index", "catch", "catch_retained", "catch_discarded"),
      present_types
    )) {
      observed <- switch(
        data_type,
        index = missing_to_na(model_index(sex_data, fleet)),
        catch = initialize_catch(sex_data, fleet),
        catch_retained = {
          values <- missing_to_na(model_catch_retained(sex_data, fleet))
          values[values %in% 0] <- NA
          values
        },
        catch_discarded = {
          values <- missing_to_na(model_catch_discarded(sex_data, fleet))
          values[values %in% 0] <- NA
          values
        }
      )
      data_type_rows <- dplyr::filter(fleet_rows, .data[["type"]] == data_type)
      uncertainty <- parse_data_distribution(data_type_rows[["uncertainty"]])
      likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
      likelihoods[[length(likelihoods) + 1]] <- list(
        name = series_name(data_type),
        fleet = fleet,
        sex = sex,
        data_type = data_type,
        family = likelihood_family,
        link = unique(stats::na.omit(uncertainty[["link"]])),
        observed = observed,
        parameters = shape_like_observed(
          likelihood_families[[likelihood_family]][["parameters"]](
            uncertainty
          ),
          observed
        ),
        # Filled by link_estimated_family_parameters().
        estimated_parameters = list()
      )
    }

    if ("size_comp" %in% present_types) {
      composition_rows <- resolve_size_comp_links(
        dplyr::filter(fleet_rows, .data[["type"]] == "size_comp")
      )
      for (link_name in names(series[["size_comp"]])) {
        observed <- series[["size_comp"]][[link_name]]
        series_rows <- dplyr::filter(
          composition_rows,
          .data[["resolved_link"]] == .env[["link_name"]],
          .data[["size"]] %in% fleet_data[["size_bins"]]
        ) |>
          dplyr::arrange(
            .data[["timing"]],
            match(.data[["size"]], fleet_data[["size_bins"]])
          )
        uncertainty <- parse_data_distribution(series_rows[["uncertainty"]])
        likelihood_family <- unique(stats::na.omit(uncertainty[["family"]]))
        likelihoods[[length(likelihoods) + 1]] <- list(
          name = series_name(link_name),
          fleet = fleet,
          sex = sex,
          data_type = "size_comp",
          family = likelihood_family,
          link = link_name,
          observed = observed,
          parameters = shape_like_observed(
            likelihood_families[[likelihood_family]][["parameters"]](
              uncertainty
            ),
            observed
          ),
          estimated_parameters = list()
        )
      }
    }
  }
  likelihoods
}

#' Resolve size composition link names per series and fill missing-year rows
#' @noRd
resolve_size_comp_links <- function(composition_rows) {
  composition_rows[["parsed_link"]] <- vapply(
    composition_rows[["uncertainty"]],
    function(uncertainty_value) {
      if (is.na(uncertainty_value)) {
        return(NA_character_)
      }
      parse_data_distribution(uncertainty_value)[["link"]]
    },
    character(1)
  )
  composition_rows[["resolved_link"]] <- dplyr::case_when(
    composition_rows[["parsed_link"]] == "sizecomp_proportion" &
      composition_rows[["maturity"]] %in% "immature" ~
      "sizecomp_immature_proportion",
    composition_rows[["parsed_link"]] == "sizecomp_proportion" &
      composition_rows[["maturity"]] %in% "mature" ~
      "sizecomp_mature_proportion",
    .default = composition_rows[["parsed_link"]]
  )
  composition_rows |>
    dplyr::group_by(.data[["maturity"]]) |>
    dplyr::mutate(
      resolved_link = if (
        length(unique(stats::na.omit(.data[["resolved_link"]]))) == 1L
      ) {
        dplyr::coalesce(
          .data[["resolved_link"]],
          unique(stats::na.omit(.data[["resolved_link"]]))
        )
      } else {
        .data[["resolved_link"]]
      }
    ) |>
    dplyr::ungroup()
}
