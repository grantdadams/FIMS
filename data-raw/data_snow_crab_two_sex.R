# Two-sex eastern Bering Sea snow crab data and parameters for the
# catch-at-length model, based on the accepted 2026 GMACS assessment model.
# The GMACS .dat, .ctl and .par files are copied unchanged into
# data-raw/snow_crab/26_gmacs_update_newmat_plus_group from
# Models/26_gmacs_update_newmat_plus_group in
# https://github.com/szuwalski/snow_sept at commit
# b49b3f1ea78fa100c47de223dd560a71ac1dbd1f.
#
# The R version of GMACS (data-raw/snow_crab/gmacs.R) reproduces the GMACS
# objective at gmacs.par and gives the reference values in
# data_snow_crab_two_sex_results ("gmacs", "gmacs_par" and "fit", as for the
# male-only model in data_snow_crab.R). The FIMS form differs from GMACS in
# the ways listed in data_snow_crab.R, and in these:
# * The logits of the proportion of recruits that are male have no sum-to-0
#   constraint and no penalty on the ratio of total female to total male
#   recruits. FIMS estimates the logit of the proportion female, the negative
#   of the GMACS logit, with the same normal penalty (mean 0, sd 2) given as
#   an iid process.
# * Log recruitment is the log of the recruits of both sexes, so it adds
#   log(2) to GMACS's log mean recruitment.
# * Females in the pot fishery have the fleet's F times a by-year asymptote of
#   their selectivity, logit(exp(log_foff + log_fdov)). Every GMACS female
#   scale here is below 1, so the asymptote gives the GMACS female F exactly.
# * Values GMACS holds fixed (immature female initial numbers in the 5
#   largest bins, female survey selectivity in the last bin) are left out of
#   the random walks.
# * Both immature M offsets are estimated, because both are inside their
#   bounds.
#
# Units are as in data_snow_crab.R. Run from the package root with FIMS
# installed or loaded with devtools::load_all(). It stops if the R version
# of GMACS does not give the objective in gmacs.par, or if the refit does not
# converge.

source(file.path("data-raw", "snow_crab", "fims_rows.R"))
source(file.path("data-raw", "snow_crab", "read_gmacs.R"))
source(file.path("data-raw", "snow_crab", "gmacs.R"))
source(file.path("data-raw", "snow_crab", "fit_gmacs.R"))

gmacs_dir <- file.path(
  "data-raw", "snow_crab", "26_gmacs_update_newmat_plus_group"
)
gmacs_data <- read_gmacs_dat(
  file.path(gmacs_dir, "26_snow_update_newmat_plus_group.dat")
)
gmacs_control <- read_gmacs_ctl(file.path(gmacs_dir, "snow.ctl"), gmacs_data)
gmacs_par <- read_gmacs_par(file.path(gmacs_dir, "gmacs.par"))
model_data <- gmacs_model_data(gmacs_data, gmacs_control)
gmacs_values <- gmacs_parameters(gmacs_par[["values"]], model_data)
gmacs_fixed_values <- gmacs_constants(gmacs_par[["values"]], model_data)
gmacs_fit <- gmacs_objective(
  gmacs_values, model_data, gmacs_fixed_values, gmacs_options()
)
# gmacs.par gives the objective to 10 decimal places.
objective_difference <- gmacs_fit[["total"]] - gmacs_par[["objective"]]
if (abs(objective_difference) > 1e-6) {
  cli::cli_abort(c(
    "x" = "The R version of GMACS differs from the gmacs.par objective by
      {.val {objective_difference}}.",
    "i" = "It must match to 1e-6.",
    "i" = "Check the files in {.file {gmacs_dir}} against the source commit."
  ))
}

years <- model_data[["years"]]
n_lengths <- model_data[["n_lengths"]]
lower_edges <- model_data[["length_edges"]][seq_len(n_lengths)]
log_number_scale <- log(1000)
sexes <- c("male", "female")
maturities <- c("mature", "immature")

# Data ---------------------------------------------------------------------

# Weight at length by sex and maturity: 1 GMACS row per group, in the order
# male mature, male immature, female mature, female immature.
weight_rows <- purrr::map(seq_along(sexes), function(sex_index) {
  purrr::map(seq_along(maturities), function(maturity_index) {
    group <- gmacs_group_index(sex_index, maturity_index)
    data_rows(
      "weight_at_length", NA_character_, NA_real_, lower_edges,
      maturities[maturity_index],
      as.numeric(model_data[["weight_at_length"]][group, ]), "mt",
      NA_character_,
      sex = sexes[sex_index]
    )
  })
}) |>
  dplyr::bind_rows()

# Probability of the terminal molt to maturity at post-molt length, by sex,
# for each model year and the year after.
molt_years <- c(years, max(years) + 1)
terminal_molt_rows <- purrr::map(seq_along(sexes), function(sex_index) {
  data_rows(
    "terminal_molt_probability_at_length", NA_character_,
    rep(molt_years, each = n_lengths),
    rep(lower_edges, length(molt_years)), "immature",
    as.vector(t(model_data[["terminal_molt_probability"]][[sex_index]])),
    "proportion", NA_character_,
    sex = sexes[sex_index]
  )
}) |>
  dplyr::bind_rows()

# Retained and discarded catch by sex, and trawl bycatch of both sexes
# together (GMACS sex 0). GMACS gives a CV, and sdlog is sqrt(log(1 + CV^2)).
# Years with no catch get a 0, so log_Fmort stays constant in those years.
catch_rows <- purrr::map(model_data[["catch"]], function(rows) {
  catch_type <- switch(as.character(unique(rows[["type"]])),
    "0" = "catch",
    "1" = "catch_retained",
    "2" = "catch_discarded"
  )
  uncertainty <- paste0(
    "~ dlnorm(meanlog = log_", catch_type, "_expected, sdlog = ",
    format(sqrt(log(1 + rows[["cv"]]^2)), digits = 16, trim = TRUE), ")"
  )
  fleet_name <- gmacs_data[["fleet_names"]][unique(rows[["fleet"]])]
  sex <- gmacs_sex_name(unique(rows[["sex"]]))
  closed_years <- setdiff(years, rows[["year"]])
  dplyr::bind_rows(
    data_rows(
      catch_type, fleet_name, rows[["year"]], NA_real_, NA_character_,
      rows[["observed"]] * 1000, "mt", uncertainty,
      sex = sex
    ),
    data_rows(
      catch_type, fleet_name, closed_years, NA_real_, NA_character_,
      rep(0, length(closed_years)), "mt",
      rep(uncertainty[1], length(closed_years)),
      sex = sex
    )
  ) |>
    dplyr::arrange(.data[["timing"]])
}) |>
  dplyr::bind_rows()

# Survey biomass of mature crabs by sex.
index <- model_data[["index"]]
index_rows <- data_rows(
  "index", gmacs_data[["fleet_names"]][index[["fleet"]]], index[["year"]],
  NA_real_, "mature",
  index[["observed"]] * 1000, "mt",
  paste0(
    "~ dlnorm(meanlog = log_index_expected, sdlog = ",
    format(sqrt(log(1 + index[["cv"]]^2)), digits = 16, trim = TRUE), ")"
  ),
  sex = gmacs_sex_name(index[["sex"]])
)

# Length compositions by sex. Catch compositions in years with no catch are
# left out, as in data_snow_crab.R.
composition_rows <- model_data[["compositions"]] |>
  purrr::map(function(composition) {
    info <- composition[["info"]]
    observed <- composition[["observed"]]
    fleet_number <- unique(info[["fleet"]])
    if (composition[["catch_like"]]) {
      fleet_index <- match(fleet_number, model_data[["fishing_fleets"]])
      keep <- info[["year"]] %in% model_data[["f_years"]][[fleet_index]]
      info <- info[keep, , drop = FALSE]
      observed <- observed[keep, , drop = FALSE]
    }
    catch_type <- unique(info[["type"]])
    expected_name <- dplyr::case_when(
      !composition[["catch_like"]] || catch_type == 0 ~ "lengthcomp_proportion",
      catch_type == 1 ~ "lengthcomp_retained_proportion",
      .default = "lengthcomp_discarded_proportion"
    )
    data_rows(
      "length_comp", gmacs_data[["fleet_names"]][fleet_number],
      rep(info[["year"]], each = n_lengths),
      rep(lower_edges, nrow(info)),
      switch(as.character(unique(info[["maturity"]])),
        "0" = NA_character_,
        "1" = "mature",
        "2" = "immature"
      ),
      as.vector(t(observed)), "proportion",
      rep(
        paste0(
          "~ robust_normal_multinomial(prob = ", expected_name, ", size = ",
          format(info[["sample_size"]], digits = 16, trim = TRUE), ")"
        ),
        each = n_lengths
      ),
      sex = gmacs_sex_name(unique(info[["sex"]]))
    )
  }) |>
  dplyr::bind_rows()

# Molt increments by premolt length and sex. GMACS uses the CV as sdlog.
growth_observations <- model_data[["growth"]]
growth_rows <- data_rows(
  "growth_increment", NA_character_, NA_real_,
  growth_observations[["premolt_length"]], "immature",
  growth_observations[["increment"]], "mm",
  paste0(
    "~ dlnorm(meanlog = log_growth_increment_expected, sdlog = ",
    format(growth_observations[["cv"]], digits = 16, trim = TRUE), ")"
  ),
  sex = gmacs_sex_name(growth_observations[["sex"]])
)

data_snow_crab_two_sex <- dplyr::bind_rows(
  weight_rows, terminal_molt_rows, catch_rows, index_rows, composition_rows,
  growth_rows
)

if (saved_data_changed(data_snow_crab_two_sex, "data_snow_crab_two_sex")) {
  usethis::use_data(data_snow_crab_two_sex, overwrite = TRUE)
}

# Parameters at gmacs.par --------------------------------------------------

frame <- FIMS::FIMSFrame(data_snow_crab_two_sex)

# A sex's GMACS value. Female names end in "_female" in the R version of
# GMACS.
gmacs_value <- function(name, sex) {
  gmacs_values[[if (sex == "male") name else paste0(name, "_female")]]
}

# In the 2 closed years F is 0, so the female asymptote there is not
# estimated.
pot_years <- model_data[["f_years"]][[1]]
female_scale <- rep(gmacs_values[["log_f_offset_female"]][1], length(years))
female_scale[match(model_data[["female_f_years"]][[1]], years)] <-
  female_scale[match(model_data[["female_f_years"]][[1]], years)] +
  gmacs_values[["log_f_deviations_female_pot"]]
selectivity_rows <- dplyr::bind_rows(
  purrr::map(sexes, function(sex) {
    FIMS::setup_default_Selectivity(frame, "Pot_Fishery", "Logistic") |>
      dplyr::mutate(
        value = logistic_values(gmacs_value("selectivity_pot", sex)),
        sex = sex
      )
  }),
  FIMS:::setup_default_parameters_template(n_parameters = length(years)) |>
    dplyr::mutate(
      module_name = "Selectivity",
      fleet = "Pot_Fishery",
      module_type = "Logistic",
      label = "logit_asymptote",
      sex = "female",
      timing = years,
      value = female_scale - log(1 - exp(female_scale)),
      estimation_type = dplyr::if_else(
        years %in% pot_years, "fixed_effects", "constant"
      )
    ),
  FIMS::setup_default_Selectivity(frame, "Trawl_Bycatch", "Logistic") |>
    dplyr::mutate(value = logistic_values(gmacs_values[["selectivity_trawl"]])),
  purrr::map(sexes, function(sex) {
    dplyr::bind_rows(
      FIMS::setup_default_Selectivity(
        frame, "NMFS_Trawl_1982", "LengthSpecific"
      ) |>
        dplyr::mutate(
          value = logit_from_log(gmacs_value("log_selectivity_nmfs_1982", sex))
        ),
      FIMS::setup_default_Selectivity(
        frame, "NMFS_Trawl_1989", "LengthSpecific"
      ) |>
        dplyr::mutate(
          value = logit_from_log(gmacs_value("log_selectivity_nmfs_1989", sex))
        )
    ) |>
      dplyr::mutate(sex = sex)
  })
) |>
  dplyr::mutate(
    estimation_type = dplyr::if_else(
      .data[["label"]] == "logit_asymptote",
      .data[["estimation_type"]], "fixed_effects"
    )
  )
# GMACS holds female survey selectivity in the last bin fixed.
layout <- model_data[["selectivity_layout"]]
selectivity_phase <- model_data[["selectivity_parameters"]][["phase"]]
for (fleet_number in 3:4) {
  rows <- gmacs_selectivity_rows(layout, "selectivity", 2, fleet_number)
  fixed_lengths <- lower_edges[selectivity_phase[rows] <= 0]
  selectivity_rows <- dplyr::mutate(
    selectivity_rows,
    estimation_type = dplyr::if_else(
      .data[["fleet"]] %in% gmacs_data[["fleet_names"]][fleet_number] &
        .data[["sex"]] %in% "female" &
        .data[["length"]] %in% fixed_lengths,
      "constant", .data[["estimation_type"]]
    )
  )
}

# Pot retention is logistic for males. Females are never retained (GMACS
# retention flag 0): a constant retention of 0.
retention_rows <- dplyr::bind_rows(
  frame |>
    FIMS::setup_default_Retention("Pot_Fishery", "Logistic") |>
    dplyr::mutate(
      value = logistic_values(gmacs_values[["retention_pot"]]),
      estimation_type = "fixed_effects",
      sex = "male"
    ),
  frame |>
    FIMS::setup_default_Retention("Pot_Fishery", "Constant") |>
    dplyr::mutate(value = 0, sex = "female")
)

# 1 F per fleet for both sexes: GMACS male F.
fleet_log_f <- function(fleet_index, log_f_deviations) {
  log_f <- rep(-200, length(years))
  catch_years <- match(model_data[["f_years"]][[fleet_index]], years)
  log_f[catch_years] <- gmacs_values[["log_mean_f"]][fleet_index] +
    log_f_deviations
  log_f
}
fishing_fleet_rows <- function(fleet, log_f, discard_mortality) {
  FIMS::setup_default_Fleet(frame, fleet) |>
    dplyr::mutate(
      value = dplyr::case_when(
        .data[["label"]] == "log_Fmort" ~
          log_f[match(.data[["timing"]], years)],
        .data[["label"]] == "discard_mortality" ~ discard_mortality,
        .default = .data[["value"]]
      )
    )
}
fleet_rows <- dplyr::bind_rows(
  fishing_fleet_rows(
    "Pot_Fishery", fleet_log_f(1, gmacs_values[["log_f_deviations_pot"]]),
    model_data[["discard_mortality"]][1]
  ),
  fishing_fleet_rows(
    "Trawl_Bycatch", fleet_log_f(2, gmacs_values[["log_f_deviations_trawl"]]),
    model_data[["discard_mortality"]][2]
  ),
  # GMACS fixes survey catchability at 1 for both sexes.
  FIMS::setup_default_Fleet(frame, "NMFS_Trawl_1982") |>
    dplyr::mutate(estimation_type = "constant"),
  FIMS::setup_default_Fleet(frame, "NMFS_Trawl_1989") |>
    dplyr::mutate(estimation_type = "constant")
)

# Recruits of both sexes enter the 3 smallest length bins with the same gamma
# size distribution (GMACS female offsets of 0).
check_gmacs_input(c(
  "Recruits of both sexes have the same length distribution" =
    all(gmacs_fixed_values[["recruitment_length_offset_female"]] == 0)
))
log_mean_recruitment <- log(2) + gmacs_values[["log_mean_recruitment"]] +
  log_number_scale
recruitment_rows <- dplyr::bind_rows(
  FIMS:::setup_default_parameters_template(n_parameters = 2) |>
    dplyr::mutate(
      module_name = "Recruitment",
      module_type = "GammaLength",
      label = c("log_recruit_alpha", "log_recruit_beta"),
      value = log(c(
        gmacs_fixed_values[["recruitment_length_mean"]],
        gmacs_fixed_values[["recruitment_length_scale"]]
      )),
      estimation_type = "constant"
    ),
  FIMS:::setup_default_parameters_template(n_parameters = length(years)) |>
    dplyr::mutate(
      module_name = "Recruitment",
      module_type = "GammaLength",
      label = "log_r",
      timing = years,
      value = log_mean_recruitment + gmacs_values[["recruitment_deviations"]],
      estimation_type = "fixed_effects"
    ),
  FIMS:::setup_default_parameters_template(n_parameters = length(years)) |>
    dplyr::mutate(
      module_name = "Population",
      label = "logit_proportion_female",
      timing = years,
      value = -gmacs_values[["logit_recruitment_proportion"]],
      estimation_type = "fixed_effects"
    )
) |>
  FIMS::add_process(
    log_r ~ 1 + ar1(1 | year),
    module_name = "Recruitment",
    estimation_type = "fixed_effects",
    sd = list(
      value = exp(gmacs_fixed_values[["log_recruitment_sd"]]),
      estimation_type = "constant"
    ),
    rho = list(
      value = gmacs_fixed_values[["recruitment_rho"]],
      estimation_type = "constant"
    )
  ) |>
  FIMS::add_process(
    logit_proportion_female ~ 1 + (1 | year),
    module_name = "Population",
    estimation_type = "fixed_effects",
    sd = list(value = gmacs_sex_ratio_sd, estimation_type = "constant")
  ) |>
  dplyr::mutate(
    value = dplyr::case_when(
      .data[["label"]] == "expected_mean" &
        .data[["target_label"]] %in% "log_r" ~ log_mean_recruitment,
      .data[["label"]] == "expected_mean" &
        .data[["target_label"]] %in% "logit_proportion_female" ~ 0,
      .default = .data[["value"]]
    ),
    estimation_type = dplyr::if_else(
      .data[["label"]] == "expected_mean" &
        .data[["target_label"]] %in% "logit_proportion_female",
      "constant", .data[["estimation_type"]]
    )
  )

# GMACS writes the mean molt increment as alpha - beta * premolt length, and
# FIMS as alpha + beta * premolt length. Each sex has its own growth.
growth_rows <- purrr::map(sexes, function(sex) {
  FIMS::setup_default_Growth(frame, "LinearGammaIncrement") |>
    dplyr::mutate(
      value = c(
        gmacs_value("growth_alpha", sex),
        -gmacs_value("growth_beta", sex),
        if (sex == "male") {
          gmacs_fixed_values[["growth_scale"]]
        } else {
          gmacs_fixed_values[["growth_scale_female"]]
        }
      ),
      sex = sex
    )
}) |>
  dplyr::bind_rows()

# M by sex. Mature M has its own value in 2018 and in 2019 (map_group). The
# immature M offset is log(immature M / first-year mature M), and it is
# estimated, with its own value in each year that has an estimated GMACS
# block. A block GMACS holds at 0 keeps the base value.
m_phase <- model_data[["m_parameters"]][["phase"]]
block_years <- c(2018, 2019, 2020)
by_year_with_blocks <- function(base, blocks, block_estimated) {
  values <- rep(base, length(years))
  group <- rep(1L, length(years))
  for (block in seq_along(block_years)) {
    if (block_estimated[block]) {
      in_block <- years == block_years[block]
      values[in_block] <- values[in_block] + blocks[block]
      group[in_block] <- block + 1L
    }
  }
  list(value = values, map_group = group)
}
population_rows <- purrr::map(seq_along(sexes), function(sex_index) {
  sex <- sexes[sex_index]
  m_parameter_rows <- model_data[["m_parameter_rows"]]
  mature_rows <- m_parameter_rows[[gmacs_group_index(sex_index, 1)]]
  immature_rows <- m_parameter_rows[[gmacs_group_index(sex_index, 2)]]
  log_m <- by_year_with_blocks(
    log(gmacs_value("m_mature", sex)), gmacs_value("m_mature_block", sex),
    m_phase[mature_rows[-1]] > 0
  )
  offset <- by_year_with_blocks(
    gmacs_value("m_immature_offset", sex),
    gmacs_value("m_immature_block", sex),
    m_phase[immature_rows[-1]] > 0
  )
  initial_numbers <- function(maturity) {
    log_n <- gmacs_value(paste0("log_initial_numbers_", maturity), sex)
    group <- gmacs_group_index(sex_index, match(maturity, maturities))
    estimated <- model_data[["initial_numbers_estimated"]][[group]]
    FIMS:::setup_default_parameters_template(n_parameters = n_lengths) |>
      dplyr::mutate(
        module_name = "Population",
        label = paste0("log_init_nal_", maturity),
        length = lower_edges,
        value = log_n + log_number_scale,
        estimation_type = dplyr::if_else(estimated, "fixed_effects", "constant")
      )
  }
  dplyr::bind_rows(
    FIMS:::setup_default_parameters_template(n_parameters = length(years)) |>
      dplyr::mutate(
        module_name = "Population",
        label = "log_M",
        timing = years,
        value = log_m[["value"]],
        estimation_type = "fixed_effects",
        map_group = log_m[["map_group"]]
      ),
    FIMS:::setup_default_parameters_template(n_parameters = length(years)) |>
      dplyr::mutate(
        module_name = "Population",
        label = "log_M_immature_offset",
        timing = years,
        value = offset[["value"]],
        estimation_type = "fixed_effects",
        map_group = offset[["map_group"]]
      ),
    initial_numbers("immature"),
    initial_numbers("mature"),
    # Spawning biomass is mature male biomass (GMACS lambda = 1).
    FIMS:::setup_default_parameters_template() |>
      dplyr::mutate(
        module_name = "Population",
        label = "spawning_biomass_weight",
        value = if (sex == "male") 1 else 0,
        estimation_type = "constant"
      )
  ) |>
    dplyr::mutate(sex = sex)
}) |>
  dplyr::bind_rows()

# GMACS smoothness penalties with weight w are random walks by length with
# sd = 1 / sqrt(w), and its normal priors are on the natural scale.
penalty_weights <- model_data[["penalty_emphasis"]]
selectivity_sd <- 1 / sqrt(penalty_weights[["free_selectivity"]])
initial_numbers_sd <- 1 / sqrt(penalty_weights[["initial_numbers_at_length"]])
selectivity_parameters <- model_data[["selectivity_parameters"]]
prior_retention <- selectivity_parameters[
  gmacs_selectivity_rows(layout, "retention", 1, 1)[1],
]

parameters_snow_crab_two_sex <- dplyr::bind_rows(
  selectivity_rows, retention_rows, fleet_rows, recruitment_rows,
  growth_rows, population_rows
)
for (sex_index in seq_along(sexes)) {
  sex <- sexes[sex_index]
  for (fleet_number in 3:4) {
    fleet <- gmacs_data[["fleet_names"]][fleet_number]
    prior <- selectivity_parameters[
      gmacs_selectivity_rows(layout, "selectivity", sex_index, fleet_number),
    ]
    parameters_snow_crab_two_sex <- parameters_snow_crab_two_sex |>
      FIMS::add_process(
        logit_sel_at_length ~ rw(1 | length),
        module_name = "Selectivity", fleet = fleet, sex = sex,
        estimation_type = "fixed_effects",
        sd = list(value = selectivity_sd, estimation_type = "constant")
      ) |>
      FIMS::add_priors(
        logit_sel_at_length ~ normal(
          mean = prior[["prior_1"]], sd = prior[["prior_2"]]
        ),
        module_name = "Selectivity", fleet = fleet, sex = sex,
        transform = "inv_logit"
      )
  }
  for (maturity in maturities) {
    parameters_snow_crab_two_sex <- parameters_snow_crab_two_sex |>
      FIMS::add_process(
        stats::as.formula(
          paste0("log_init_nal_", maturity, " ~ rw(1 | length)")
        ),
        module_name = "Population", sex = sex,
        estimation_type = "fixed_effects",
        sd = list(value = initial_numbers_sd, estimation_type = "constant")
      )
  }
  prior_m <- model_data[["m_parameters"]][
    model_data[["m_parameter_rows"]][[gmacs_group_index(sex_index, 1)]][1],
  ]
  parameters_snow_crab_two_sex <- parameters_snow_crab_two_sex |>
    FIMS::add_priors(
      log_M ~ normal(
        mean = dplyr::if_else(year == years[1], prior_m[["prior_1"]], NA_real_),
        sd = dplyr::if_else(year == years[1], prior_m[["prior_2"]], NA_real_)
      ),
      module_name = "Population", sex = sex,
      transform = "exp"
    )
}
parameters_snow_crab_two_sex <- parameters_snow_crab_two_sex |>
  FIMS::add_priors(
    inflection_point ~ normal(
      mean = prior_retention[["prior_1"]],
      sd = prior_retention[["prior_2"]]
    ),
    module_name = "Retention",
    fleet = "Pot_Fishery",
    sex = "male"
  )

if (saved_data_changed(
  parameters_snow_crab_two_sex, "parameters_snow_crab_two_sex"
)) {
  usethis::use_data(parameters_snow_crab_two_sex, overwrite = TRUE)
}

# Reference values ---------------------------------------------------------

fims_form <- gmacs_options(
  index_constant = TRUE,
  index_additional_cv = FALSE,
  recruitment_bias_correction = FALSE,
  uniform_priors = FALSE,
  normalize_logistic = FALSE,
  gmacs_catch_compositions = FALSE,
  mean_f_deviation_penalty = FALSE,
  recruitment_first_difference = FALSE,
  smoothing_scale = "logit",
  sex_ratio_penalty = FALSE,
  sex_ratio_sum_to_zero = FALSE,
  smooth_fixed_values = FALSE
)
fims_form_at_gmacs_par <- gmacs_objective(
  gmacs_values, model_data, gmacs_fixed_values, fims_form
)
# FIMS has 1 log F per year, so log mean F is fixed at its GMACS value and
# the deviations carry log F, as in data_snow_crab.R. The female F offset is
# fixed for the same reason: the female asymptote by year carries it.
fims_form_fit <- fit_gmacs(
  gmacs_values, model_data, gmacs_fixed_values, fims_form,
  extra_map = list(
    log_mean_f = factor(c(NA, NA)),
    log_f_offset_female = factor(c(NA, NA))
  )
)
if (fims_form_fit[["max_gradient"]] > 1e-5) {
  cli::cli_abort(c(
    "x" = "The refit of the FIMS form did not converge.",
    "i" = "Its largest gradient is {.val {fims_form_fit[['max_gradient']]}}.",
    "i" = "It must be below 1e-5."
  ))
}

# Objective, spawning biomass (mature male biomass, metric tons), recruitment
# of both sexes and by sex (crabs), and expected catch and survey biomass by
# sex (metric tons) for 1 model case.
reference_values <- function(model, objective, quantities) {
  catch_values <- purrr::map2(
    model_data[["catch"]], quantities[["catch_expected"]],
    function(rows, predicted) {
      catch_type <- switch(as.character(unique(rows[["type"]])),
        "0" = "catch",
        "1" = "catch_retained",
        "2" = "catch_discarded"
      )
      tibble::tibble(
        label = paste0(catch_type, "_expected"),
        fleet = gmacs_data[["fleet_names"]][rows[["fleet"]]],
        sex = gmacs_sex_name(rows[["sex"]]),
        year = rows[["year"]],
        value = predicted * 1000
      )
    }
  )
  recruits_by_sex <- purrr::map2(
    quantities[["recruits_by_sex"]], sexes,
    function(recruits, sex) {
      tibble::tibble(
        label = "expected_recruitment", sex = sex, year = years,
        value = recruits * 1000
      )
    }
  )
  dplyr::bind_rows(
    tibble::tibble(
      label = c(
        "objective", rep("spawning_biomass", length(years)),
        rep("expected_recruitment", length(years))
      ),
      year = c(NA_real_, years, years),
      value = c(
        objective, quantities[["mature_male_biomass"]] * 1000,
        Reduce(`+`, quantities[["recruits_by_sex"]]) * 1000
      )
    ),
    recruits_by_sex,
    catch_values,
    tibble::tibble(
      label = "index_expected",
      fleet = gmacs_data[["fleet_names"]][index[["fleet"]]],
      sex = gmacs_sex_name(index[["sex"]]),
      year = index[["year"]],
      value = quantities[["index_expected"]] * 1000
    )
  ) |>
    dplyr::mutate(model = model, .before = 1)
}
data_snow_crab_two_sex_results <- dplyr::bind_rows(
  reference_values("gmacs", gmacs_fit[["total"]], gmacs_fit[["quantities"]]),
  reference_values(
    "gmacs_par", fims_form_at_gmacs_par[["total"]],
    fims_form_at_gmacs_par[["quantities"]]
  ),
  reference_values(
    "fit", fims_form_fit[["objective"]],
    fims_form_fit[["report"]][["quantities"]]
  )
)

if (saved_data_changed(
  data_snow_crab_two_sex_results, "data_snow_crab_two_sex_results"
)) {
  usethis::use_data(data_snow_crab_two_sex_results, overwrite = TRUE)
}
