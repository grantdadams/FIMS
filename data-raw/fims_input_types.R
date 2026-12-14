fims_input_types <- c(
  "age_comp",
  "age_to_length_conversion",
  "ageing_error",
  "index",
  "catch",
  "catch_discarded",
  "catch_retained",
  "growth_increment",
  "postmolt_size",
  "length_bin",
  "size_bin",
  "length_comp",
  "size_comp",
  "terminal_molt_probability_at_length",
  "terminal_molt_probability_at_size",
  "weight_at_age",
  "weight_at_length",
  "weight_at_size"
)

usethis::use_data(fims_input_types, overwrite = TRUE)
save(fims_input_types, file = file.path("data-raw", "fims_input_types.rda"))
on.exit(rm(fims_input_types), add = TRUE)
