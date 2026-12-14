# `size_specific_selectivity()` returns correct error messages

    Code
      FIMS:::size_specific_selectivity(1:4, c(0, 1))
    Condition
      Error in `FIMS:::size_specific_selectivity()`:
      x Size-specific selectivity has 2 values of `logit_sel_at_size`.
      i It needs 1 value per size bin (4), or 1 for all size bins.
      i Count the values with `dplyr::count(parameters, fleet, label, timing)`.

