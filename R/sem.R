# The structural equation model (SEM): covariates and process deviations as
# 1 Gaussian Markov random field (GMRF)
#
# add_sem() writes 1 row per path into the parameter tibble (module_name
# "SEM", the path's name as the label, and its `from` and `to` nodes and
# `lag`) and moves each process it names into the SEM. A node is a
# covariate (add_covariate()) or a process by year (add_process()). The
# values of the nodes in every year are x, and the paths are P, with the
# effect of x_j on x_i in P[i, j]. With node SDs D,
#   x = P x + e, e ~ Normal(0, D^2),
# so x has the precision Q = t(I - P) D^-2 (I - P), which is sparse and is
# defined even when same-year paths form a cycle, as long as I - P is
# invertible, as in the dsem package (gmrf_parameterization "full").
#
# initialize_fims() reads the rows into 1 density (sem_density_spec(),
# resolve_sem_density()), whose nll_components label is "sem", and
# sem_log_density() scores it with RTMB::dgmrf().

#' Add paths to the structural equation model
#'
#' The structural equation model (SEM) links covariates ([add_covariate()])
#' and processes by year ([add_process()]). Each covariate or process is a
#' node, and each path is a linear effect of 1 node on another in the same
#' year (lag 0) or a later year. Together they form 1 multivariate normal
#' density, a Gaussian Markov random field (GMRF). It scores every node's
#' values in every year together, so a missing covariate year is estimated
#' from the other nodes.
#'
#' The density is that of \eqn{x = P x + e}, with
#' \eqn{e \sim N(0, D^2)}. Here \eqn{x} holds each node's values minus its
#' mean, or minus its first year's value for a random walk. \eqn{P} holds the
#' path coefficients, and the diagonal of \eqn{D} holds each node's SD. So
#' \eqn{x} has the precision
#' \deqn{Q = (I - P)^T D^{-2} (I - P).}
#'
#' Each path is a row of the parameter tibble with `module_name` "SEM", its
#' name as the `label`, and `from`, `to` and `lag` columns. So
#' [add_priors()] puts a prior on a path with `module_name = "SEM"`.
#'
#' Paths are written as in the dsem package, 1 per line:
#' `from -> to, lag, name`. Unlike dsem, a path has only `->`. There are no
#' `<->` lines, as a node's SD is its `log_sd` row.
#' - `from` and `to` are nodes. A covariate is its name, such as `SST`. A
#'   process by year is its label, such as `log_devs` for recruitment
#'   deviations, with its fleet or transition in brackets when it has 1,
#'   such as `log_q[survey1]`.
#' - `lag` is a whole number of years, 0 or more. With lag k, `from` in year
#'   t - k affects `to` in year t. So
#'   `SST -> log_devs, 1, SST_to_recruitment` is the effect of SST in year
#'   t - 1 on the recruitment deviation in year t. Year t is the deviation's
#'   year in [get_estimates()], the year the recruits enter the model.
#' - `name` is the path coefficient's label in the parameter tibble. It
#'   starts with a letter and has only letters, numbers and `_`. The
#'   coefficient starts at 0 and is estimated. A 4th field is its starting
#'   value. With `NA` as the name, the path is fixed at its starting value,
#'   such as `SST -> log_devs, 0, NA, 0.5`. `logit_rho` is reserved for the
#'   path of an AR1 covariate ([add_covariate()]).
#' - A coefficient is the change in `to` for a change of 1 in `from`, on the
#'   scales in [get_estimates()].
#' - A line with only a node puts the node in the SEM with no path.
#' - Lines can be in 1 string or in several calls. Text after `#` is a
#'   comment.
#'
#' Rules:
#' 1. A node is a covariate from [add_covariate()] or a process with a
#'    random term by year, such as `log_devs` from
#'    [setup_default_parameters()] or `log_q` after
#'    `add_process(log_q ~ 1 + (1 | year), ...)`. Add each before
#'    `add_sem()` names it. A process by age and year, or by level and
#'    year, is not a node.
#' 2. A process in the SEM takes its variance only from the SEM. Its own
#'    density is not added, and its mean and SD are the node's mean and SD.
#'    A random walk process becomes a path from the node to itself with a
#'    lag of 1, named after the node and `_rho`, such as `log_q_survey1_rho`,
#'    and fixed at 1.
#' 3. An AR1 process is not a node, because its rho has bounds and its first
#'    year has the stationary SD. Give the process `(1 | year)` instead, and
#'    write the path from the node to itself, such as
#'    `log_q[survey1] -> log_q[survey1], 1, rho_q`. A path written here has
#'    no bounds, unlike the `logit_rho` path of an AR1 covariate.
#' 4. Every year of a node, except a random walk's first, has the node's SD
#'    given its parents, as in dsem. So an AR1 covariate's first year does
#'    not get the stationary SD.
#' 5. A path from a random walk passes on its value minus its first year's
#'    value. A path into a random walk acts on its step, its value minus its
#'    value the year before, and has no effect in its first year. A path has
#'    no effect in year t when `from` has no value in year t - k, such as
#'    before its first year.
#' 6. Each combination of `from`, `to` and `lag` is given once, and each
#'    name is used once.
#'
#' Use [get_sem()] to print the paths.
#'
#' @param parameters The parameter tibble.
#' @param model The paths, as text with 1 path per line.
#' @return The parameter tibble with the path rows added and the processes
#'   the paths name moved into the SEM.
#' @seealso [add_covariate()], [get_sem()]
#' @keywords setup_default_parameters
#' @export
#' @examples
#' \dontrun{
#' # data_big, years 1 to 30, with 2 covariates
#' years <- 1:30
#' data <- data_big |>
#'   dplyr::bind_rows(tibble::tibble(
#'     type = "covariate", fleet = rep(c("SST", "NGAO"), each = 30),
#'     timing = rep(years, 2), observed = c(10 + sin(years / 3), cos(years / 2)),
#'     unit = "index"
#'   )) |>
#'   FIMSFrame()
#' parameters <- setup_default_parameters(data) |>
#'   add_covariate(NGAO ~ ar1(1 | year)) |>
#'   add_covariate(SST ~ (1 | year)) |>
#'   add_sem("
#'     NGAO -> SST, 0, NGAO_to_SST
#'     SST -> log_devs, 1, SST_to_recruitment
#'   ")
#' get_sem(parameters)
#' }
add_sem <- function(parameters, model) {
  parameters <- add_sem_columns(add_process_columns(parameters))
  lines <- parse_sem_text(model)
  for (node in unique(c(lines[["from"]], stats::na.omit(lines[["to"]])))) {
    parameters <- join_sem_node(parameters, node)
  }
  paths <- dplyr::filter(lines, !is.na(.data[["to"]]))
  is_fixed <- is.na(paths[["name"]])
  path_rows <- sem_path_rows(
    paths[["from"]], paths[["to"]], paths[["lag"]],
    dplyr::coalesce(
      paths[["name"]],
      sem_path_label(paths[["from"]], paths[["to"]], paths[["lag"]])
    ),
    dplyr::coalesce(paths[["start"]], 0),
    dplyr::if_else(is_fixed, "constant", "fixed_effects")
  )
  check_sem_paths(parameters, path_rows)
  dplyr::bind_rows(parameters, path_rows)
}

#' Print the structural equation model as path text
#'
#' Prints each path in the text form of [add_sem()], `from -> to, lag, name`,
#' in the order of the parameter tibble, with a path fixed at a value as
#' `from -> to, lag, NA, value`. Each node with no path follows on a line of
#' its own. The text includes the paths from a node to itself that
#' [add_covariate()] and [add_sem()] write for AR1 covariates and random
#' walks. [add_sem()] refuses those on a tibble that already has them, so
#' remove their lines before reading the text back. An AR1 covariate's path
#' is named `<name>_logit_rho`, its label in [get_estimates()]. When it is
#' fixed, its value is printed as rho, not on the logit scale.
#'
#' @param x A parameter tibble, or the output of [initialize_fims()].
#' @return The path text, invisibly.
#' @seealso [add_sem()]
#' @keywords fit_fims
#' @export
#' @examples
#' \dontrun{
#' parameters <- setup_default_parameters(FIMSFrame(data_big)) |>
#'   add_sem("log_devs")
#' get_sem(parameters)
#' }
get_sem <- function(x) {
  parameters <- if (tibble::is_tibble(x)) {
    x
  } else if (utils::hasName(x, "tibble")) {
    x[["tibble"]]
  }
  if (is.null(parameters)) {
    cli::cli_abort(c(
      "x" = "{.arg x} is {.cls {class(x)}}.",
      "i" = "Give the parameter tibble or the output of
      {.fn initialize_fims}."
    ))
  }
  parameters <- add_sem_columns(add_process_columns(parameters))
  paths <- dplyr::filter(parameters, is_sem_path(parameters))
  # An AR1 covariate's path is its logit_rho row. Its name is the one in
  # get_estimates(), and a fixed value is printed as rho, the value in P.
  is_logit_rho <- paths[["label"]] %in% "logit_rho"
  paths[["value"]][is_logit_rho] <- inv_logit(
    -1, 1, paths[["value"]][is_logit_rho]
  )
  path_text <- dplyr::if_else(
    paths[["estimation_type"]] %in% "constant",
    paste0(
      paths[["from"]], " -> ", paths[["to"]], ", ", paths[["lag"]], ", NA, ",
      paths[["value"]]
    ),
    paste0(
      paths[["from"]], " -> ", paths[["to"]], ", ", paths[["lag"]], ", ",
      flat_label(paths)
    )
  )
  nodes <- sem_node_table(parameters)
  lone_nodes <- setdiff(
    nodes[["node"]][nodes[["in_sem"]]], c(paths[["from"]], paths[["to"]])
  )
  text <- paste(c(path_text, lone_nodes), collapse = "\n")
  cat(text, "\n", sep = "")
  invisible(text)
}

# Path text -------------------------------------------------------------------

#' Split path text into lines and fields
#'
#' @param model The path text.
#' @return A tibble with 1 row per line: `from`, `to`, `lag`, `name` and
#'   `start`. A line with only a node has `to` NA.
#' @noRd
parse_sem_text <- function(model) {
  if (!is.character(model) || anyNA(model)) {
    cli::cli_abort(c(
      "x" = "{.arg model} is not text, or has an {.val NA}.",
      "i" = "Give the paths as text, 1 per line:
      {.code \"SST -> log_devs, 1, SST_to_recruitment\"}."
    ))
  }
  lines <- unlist(strsplit(model, "\n", fixed = TRUE))
  lines <- trimws(sub("#.*$", "", lines))
  lines <- lines[lines != ""]
  if (length(lines) == 0) {
    cli::cli_abort(c(
      "x" = "{.arg model} has no paths or nodes.",
      "i" = "Write 1 path per line: {.code from -> to, lag, name}."
    ))
  }
  dplyr::bind_rows(lapply(lines, parse_sem_line))
}

#' Read 1 line of path text
#' @noRd
parse_sem_line <- function(line) {
  fields <- trimws(strsplit(line, ",", fixed = TRUE)[[1]])
  if (length(fields) == 1 && !grepl("->|<-", fields)) {
    return(tibble::tibble(
      from = fields, to = NA_character_, lag = NA_real_,
      name = NA_character_, start = NA_real_
    ))
  }
  arrow <- trimws(strsplit(fields[1], "->", fixed = TRUE)[[1]])
  if (grepl("<", fields[1]) || length(arrow) != 2 ||
    !length(fields) %in% c(3, 4) || any(arrow == "")) {
    cli::cli_abort(c(
      "x" = "The SEM line {.val {line}} is not understood.",
      "i" = "Write 1 path per line as {.code from -> to, lag, name}, with an
      optional starting value after the name. A path has 1 arrow,
      {.code ->}.",
      "i" = "A {.code <->} variance line, as in dsem, is not used. A node's
      SD is its {.val log_sd} row."
    ))
  }
  lag <- suppressWarnings(as.numeric(fields[2]))
  if (is.na(lag) || lag < 0 || lag != round(lag)) {
    cli::cli_abort(c(
      "x" = "The lag of {.val {line}} is {.val {fields[2]}}.",
      "i" = "A lag is a whole number of years, 0 or more: the effect of
      {.val {arrow[1]}} in year t - lag on {.val {arrow[2]}} in year t."
    ))
  }
  if (lag == 0 && arrow[1] == arrow[2]) {
    cli::cli_abort(c(
      "x" = "The path {.val {line}} goes from a node to itself in the same
      year.",
      "i" = "Give the path a lag of 1 or more."
    ))
  }
  name <- if (fields[3] == "NA") NA_character_ else fields[3]
  start <- if (length(fields) == 4 && fields[4] != "NA") {
    suppressWarnings(as.numeric(fields[4]))
  } else {
    NA_real_
  }
  if (length(fields) == 4 && fields[4] != "NA" && !is.finite(start)) {
    cli::cli_abort(c(
      "x" = "The starting value of {.val {line}} is {.val {fields[4]}}.",
      "i" = "Give a number as the 4th field, the path's starting value."
    ))
  }
  if (is.na(name) && is.na(start)) {
    cli::cli_abort(c(
      "x" = "The path {.val {line}} has no name and no value.",
      "i" = "Give a fixed path a value as its 4th field, such as
      {.code SST -> log_devs, 0, NA, 0.5}."
    ))
  }
  if (!is.na(name) && !grepl("^[A-Za-z][A-Za-z0-9_]*$", name)) {
    cli::cli_abort(c(
      "x" = "The path name {.val {name}} is not valid.",
      "i" = "A path name is a label in the parameter tibble. It starts with a
      letter and has only letters, numbers and {.val _}."
    ))
  }
  # The SEM reads a path labeled logit_rho on the logit scale, as an AR1
  # covariate's rho.
  if (name %in% "logit_rho") {
    cli::cli_abort(c(
      "x" = "The path name {.val logit_rho} is a name FIMS reserves.",
      "i" = "It labels an AR1 covariate's path to itself, which is estimated
      on the logit scale. Give the path another name."
    ))
  }
  tibble::tibble(
    from = arrow[1], to = arrow[2], lag = lag, name = name, start = start
  )
}

#' Stop for a path that is given twice or a name that is used twice
#'
#' @param parameters The parameter tibble, with the SEM rows so far.
#' @param path_rows The new path rows.
#' @noRd
check_sem_paths <- function(parameters, path_rows) {
  existing <- dplyr::filter(parameters, is_sem_path(parameters))
  key <- function(rows) paste(rows[["from"]], rows[["to"]], rows[["lag"]])
  new_keys <- key(path_rows)
  repeated <- new_keys %in% key(existing) | duplicated(new_keys)
  if (any(repeated)) {
    repeated_paths <- paste0(
      path_rows[["from"]][repeated], " -> ", path_rows[["to"]][repeated],
      ", ", path_rows[["lag"]][repeated]
    )
    cli::cli_abort(c(
      "x" = "The path{?s} {.val {repeated_paths}} {?is/are} given twice or
      already in the SEM.",
      "i" = "Give each combination of from, to and lag once. An AR1 covariate
      or a random walk in the SEM already has a path to itself with a lag of
      1.",
      "i" = "Print the paths with {.fn get_sem}."
    ))
  }
  # An AR1 covariate's path is named by its flat label, such as
  # SST_logit_rho. A new path has no target_label, so its label is its name.
  reused <- path_rows[["label"]] %in% flat_label(existing) |
    duplicated(path_rows[["label"]])
  if (any(reused)) {
    cli::cli_abort(c(
      "x" = "The path name{?s} {.val {path_rows[['label']][reused]}} {?is/are}
      already used.",
      "i" = "Give each path its own name, its label in the parameter tibble.",
      "i" = "Print the paths with {.fn get_sem}."
    ))
  }
  invisible(TRUE)
}

#' Path rows for the parameter tibble
#' @noRd
sem_path_rows <- function(from, to, lag, label, value, estimation_type) {
  tibble::tibble(
    module_name = "SEM", label = label, from = from, to = to,
    lag = as.numeric(lag), value = value, estimation_type = estimation_type,
    distribution_type = "sem"
  )
}

#' Which rows are SEM paths
#'
#' A prior on a path is in the SEM module too, with the path's from, to and
#' lag, but its distribution_type is "prior".
#' @noRd
is_sem_path <- function(parameters) {
  parameters[["module_name"]] %in% "SEM" &
    parameters[["distribution_type"]] %in% "sem"
}

#' The label of a path with no name, from its nodes and lag
#'
#' Brackets are not allowed in a label, so `log_q[survey1]` is written
#' `log_q_survey1`.
#' @noRd
sem_path_label <- function(from, to, lag) {
  paste0(sem_label_part(from), "_to_", sem_label_part(to), "_lag", lag)
}

#' A node's name with its brackets written as `_`
#' @noRd
sem_label_part <- function(node) {
  sub("_$", "", gsub("[][]", "_", node))
}

#' Add the from, to and lag columns of the path rows, when the tibble does
#' not have them
#' @noRd
add_sem_columns <- function(parameters) {
  defaults <- list(
    from = NA_character_, to = NA_character_, lag = NA_real_
  )
  for (column in names(defaults)) {
    if (!column %in% names(parameters)) {
      parameters[[column]] <- defaults[[column]]
    }
  }
  parameters
}

# Nodes -----------------------------------------------------------------------

#' A node's name: its label, with its fleet or transition in brackets
#' @noRd
sem_node_name <- function(label, owner) {
  dplyr::if_else(is.na(owner), label, paste0(label, "[", owner, "]"))
}

#' Every covariate and process in the tibble, as a possible node
#'
#' @param parameters The parameter tibble, with the process columns.
#' @return A tibble with 1 row per node: its `node` name, `module_name`,
#'   `owner` and `label`, whether it is already `in_sem`, whether it has 1
#'   value per year (`is_by_year`), and its `structure` ("iid", "ar1" or
#'   "rw").
#' @noRd
sem_node_table <- function(parameters) {
  is_value <- parameters[["distribution_type"]] %in% c("process", "sem") &
    !parameters[["label"]] %in% c("expected_mean", "log_sd", "logit_rho") &
    !parameters[["module_name"]] %in% "SEM"
  # A process shared across rows scores its deviation rows, which name the
  # target in target_label.
  label <- dplyr::if_else(
    parameters[["label"]] == "deviation", parameters[["target_label"]],
    parameters[["label"]]
  )
  owner <- parameter_owner(parameters)
  tibble::tibble(
    node = sem_node_name(label, owner), module_name = parameters[["module_name"]],
    owner = owner, label = label,
    distribution_type = parameters[["distribution_type"]],
    timing = parameters[["timing"]],
    re_structure = parameters[["re_structure"]]
  )[is_value, ] |>
    dplyr::summarize(
      in_sem = all(.data[["distribution_type"]] == "sem"),
      is_by_year = !anyNA(.data[["timing"]]) &&
        !anyDuplicated(.data[["timing"]]),
      structure = dplyr::coalesce(
        dplyr::first(stats::na.omit(.data[["re_structure"]])), "iid"
      ),
      .by = c("node", "module_name", "owner", "label")
    )
}

#' Put 1 node in the SEM
#'
#' A covariate is in the SEM from add_covariate(). A process's rows move
#' from its own density to the SEM (distribution_type "sem"), and a random
#' walk gets its path from the node to itself, fixed at 1.
#'
#' @param parameters The parameter tibble.
#' @param node The node's name.
#' @return The parameter tibble.
#' @noRd
join_sem_node <- function(parameters, node) {
  nodes <- sem_node_table(parameters)
  node_row <- nodes[nodes[["node"]] == node, ]
  if (nrow(node_row) == 0) {
    valid <- nodes[["node"]][nodes[["is_by_year"]]]
    valid_text <- if (length(valid) == 0) {
      "There are none yet."
    } else {
      cli::format_inline("They are {.val {valid}}.")
    }
    cli::cli_abort(c(
      "x" = "{.val {node}} is not a node of the model.",
      "i" = "A node is a covariate, by its name, or a process with a random
      term by year, by its label with its fleet or transition in brackets,
      such as {.val log_q[survey1]}. {valid_text}",
      "i" = "Give a process a random term by year with {.fn add_process}
      first, such as {.code add_process(log_q ~ 1 + (1 | year), ...)}."
    ))
  }
  if (nrow(node_row) > 1) {
    cli::cli_abort(c(
      "x" = "The node {.val {node}} is a process in more than 1 module:
      {.val {node_row[['module_name']]}}.",
      "i" = "A node's label, with its fleet or transition, names 1 process."
    ))
  }
  if (node_row[["in_sem"]]) {
    return(parameters)
  }
  if (!node_row[["is_by_year"]]) {
    cli::cli_abort(c(
      "x" = "The process on {.val {node}} does not have 1 value per year.",
      "i" = "A node has 1 value per year. A process by age and year, or by
      level and year, is not a node."
    ))
  }
  # An AR1 process's rho has bounds and its first year the stationary SD.
  # As a path, rho would have no bounds and the first year the node's SD,
  # so the user writes that model.
  if (!node_row[["structure"]] %in% c("iid", "rw")) {
    cli::cli_abort(c(
      "x" = "The process on {.val {node}} is {.val {node_row[['structure']]}},
      which cannot be a node of the SEM.",
      "i" = "In the SEM, the correlation of a process is a path from the
      node to itself, with no bounds, and the first year has the node's SD.",
      "i" = "Give the process {.code (1 | year)} in {.fn add_process}, then
      add the path, such as {.code {node} -> {node}, 1,
      {sem_label_part(node)}_rho}."
    ))
  }
  owner <- parameter_owner(parameters)
  in_module <- parameters[["module_name"]] == node_row[["module_name"]] &
    owner %in% node_row[["owner"]] &
    parameters[["distribution_type"]] %in% "process"
  is_value <- in_module & (
    (parameters[["label"]] == node_row[["label"]] &
      is.na(parameters[["target_label"]])) |
      (parameters[["label"]] == "deviation" &
        parameters[["target_label"]] %in% node_row[["label"]]))
  # A process's own rows name it in target_label, except the recruitment
  # log_sd from setup_default_parameters() (process_densities()).
  is_own <- in_module &
    parameters[["label"]] %in% c("expected_mean", "log_sd") &
    (parameters[["target_label"]] %in% node_row[["label"]] |
      (is.na(parameters[["target_label"]]) &
        parameters[["module_name"]] == "Recruitment" &
        node_row[["label"]] %in% names(recruitment_process_means)))
  parameters[["distribution_type"]][is_value | is_own] <- "sem"
  if (node_row[["structure"]] == "iid") {
    return(parameters)
  }
  path <- sem_path_rows(
    node, node, 1, paste0(sem_label_part(node), "_rho"), 1, "constant"
  )
  check_sem_paths(parameters, path)
  dplyr::bind_rows(parameters, path)
}

# The density -----------------------------------------------------------------

#' The density spec of the SEM
#'
#' Each node is the spec of a process from process_densities(), with the
#' rows whose distribution_type is "sem". Its values are cells of the GMRF,
#' 1 per year, except a random walk's first year: a random walk varies
#' around its first value, as in random_walk_process_lpdf(), so its cells
#' are its values in the later years minus the first. The template of
#' B = D^-1 (I - P) has an entry for each cell (the diagonal) and for each
#' path from a cell in year t - lag to a cell in year t.
#'
#' @param parameter_table The parameter table from initialize_parameters().
#' @return A list with the SEM's density spec, or an empty list when there
#'   is no SEM.
#' @noRd
sem_density_spec <- function(parameter_table) {
  if (!any(parameter_table[["distribution_type"]] %in% "sem")) {
    return(list())
  }
  structures <- unique(stats::na.omit(parameter_table[["re_structure"]][
    parameter_table[["distribution_type"]] %in% "sem"
  ]))
  if (!all(structures %in% c("iid", "rw"))) {
    cli::cli_abort(c(
      "x" = "Rows in the SEM have the {.var re_structure}
      {.val {setdiff(structures, c('iid', 'rw'))}}.",
      "i" = "Give each node of the SEM an iid ({.val iid} or {.code NA}) or
      random walk ({.val rw}) structure. Write an AR1 correlation as a path
      from the node to itself with {.fn add_sem}."
    ))
  }
  nodes <- process_densities(parameter_table, distribution_type = "sem")
  nodes <- lapply(nodes, function(node) {
    c(node, sem_node_cells(parameter_table, node))
  })
  node_names <- vapply(nodes, `[[`, character(1), "node")
  paths <- sem_paths(parameter_table, node_names)
  cells <- tibble::tibble(
    node = rep(seq_along(nodes), vapply(nodes, function(node) {
      length(node[["cell_years"]])
    }, integer(1))),
    year = unlist(lapply(nodes, `[[`, "cell_years"))
  )
  cell_key <- paste(cells[["node"]], cells[["year"]])
  row <- seq_len(nrow(cells))
  column <- row
  term <- rep(1L, nrow(cells))
  for (path in seq_len(nrow(paths))) {
    child <- which(cells[["node"]] == match(paths[["to"]][path], node_names))
    parent <- match(
      paste(
        match(paths[["from"]][path], node_names),
        cells[["year"]][child] - paths[["lag"]][path]
      ),
      cell_key
    )
    row <- c(row, child[!is.na(parent)])
    column <- c(column, parent[!is.na(parent)])
    term <- c(term, rep(path + 1L, sum(!is.na(parent))))
  }
  # Matrix stores the entries by column, not in the order they are written,
  # so each is numbered first to find its place.
  template <- Matrix::sparseMatrix(
    i = row, j = column, x = seq_along(row), dims = rep(nrow(cells), 2)
  )
  entry <- template@x
  template@x <- rep(1, length(entry))
  # A node's mean is a parameter, a population quantity or 0.
  expected_names <- Filter(is.character, lapply(nodes, `[[`, "expected"))
  list(list(
    distribution_type = "sem",
    nll_label = "sem",
    family = "sem",
    target = vapply(nodes, `[[`, character(1), "target"),
    positions = NULL,
    expected = unlist(expected_names),
    hyperparameters = list(
      log_sd = unname(unlist(lapply(nodes, function(node) {
        node[["hyperparameters"]][["log_sd"]]
      }))),
      path = paths[["name"]]
    ),
    # An AR1 covariate's path is estimated as logit_rho (add_covariate()).
    is_logit_rho = paths[["label"]] %in% "logit_rho",
    fleet = NA_character_,
    nodes = nodes,
    template = template,
    entry_term = term[entry],
    entry_row = row[entry]
  ))
}

#' A node's name and the years of its values and cells
#' @noRd
sem_node_cells <- function(parameter_table, node) {
  rows <- parameter_table[parameter_table[["name"]] == node[["target"]], ]
  label <- if (rows[["original_label"]][1] == "deviation") {
    rows[["target_label"]][1]
  } else {
    rows[["original_label"]][1]
  }
  name <- sem_node_name(label, parameter_owner(rows)[1])
  years <- rows[["timing"]]
  if (anyNA(years) || anyDuplicated(years) > 0 || any(!is.na(rows[["age"]]))) {
    cli::cli_abort(c(
      "x" = "The node {.val {name}} does not have 1 value per year.",
      "i" = "A node of the SEM has 1 row per year, with the year in
      {.var timing} and no age."
    ))
  }
  is_random_walk <- node[["family"]] == "rw"
  list(
    node = name,
    structure = if (is_random_walk) "rw" else "iid",
    cell_years = if (is_random_walk) years[-1] else years
  )
}

#' The SEM's paths, checked against its nodes
#'
#' The checks of add_sem() run again here, as the tibble can be edited by
#' hand, and 2 paths on the same pair of cells would be summed into 1
#' entry of the template with no message.
#'
#' @param parameter_table The parameter table.
#' @param node_names The names of the nodes.
#' @return A tibble with 1 row per path: its flat `name`, tibble `label`,
#'   `from`, `to` and `lag`.
#' @noRd
sem_paths <- function(parameter_table, node_names) {
  paths <- parameter_table |>
    dplyr::filter(is_sem_path(parameter_table)) |>
    dplyr::select(dplyr::all_of(c("name", "label", "from", "to", "lag")))
  unknown <- setdiff(c(paths[["from"]], paths[["to"]]), node_names)
  if (length(unknown) > 0) {
    cli::cli_abort(c(
      "x" = "{.val {unknown}} {?is/are} named by SEM paths but {?is not a
      node/are not nodes} of the SEM.",
      "i" = "The nodes are {.val {node_names}}. {.fn add_sem} adds the nodes
      that its paths name.",
      "i" = "Print the paths with {.fn get_sem}."
    ))
  }
  is_bad_lag <- is.na(paths[["lag"]]) | paths[["lag"]] < 0 |
    paths[["lag"]] != round(paths[["lag"]]) |
    (paths[["lag"]] == 0 & paths[["from"]] == paths[["to"]])
  if (any(is_bad_lag)) {
    cli::cli_abort(c(
      "x" = "The SEM path{?s} {.val {paths[['name']][is_bad_lag]}} {?has/have}
      a lag that is not valid.",
      "i" = "Give each path a lag of 0 or more, and a path from a node to
      itself a lag of 1 or more.",
      "i" = "Print the paths with {.fn get_sem}."
    ))
  }
  repeated <- duplicated(paste(paths[["from"]], paths[["to"]], paths[["lag"]]))
  if (any(repeated)) {
    cli::cli_abort(c(
      "x" = "The SEM path{?s} {.val {paths[['name']][repeated]}} {?repeats/repeat}
      the from, to and lag of another path.",
      "i" = "Give each combination of from, to and lag once.",
      "i" = "Print the paths with {.fn get_sem}."
    ))
  }
  paths
}

#' The SEM's density sources, looked up at setup
#'
#' Each node is resolved as a process density, and each path as a
#' parameter.
#'
#' @param spec The SEM's density spec, from sem_density_spec().
#' @inheritParams resolve_densities
#' @return The SEM's density for `model_data$densities`. Its `observed`,
#'   `expected` and `hyperparameters` list the sources of all nodes, so
#'   density_targets() and the checks of densities read it as any other.
#' @noRd
resolve_sem_density <- function(spec, name_table) {
  nodes <- lapply(spec[["nodes"]], function(node) {
    list(
      distribution_type = "sem",
      nll_label = node[["nll_label"]],
      family = node[["family"]],
      structure = node[["structure"]],
      observed = resolve_sources(node[["target"]], "target", node, name_table),
      expected = resolve_sources(
        node[["expected"]], "expected value", node, name_table
      ),
      hyperparameters = list(log_sd = resolve_sources(
        node[["hyperparameters"]][["log_sd"]], "log_sd", node, name_table
      ))
    )
  })
  paths <- resolve_sources(
    spec[["hyperparameters"]][["path"]], "path", spec, name_table
  )
  sources <- function(part) {
    unlist(lapply(nodes, `[[`, part), recursive = FALSE)
  }
  list(
    distribution_type = "sem",
    nll_label = spec[["nll_label"]],
    family = "sem",
    observed = sources("observed"),
    expected = sources("expected"),
    hyperparameters = list(
      log_sd = unlist(lapply(nodes, function(node) {
        node[["hyperparameters"]][["log_sd"]]
      }), recursive = FALSE),
      path = paths
    ),
    is_logit_rho = spec[["is_logit_rho"]],
    nodes = nodes,
    template = spec[["template"]],
    entry_term = spec[["entry_term"]],
    entry_row = spec[["entry_row"]]
  )
}

#' The log density of the SEM
#'
#' The cells z are each node's values minus its mean (a random walk's later
#' values minus its first), in node order. B = D^-1 (I - P) is the template
#' with each entry's term (1 on the diagonal, minus the path coefficient
#' elsewhere) divided by the SD of its row's cell, and Q = t(B) B. Building
#' Q from B keeps it symmetric and positive definite for any coefficients
#' that leave I - P invertible.
#'
#' @param density The SEM's density, from resolve_sem_density().
#' @inheritParams density_inputs
#' @return The log density, 1 value.
#' @noRd
sem_log_density <- function(density, parameters, model, model_data) {
  # RTMB: lets c(x, value) keep AD values that depend on parameters.
  "c" <- RTMB::ADoverload("c")
  cells <- list()
  log_sd <- list()
  for (node in density[["nodes"]]) {
    inputs <- density_inputs(node, parameters, model, model_data)
    values <- as.vector(inputs[["observed"]])
    node_log_sd <- inputs[["hyperparameters"]][["log_sd"]]
    if (node[["structure"]] == "rw") {
      # n years have n - 1 steps, so an SD by year would need a rule for
      # which year each step belongs to.
      if (length(node_log_sd) != 1) {
        cli::cli_abort(c(
          "x" = "The random walk {.val {node[['nll_label']]}} in the SEM has
          {.val {length(node_log_sd)}} SD values.",
          "i" = "A random walk has 1 SD for every step. Give 1 {.val log_sd}
          row with no {.var timing}.",
          "i" = "Count the rows with {.code dplyr::filter(parameters,
          label == \"log_sd\") |> dplyr::count(module_name, fleet,
          target_label)}."
        ))
      }
      deviation <- values[-1] - values[1]
    } else {
      deviation <- values - rep_len(as.vector(inputs[["expected"]]), length(values))
    }
    cells[[length(cells) + 1]] <- deviation
    log_sd[[length(log_sd) + 1]] <- rep_len(node_log_sd, length(deviation))
  }
  z <- do.call(c, cells)
  cell_sd <- exp(do.call(c, log_sd))
  coefficients <- Map(function(path, is_logit_rho) {
    coefficient <- density_source_value(
      path, density, parameters, model, model_data
    )
    # An AR1 covariate's rho is estimated as logit_rho, as in
    # ar1_process_lpdf(), so it stays between -1 and 1. The branch is on a
    # setup flag, not on an estimate.
    if (is_logit_rho) {
      coefficient <- inv_logit(-1, 1, coefficient)
    }
    -coefficient
  }, density[["hyperparameters"]][["path"]], density[["is_logit_rho"]])
  terms <- do.call(c, c(list(1), coefficients))
  B <- RTMB::AD(density[["template"]])
  B@x <- terms[density[["entry_term"]]] / cell_sd[density[["entry_row"]]]
  Q <- Matrix::t(B) %*% B
  RTMB::dgmrf(z, 0, Q, log = TRUE)
}
