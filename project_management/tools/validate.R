# validate.R — consistency / integrity checks for project_management/plan/decode.yaml.
# Run from anywhere:  Rscript project_management/tools/validate.R
# Prints a grouped report, writes a timestamped log, and exits non-zero if any
# ERROR is found (so it can gate a commit / CI step).
#
# Severity:
#   ERROR   structural break — the plan is internally inconsistent; fix required.
#   WARNING likely mistake or undeclared overlap — review.
#   INFO    completeness note — nothing wrong, just worth knowing.

suppressPackageStartupMessages(library(igraph))

# --- self-locate -------------------------------------------------------------
script_path <- function() {
  a <- commandArgs(FALSE); m <- grep("^--file=", a, value = TRUE)
  if (length(m)) normalizePath(sub("^--file=", "", m[1]))
  else normalizePath("project_management/tools/validate.R")
}
TOOLS_DIR <- dirname(script_path())
PM_DIR    <- dirname(TOOLS_DIR)
# Plan path: env override (e.g. CI / testing) falls back to the default plan.
PLAN      <- Sys.getenv("DECODE_PLAN", file.path(PM_DIR, "plan", "decode.yaml"))
LOGS      <- file.path(PM_DIR, "logs")
dir.create(LOGS, showWarnings = FALSE, recursive = TRUE)
source(file.path(TOOLS_DIR, "plan_io.R"))

# --- issue collector ---------------------------------------------------------
new_report <- function() {
  e <- new.env()
  e$issues <- data.frame(severity = character(), check = character(),
                         id = character(), message = character(),
                         stringsAsFactors = FALSE)
  e
}
add_issue <- function(rep, severity, check, id, message) {
  rep$issues <- rbind(rep$issues, data.frame(
    severity = severity, check = check, id = id, message = message,
    stringsAsFactors = FALSE))
}

# =============================================================================
# CHECKS  (each appends to `rep`)
# =============================================================================

# Required charter fields present.
chk_charter <- function(p, rep) {
  req <- c("id", "title", "acronym", "start", "finish", "pi")
  miss <- req[vapply(req, function(k) is.null(p$charter[[k]]), logical(1))]
  for (k in miss)
    add_issue(rep, "ERROR", "charter", k, sprintf("charter.%s is missing", k))
}

# IDs unique within each entity type.
chk_unique_ids <- function(fr, rep) {
  for (nm in names(fr)) {
    d <- fr[[nm]]
    if (is.null(d) || !"id" %in% names(d)) next
    dup <- d$id[duplicated(d$id)]
    for (x in unique(dup))
      add_issue(rep, "ERROR", "unique-ids", x,
                sprintf("duplicate id '%s' among %s", x, nm))
  }
}

# Dates parse, and finish >= start for phases and work packages.
chk_dates <- function(fr, rep) {
  for (nm in c("phases", "tasks")) {
    d <- fr[[nm]]
    for (i in seq_len(nrow(d))) {
      s <- d$start[i]; f <- d$finish[i]
      if (is.na(s) || is.na(f)) {
        add_issue(rep, "ERROR", "dates", d$id[i],
                  sprintf("%s has unparseable/missing start or finish", d$id[i]))
      } else if (f < s) {
        add_issue(rep, "ERROR", "dates", d$id[i],
                  sprintf("%s finish (%s) precedes start (%s)", d$id[i], f, s))
      }
    }
  }
}

# Referential integrity: every reference points at an existing id.
chk_refs <- function(p, fr, rep) {
  wp_ids  <- fr$tasks$id
  res_ids <- fr$resources$id

  for (i in seq_len(nrow(fr$deps))) {
    if (!fr$deps$from[i] %in% wp_ids)
      add_issue(rep, "ERROR", "ref-dependency", fr$deps$to[i],
                sprintf("%s depends on unknown predecessor '%s'",
                        fr$deps$to[i], fr$deps$from[i]))
    if (identical(fr$deps$from[i], fr$deps$to[i]))
      add_issue(rep, "ERROR", "self-dependency", fr$deps$to[i],
                sprintf("%s depends on itself", fr$deps$to[i]))
  }
  for (i in seq_len(nrow(fr$ms))) {
    if (!is.na(fr$ms$on[i]) && !fr$ms$on[i] %in% wp_ids)
      add_issue(rep, "ERROR", "ref-milestone", fr$ms$id[i],
                sprintf("milestone %s attached to unknown wp '%s'",
                        fr$ms$id[i], fr$ms$on[i]))
  }
  for (i in seq_len(nrow(fr$tasks))) {
    ld <- fr$tasks$lead[i]
    if (!is.na(ld) && !ld %in% res_ids)
      add_issue(rep, "WARNING", "ref-lead", fr$tasks$id[i],
                sprintf("%s lead '%s' is not a known resource", fr$tasks$id[i], ld))
  }
  if (!is.null(p$charter$pi) && !p$charter$pi %in% res_ids)
    add_issue(rep, "WARNING", "ref-pi", p$charter$pi,
              sprintf("charter.pi '%s' is not a known resource", p$charter$pi))
  if (!is.null(fr$events)) for (i in seq_len(nrow(fr$events))) {
    w <- fr$events$who[i]
    if (!is.na(w) && !w %in% res_ids)
      add_issue(rep, "WARNING", "ref-event", fr$events$id[i],
                sprintf("event %s 'who'='%s' is not a known resource",
                        fr$events$id[i], w))
  }
}

# Dependency relation types valid; graph acyclic.
chk_graph <- function(fr, rep) {
  ok_types <- c("FS", "SS", "FF", "SF")
  bad <- fr$deps[!fr$deps$type %in% ok_types, ]
  for (i in seq_len(nrow(bad)))
    add_issue(rep, "ERROR", "dep-type", bad$to[i],
              sprintf("%s has invalid dependency type '%s'", bad$to[i], bad$type[i]))

  d <- fr$deps[fr$deps$from %in% fr$tasks$id & fr$deps$to %in% fr$tasks$id, ]
  if (nrow(d)) {
    g <- graph_from_data_frame(d[, c("from", "to")], directed = TRUE,
                               vertices = data.frame(name = fr$tasks$id))
    if (!is_dag(g)) {
      comp <- components(g, mode = "strong")
      for (k in which(table(comp$membership) > 1)) {
        members <- names(comp$membership)[comp$membership == k]
        add_issue(rep, "ERROR", "cycle", paste(members, collapse = ","),
                  sprintf("dependency cycle among: %s",
                          paste(members, collapse = " -> ")))
      }
    }
  }
}

# Work-package dates inside their phase's window.
chk_phase_bounds <- function(fr, rep) {
  ph <- setNames(seq_len(nrow(fr$phases)), fr$phases$id)
  for (i in seq_len(nrow(fr$tasks))) {
    t <- fr$tasks[i, ]
    j <- ph[t$phase_id]
    if (is.na(j)) next
    p <- fr$phases[j, ]
    if (!is.na(t$start) && t$start < p$start)
      add_issue(rep, "WARNING", "phase-bounds", t$id,
                sprintf("%s starts %s, before phase %s starts %s",
                        t$id, t$start, t$phase_id, p$start))
    if (!is.na(t$finish) && t$finish > p$finish)
      add_issue(rep, "WARNING", "phase-bounds", t$id,
                sprintf("%s finishes %s, after phase %s finishes %s",
                        t$id, t$finish, t$phase_id, p$finish))
  }
}

# Everything inside the project's overall window.
chk_project_bounds <- function(p, fr, rep) {
  ps <- as.Date(as.character(p$charter$start))
  pf <- as.Date(as.character(p$charter$finish))
  for (i in seq_len(nrow(fr$tasks))) {
    t <- fr$tasks[i, ]
    if (!is.na(t$start)  && t$start  < ps ||
        !is.na(t$finish) && t$finish > pf)
      add_issue(rep, "WARNING", "project-bounds", t$id,
                sprintf("%s (%s..%s) extends outside project window %s..%s",
                        t$id, t$start, t$finish, ps, pf))
  }
  for (i in seq_len(nrow(fr$ms))) {
    if (fr$ms$date[i] < ps || fr$ms$date[i] > pf)
      add_issue(rep, "WARNING", "project-bounds", fr$ms$id[i],
                sprintf("milestone %s date %s outside project window %s..%s",
                        fr$ms$id[i], fr$ms$date[i], ps, pf))
  }
}

# Dependency timing matches the declared relation (+lag).
chk_dep_timing <- function(fr, rep) {
  st  <- setNames(fr$tasks$start,  fr$tasks$id)
  fin <- setNames(fr$tasks$finish, fr$tasks$id)
  for (i in seq_len(nrow(fr$deps))) {
    d <- fr$deps[i, ]
    if (!d$from %in% fr$tasks$id || !d$to %in% fr$tasks$id) next
    lag <- d$lag
    req <- switch(d$type,
      FS = list(need = st[d$to],  ge = fin[d$from] + lag, what = "successor start >= predecessor finish"),
      SS = list(need = st[d$to],  ge = st[d$from]  + lag, what = "successor start >= predecessor start"),
      FF = list(need = fin[d$to], ge = fin[d$from] + lag, what = "successor finish >= predecessor finish"),
      SF = list(need = fin[d$to], ge = st[d$from]  + lag, what = "successor finish >= predecessor start"),
      NULL)
    if (is.null(req) || is.na(req$need) || is.na(req$ge)) next
    if (req$need < req$ge) {
      gap <- as.integer(req$ge - req$need)
      add_issue(rep, "WARNING", "dep-timing", d$to,
                sprintf("%s -%s%s-> %s violated by %d d (%s; lag %d)",
                        d$from, d$type, if (lag) sprintf("+%d", lag) else "",
                        d$to, gap, req$what, lag))
    }
  }
}

# Milestone should not be dated before the work package it certifies finishes.
chk_milestone_timing <- function(fr, rep) {
  fin <- setNames(fr$tasks$finish, fr$tasks$id)
  for (i in seq_len(nrow(fr$ms))) {
    w <- fr$ms$on[i]
    if (is.na(w) || !w %in% names(fin)) next
    if (fr$ms$date[i] < fin[w])
      add_issue(rep, "WARNING", "milestone-timing", fr$ms$id[i],
                sprintf("milestone %s dated %s but its wp %s finishes %s",
                        fr$ms$id[i], fr$ms$date[i], w, fin[w]))
  }
}

# Each phase should carry at least one deliverable milestone.
chk_milestone_coverage <- function(fr, rep) {
  wp_phase <- setNames(fr$tasks$phase_id, fr$tasks$id)
  delivs <- fr$ms[fr$ms$deliverable & !is.na(fr$ms$on), ]
  covered <- unique(wp_phase[delivs$on])
  for (pid in fr$phases$id)
    if (!pid %in% covered)
      add_issue(rep, "INFO", "milestone-coverage", pid,
                sprintf("phase %s has no deliverable milestone attached", pid))
}

# Obligations: required fields, controlled vocabularies, well-formed timing.
chk_obligations <- function(p, fr, rep) {
  ob <- fr$obligations
  if (is.null(ob)) {
    add_issue(rep, "INFO", "obligations", "-", "plan declares no obligations")
    return(invisible(NULL))
  }
  kinds  <- c("report", "payment", "notification", "compliance")
  owners <- c("pi", "site", "shared")
  states <- c("pending", "done", "n-a", "recurring", "conditional")

  for (i in seq_len(nrow(ob))) {
    o <- ob[i, ]
    for (k in c("name", "kind", "owner", "source"))
      if (is.na(o[[k]]))
        add_issue(rep, "ERROR", "obligation-fields", o$id,
                  sprintf("obligation %s is missing '%s'", o$id, k))
    if (!is.na(o$kind) && !o$kind %in% kinds)
      add_issue(rep, "ERROR", "obligation-kind", o$id,
                sprintf("%s kind '%s' not in {%s}", o$id, o$kind,
                        paste(kinds, collapse = ", ")))
    if (!is.na(o$owner) && !o$owner %in% owners)
      add_issue(rep, "ERROR", "obligation-owner", o$id,
                sprintf("%s owner '%s' not in {%s}", o$id, o$owner,
                        paste(owners, collapse = ", ")))
    if (!o$status %in% states)
      add_issue(rep, "ERROR", "obligation-status", o$id,
                sprintf("%s status '%s' not in {%s}", o$id, o$status,
                        paste(states, collapse = ", ")))

    # Exactly one timing form: due | recur | trigger.
    n_timing <- sum(!is.na(o$due), nzchar(o$recur_days), !is.na(o$trigger))
    if (n_timing == 0)
      add_issue(rep, "ERROR", "obligation-timing", o$id,
                sprintf("%s declares none of due/recur/trigger", o$id))
    if (n_timing > 1)
      add_issue(rep, "ERROR", "obligation-timing", o$id,
                sprintf("%s declares %d of due/recur/trigger (exactly one allowed)",
                        o$id, n_timing))

    if (nzchar(o$recur_days)) {
      days <- strsplit(o$recur_days, ",")[[1]]
      bad  <- days[!grepl("^[0-1][0-9]-[0-3][0-9]$", days)]
      for (b in bad)
        add_issue(rep, "ERROR", "obligation-recur", o$id,
                  sprintf("%s recur month_day '%s' is not MM-DD", o$id, b))
      if (is.na(o$recur_from) || is.na(o$recur_to))
        add_issue(rep, "ERROR", "obligation-recur", o$id,
                  sprintf("%s recur is missing from/to", o$id))
      else if (o$recur_to < o$recur_from)
        add_issue(rep, "ERROR", "obligation-recur", o$id,
                  sprintf("%s recur to (%s) precedes from (%s)",
                          o$id, o$recur_to, o$recur_from))
    }

    if (o$lead_days < 0)
      add_issue(rep, "ERROR", "obligation-lead", o$id,
                sprintf("%s lead_days is negative (%d)", o$id, o$lead_days))
    if (!is.na(o$milestone) && !o$milestone %in% fr$ms$id)
      add_issue(rep, "ERROR", "ref-obligation", o$id,
                sprintf("%s references unknown milestone '%s'", o$id, o$milestone))
    if (o$status %in% c("pending", "recurring") && is.na(o$evidence))
      add_issue(rep, "INFO", "obligation-evidence", o$id,
                sprintf("%s has no 'evidence' — unclear what discharges it", o$id))
  }
}

# Dated obligations that have fallen due while still marked pending.
chk_obligations_overdue <- function(fr, rep, today = Sys.Date()) {
  inst <- fr$ob_inst
  if (is.null(inst) || !nrow(inst)) return(invisible(NULL))
  late <- inst[inst$date < today & inst$status == "pending", ]
  for (i in seq_len(nrow(late)))
    add_issue(rep, "WARNING", "obligation-overdue", late$obligation_id[i],
              sprintf("%s was due %s (%d d ago) and is still 'pending'",
                      late$obligation_id[i], late$date[i],
                      as.integer(today - late$date[i])))
}

# Budget arithmetic.
chk_budget <- function(p, rep) {
  b <- p$budget
  if (!is.null(b$annual_total) && !is.null(p$charter$budget_total_eur)) {
    s <- sum(unlist(b$annual_total))
    if (s != p$charter$budget_total_eur)
      add_issue(rep, "WARNING", "budget", "annual_total",
                sprintf("annual totals sum to %s, charter total is %s",
                        s, p$charter$budget_total_eur))
  }
  cc <- p$charter
  if (!is.null(cc$budget_rcf_eur) && !is.null(cc$budget_own_eur) &&
      !is.null(cc$budget_total_eur)) {
    if (cc$budget_rcf_eur + cc$budget_own_eur != cc$budget_total_eur)
      add_issue(rep, "WARNING", "budget", "split",
                sprintf("rcf %s + own %s != total %s",
                        cc$budget_rcf_eur, cc$budget_own_eur, cc$budget_total_eur))
  }
}

# Resource & risk value ranges.
chk_ranges <- function(fr, rep) {
  for (i in seq_len(nrow(fr$resources))) {
    f <- fr$resources$capacity_fte[i]
    if (!is.na(f) && (f <= 0 || f > 1))
      add_issue(rep, "WARNING", "resource", fr$resources$id[i],
                sprintf("%s capacity_fte %.2f outside (0,1]", fr$resources$id[i], f))
  }
  for (i in seq_len(nrow(fr$risks))) {
    r <- fr$risks[i, ]
    if (!r$probability %in% 1:5 || !r$impact %in% 1:5)
      add_issue(rep, "WARNING", "risk", r$id,
                sprintf("%s probability/impact (%s/%s) outside 1-5",
                        r$id, r$probability, r$impact))
  }
}

# =============================================================================
# DRIVER
# =============================================================================
validate_plan <- function(p) {
  fr <- list(
    phases    = plan_phases(p),
    tasks     = plan_tasks(p),
    deps      = plan_deps(p),
    ms        = plan_milestones(p),
    risks     = plan_risks(p),
    resources = plan_resources(p),
    events    = plan_events(p),
    obligations = plan_obligations(p),
    ob_inst   = obligation_instances(p))
  rep <- new_report()
  chk_charter(p, rep)
  chk_unique_ids(fr, rep)
  chk_dates(fr, rep)
  chk_refs(p, fr, rep)
  chk_graph(fr, rep)
  chk_phase_bounds(fr, rep)
  chk_project_bounds(p, fr, rep)
  chk_dep_timing(fr, rep)
  chk_milestone_timing(fr, rep)
  chk_milestone_coverage(fr, rep)
  chk_obligations(p, fr, rep)
  chk_obligations_overdue(fr, rep)
  chk_budget(p, rep)
  chk_ranges(fr, rep)
  rep$issues
}

format_report <- function(issues, plan_path) {
  out <- c(sprintf("DECODE plan validation — %s",
                   format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
           sprintf("Plan: %s", plan_path), "")
  for (sev in c("ERROR", "WARNING", "INFO")) {
    d <- issues[issues$severity == sev, ]
    out <- c(out, sprintf("%s (%d)", sev, nrow(d)))
    if (nrow(d))
      out <- c(out, sprintf("  [%s] %s — %s", d$check, d$id, d$message))
    out <- c(out, "")
  }
  ne <- sum(issues$severity == "ERROR")
  nw <- sum(issues$severity == "WARNING")
  ni <- sum(issues$severity == "INFO")
  out <- c(out, sprintf("Summary: %d error(s), %d warning(s), %d info. %s",
                        ne, nw, ni,
                        if (ne == 0) "Plan OK (no errors)." else "FAILED (errors present)."))
  paste(out, collapse = "\n")
}

if (sys.nframe() == 0) {
  p <- read_plan(PLAN)
  issues <- validate_plan(p)
  report <- format_report(issues, PLAN)
  cat(report, "\n")
  logf <- file.path(LOGS, format(Sys.time(), "validate_%Y%m%d_%H%M%S.log"))
  writeLines(report, logf)
  cat(sprintf("(log: %s)\n", logf))
  quit(status = if (any(issues$severity == "ERROR")) 1 else 0)
}
