# plan_io.R — read plan/decode.yaml into tidy data frames.
# Shared by all visualization and (later) validation / EVM routines.

suppressPackageStartupMessages({
  library(yaml)
})

# NULL-safe accessor
`%||%` <- function(x, default) if (is.null(x)) default else x

# Parse a YAML date field robustly (yaml may return Date or character).
as_date <- function(x) as.Date(as.character(x))

read_plan <- function(path = "project_management/plan/decode.yaml") {
  yaml::read_yaml(path)
}

# --- Phases (WBS level 1) ----------------------------------------------------
plan_phases <- function(p) {
  do.call(rbind, lapply(p$wbs, function(ph) data.frame(
    id     = ph$id,
    name   = ph$name,
    start  = as_date(ph$start),
    finish = as_date(ph$finish),
    stringsAsFactors = FALSE)))
}

# --- Work packages (WBS level 2) --------------------------------------------
plan_tasks <- function(p) {
  rows <- list()
  for (ph in p$wbs) for (wp in ph$work_packages) {
    rows[[length(rows) + 1]] <- data.frame(
      phase_id   = ph$id,
      phase_name = ph$name,
      id         = wp$id,
      name       = wp$name,
      start      = as_date(wp$start),
      finish     = as_date(wp$finish),
      lead       = wp$lead %||% NA_character_,
      weight     = wp$weight %||% 1,
      progress   = wp$progress %||% 0,
      stringsAsFactors = FALSE)
  }
  do.call(rbind, rows)
}

# --- Dependencies (precedence edges) ----------------------------------------
plan_deps <- function(p) {
  rows <- list()
  for (ph in p$wbs) for (wp in ph$work_packages) {
    if (!is.null(wp$dependencies)) for (d in wp$dependencies) {
      rows[[length(rows) + 1]] <- data.frame(
        from = d$pred,
        to   = wp$id,
        type = d$type %||% "FS",
        lag  = d$lag  %||% 0,
        stringsAsFactors = FALSE)
    }
  }
  if (length(rows)) do.call(rbind, rows)
  else data.frame(from = character(), to = character(),
                  type = character(), lag = numeric())
}

# --- Milestones --------------------------------------------------------------
plan_milestones <- function(p) {
  do.call(rbind, lapply(p$milestones, function(m) data.frame(
    id          = m$id,
    name        = m$name,
    date        = as_date(m$date),
    deliverable = isTRUE(m$deliverable),
    on          = m$wp %||% NA_character_,
    stringsAsFactors = FALSE)))
}

# --- Events (mobility etc.) --------------------------------------------------
plan_events <- function(p) {
  if (is.null(p$events)) return(NULL)
  do.call(rbind, lapply(p$events, function(e) data.frame(
    id     = e$id,
    name   = e$name,
    start  = as_date(e$start),
    finish = as_date(e$finish),
    who    = e$who %||% NA_character_,
    stringsAsFactors = FALSE)))
}

# --- Risk register -----------------------------------------------------------
plan_risks <- function(p) {
  do.call(rbind, lapply(p$risks, function(r) data.frame(
    id          = r$id,
    name        = r$name,
    probability = r$probability,
    impact      = r$impact,
    score       = r$probability * r$impact,
    response    = r$response,
    stringsAsFactors = FALSE)))
}

# --- Resources (people) ------------------------------------------------------
plan_resources <- function(p) {
  do.call(rbind, lapply(p$resources, function(r) data.frame(
    id           = r$id,
    name         = r$name %||% NA_character_,
    role         = r$role %||% NA_character_,
    org          = r$org  %||% NA_character_,
    capacity_fte = r$capacity_fte %||% NA_real_,
    stringsAsFactors = FALSE)))
}
