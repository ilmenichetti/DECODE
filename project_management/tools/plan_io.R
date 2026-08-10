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

# --- Obligations (definitions as written in the plan) ------------------------
# One row per obligations[] entry. Timing is carried as-is; use
# obligation_instances() to expand recurrences into dated occurrences.
plan_obligations <- function(p) {
  if (is.null(p$obligations)) return(NULL)
  do.call(rbind, lapply(p$obligations, function(o) data.frame(
    id         = o$id,
    name       = o$name,
    kind       = o$kind  %||% NA_character_,
    owner      = o$owner %||% NA_character_,
    source     = o$source %||% NA_character_,
    due        = if (is.null(o$due)) as.Date(NA) else as_date(o$due),
    recur_days = paste(o$recur$month_days %||% character(), collapse = ","),
    recur_from = if (is.null(o$recur$from)) as.Date(NA) else as_date(o$recur$from),
    recur_to   = if (is.null(o$recur$to))   as.Date(NA) else as_date(o$recur$to),
    trigger    = o$trigger %||% NA_character_,
    lead_days  = o$lead_days %||% 0,
    status     = o$status %||% "pending",
    evidence   = o$evidence %||% NA_character_,
    submit     = o$submit   %||% NA_character_,
    milestone  = o$milestone %||% NA_character_,
    note       = o$note %||% NA_character_,
    stringsAsFactors = FALSE)))
}

# Expand a `recur: {month_days, from, to}` block into concrete dates.
expand_recur <- function(month_days, from, to) {
  if (!length(month_days) || is.na(from) || is.na(to)) return(as.Date(character()))
  yrs <- seq(as.integer(format(from, "%Y")), as.integer(format(to, "%Y")))
  d <- as.Date(unlist(lapply(yrs, function(y) sprintf("%d-%s", y, month_days))),
               format = "%Y-%m-%d")
  d <- d[!is.na(d)]                       # e.g. 02-29 in a non-leap year
  sort(d[d >= from & d <= to])
}

# --- Obligation instances (one row per dated occurrence) ---------------------
# Purely conditional obligations (trigger, no date) produce no rows — they
# belong in the reporting checklist, not in a dated agenda.
obligation_instances <- function(p) {
  ob <- plan_obligations(p)
  empty <- data.frame(obligation_id = character(), name = character(),
                      kind = character(), owner = character(),
                      date = as.Date(character()), lead_date = as.Date(character()),
                      seq = integer(), n_seq = integer(), status = character(),
                      stringsAsFactors = FALSE)
  if (is.null(ob)) return(empty)
  rows <- list()
  for (i in seq_len(nrow(ob))) {
    o <- ob[i, ]
    dates <- if (!is.na(o$due)) o$due
             else expand_recur(strsplit(o$recur_days, ",")[[1]], o$recur_from, o$recur_to)
    if (!length(dates)) next
    rows[[length(rows) + 1]] <- data.frame(
      obligation_id = o$id,
      name          = o$name,
      kind          = o$kind,
      owner         = o$owner,
      date          = dates,
      lead_date     = dates - o$lead_days,
      seq           = seq_along(dates),
      n_seq         = length(dates),
      status        = o$status,
      stringsAsFactors = FALSE)
  }
  if (!length(rows)) return(empty)
  r <- do.call(rbind, rows)
  r[order(r$date, r$obligation_id), ]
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
