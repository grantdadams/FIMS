# Selectivity and retention modules
#
# Each function returns selectivity or retention at age or length, a value
# between 0 and 1, for 1 fleet. `age` or `length` is the value in years or
# length units (e.g., 1:12 or 27.5:132.5), not an index. Parameters are
# named as in the `label` column of the parameter tibble and are on the scale
# the label says (natural unless it starts with log_ or logit_). Selectivity
# is not rescaled to a maximum of 1, so a dome may peak below 1.
# The functions work on ordinary numbers, so they can be called and plotted at
# the console, and on RTMB AD values inside the model.

#' Logistic selectivity
#'
#' S(a) = asymptote / (1 + exp(-slope * (a - inflection_point)))
#'
#' The asymptote, from the FIMS discards design, lets the largest
#' individuals be less than fully selected or retained. It is estimated on
#' the logit scale, so it stays between 0 and 1.
#'
#' @param age Ages in years.
#' @param inflection_point Age at which selectivity is half the asymptote.
#' @param slope Steepness of the curve at the inflection point.
#' @param logit_asymptote Optional asymptote on the logit scale. `NULL`, the
#'   default, gives an asymptote of 1.
#' @noRd
logistic_selectivity <- function(
  age,
  inflection_point,
  slope,
  logit_asymptote = NULL
) {
  selectivity <- logistic(inflection_point, slope, age)
  if (is.null(logit_asymptote)) {
    return(selectivity)
  }
  inv_logit(0, 1, logit_asymptote) * selectivity
}

#' Constant selectivity
#'
#' The same proportion at every age or length, given on the natural scale,
#' such as a retention of 0 for a sex that is never kept. It is an input, not
#' estimated (check_initialize_inputs()).
#'
#' @param age Ages in years, or length bin midpoints.
#' @param proportion Proportion selected (or retained), between 0 and 1.
#' @noRd
constant_selectivity <- function(age, proportion) {
  # Adding 0 * age gives 1 value per age and keeps the AD class of
  # proportion.
  proportion + 0 * age
}

#' Double logistic (dome-shaped) selectivity
#'
#' An ascending logistic times a descending one:
#' S(a) = 1 / (1 + exp(-slope_asc (a - inflection_point_asc))) *
#'        1 / (1 + exp(slope_desc (a - inflection_point_desc)))
#'
#' @param age Ages in years.
#' @param inflection_point_asc,slope_asc Ascending limb.
#' @param inflection_point_desc,slope_desc Descending limb.
#' @noRd
double_logistic_selectivity <- function(
  age,
  inflection_point_asc,
  slope_asc,
  inflection_point_desc,
  slope_desc
) {
  ascending <- logistic(inflection_point_asc, slope_asc, age)
  descending <- logistic(inflection_point_desc, -slope_desc, age)
  ascending * descending
}

#' Age-specific selectivity
#'
#' 1 value per age, estimated on the logit scale: S(a) = 1 / (1 + exp(-x_a)).
#' 1 value can also be given for all ages.
#'
#' @param age Ages in years.
#' @param logit_sel_at_age Selectivity on the logit scale: 1 value per age,
#'   or 1 value for all ages.
#' @noRd
age_specific_selectivity <- function(age, logit_sel_at_age) {
  if (length(logit_sel_at_age) == 1) {
    logit_sel_at_age <- logit_sel_at_age[rep(1, length(age))]
  }
  if (length(logit_sel_at_age) != length(age)) {
    cli::cli_abort(c(
      "x" = "Age-specific selectivity has {.val {length(logit_sel_at_age)}}
      value{?s} of {.var logit_sel_at_age}.",
      "i" = "It needs 1 value per age ({.val {length(age)}}), or 1 for all
      ages.",
      "i" = "Count the values with {.code dplyr::count(parameters, fleet,
      label, timing)}."
    ))
  }
  inv_logit(0, 1, logit_sel_at_age)
}

#' Length-specific selectivity
#'
#' 1 value per length bin, estimated on the logit scale:
#' S(l) = 1 / (1 + exp(-x_l)). 1 value can also be given for all length bins.
#'
#' @param length Length-bin midpoints.
#' @param logit_sel_at_length Selectivity on the logit scale: 1 value per
#'   length bin, or 1 value for all length bins.
#' @noRd
length_specific_selectivity <- function(length, logit_sel_at_length) {
  if (length(logit_sel_at_length) == 1) {
    logit_sel_at_length <- logit_sel_at_length[rep(1, length(length))]
  }
  if (length(logit_sel_at_length) != length(length)) {
    cli::cli_abort(c(
      "x" = "Length-specific selectivity has {.val {length(logit_sel_at_length)}}
      value{?s} of {.var logit_sel_at_length}.",
      "i" = "It needs 1 value per length bin ({.val {length(length)}}), or 1 for
      all length bins.",
      "i" = "Count the values with {.code dplyr::count(parameters, fleet,
      label, timing)}."
    ))
  }
  inv_logit(0, 1, logit_sel_at_length)
}

#' Size-specific selectivity
#'
#' 1 value per size bin, estimated on the logit scale:
#' S(s) = 1 / (1 + exp(-x_s)). 1 value can also be given for all size bins.
#'
#' @param size Size-bin midpoints.
#' @param logit_sel_at_size Selectivity on the logit scale: 1 value per size
#'   bin, or 1 value for all size bins.
#' @noRd
size_specific_selectivity <- function(size, logit_sel_at_size) {
  if (length(logit_sel_at_size) == 1) {
    logit_sel_at_size <- logit_sel_at_size[rep(1, length(size))]
  }
  if (length(logit_sel_at_size) != length(size)) {
    cli::cli_abort(c(
      "x" = "Size-specific selectivity has {.val {length(logit_sel_at_size)}}
      value{?s} of {.var logit_sel_at_size}.",
      "i" = "It needs 1 value per size bin ({.val {length(size)}}), or 1 for
      all size bins.",
      "i" = "Count the values with {.code dplyr::count(parameters, fleet,
      label, timing)}."
    ))
  }
  inv_logit(0, 1, logit_sel_at_size)
}

# Module types, by the `module_type` in the parameter tibble. To add a type,
# write its function above and add 1 line here.
selectivity_functions <- list(
  Logistic = logistic_selectivity,
  DoubleLogistic = double_logistic_selectivity,
  AgeSpecific = age_specific_selectivity,
  LengthSpecific = length_specific_selectivity,
  SizeSpecific = size_specific_selectivity,
  Constant = constant_selectivity
)

# Retention uses the same curve family as selectivity.
retention_functions <- selectivity_functions
