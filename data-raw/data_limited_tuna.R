# South Atlantic albacore tuna catch and CPUE from Meyer and Millar (1999),
# for the surplus production model, and posterior medians from a Stan fit of
# the same model. The Stan fit needs rstan, which is not a FIMS dependency,
# so it is in data-raw/data_limited_tuna/stan_fit.R. The update-data
# workflow runs only the scripts at the top of data-raw, so it does not run
# Stan.

tuna <- data.frame(
  year = 1967:1989,
  # Catch in metric tons. Meyer and Millar (1999) give it in thousands of
  # metric tons.
  catch = 1000 * c(
    15.9, 25.7, 28.5, 23.7, 25.0, 33.3, 28.2, 19.7, 17.5, 19.3, 21.6, 23.1,
    22.5, 22.5, 23.6, 29.1, 14.4, 13.2, 28.4, 34.6, 37.5, 25.9, 25.3
  ),
  # CPUE in kg per 100 hooks
  index = c(
    61.89, 78.98, 55.59, 44.61, 56.89, 38.27, 33.84, 36.13, 41.95, 36.63,
    36.33, 38.82, 34.32, 37.64, 34.01, 32.16, 26.88, 36.61, 30.07, 30.75,
    23.36, 22.36, 21.91
  )
)

# Catch is known without error in the surplus production model, so it has no
# uncertainty.
data_limited_tuna <- rbind(
  data.frame(
    type = "catch",
    fleet = "fleet1",
    age = NA_real_,
    length = NA_real_,
    timing = tuna[["year"]],
    observed = tuna[["catch"]],
    unit = "mt",
    uncertainty = NA_character_
  ),
  data.frame(
    type = "index",
    fleet = "survey1",
    age = NA_real_,
    length = NA_real_,
    timing = tuna[["year"]],
    observed = tuna[["index"]],
    # FIMSFrame() accepts only "mt" or "number" for an index. Catchability
    # scales the index to biomass, so the unit does not change the fit.
    unit = "mt",
    uncertainty = "~ dlnorm(meanlog = log_index_expected, sdlog = 0.1)"
  )
)

usethis::use_data(data_limited_tuna, overwrite = TRUE)

# Posterior medians from data-raw/data_limited_tuna/stan_fit.R, written with
# 17 significant digits.
data_limited_tuna_results <- utils::read.csv(
  "data-raw/data_limited_tuna/stan_posterior_medians.csv"
)

usethis::use_data(data_limited_tuna_results, overwrite = TRUE)
