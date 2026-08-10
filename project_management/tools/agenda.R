# agenda.R — merge every dated item in the plan into one chronological agenda.
#
# The plan carries dates in four places (phase boundaries, milestones, events,
# obligations). Nothing else produces a single list you can scan, which is what
# you need to answer "what is due in the next three months?". This builds that
# list once and emits it in the forms that get used:
#
#   generated/agenda-table.tex   longtable grouped by year, \input by agenda.tex
#   generated/agenda.csv         same rows, for spreadsheets
#   generated/decode.ics         importable calendar (Outlook), with reminders
#
# Run from anywhere:
#   Rscript project_management/tools/agenda.R              # write all outputs
#   Rscript project_management/tools/agenda.R --next 90    # console: next 90 d
#
# Override the plan path with the env var DECODE_PLAN.

# --- self-locate -------------------------------------------------------------
script_path <- function() {
  a <- commandArgs(FALSE); m <- grep("^--file=", a, value = TRUE)
  if (length(m)) normalizePath(sub("^--file=", "", m[1]))
  else normalizePath("project_management/tools/agenda.R")
}
TOOLS_DIR <- dirname(script_path())
PM_DIR    <- dirname(TOOLS_DIR)
PLAN      <- Sys.getenv("DECODE_PLAN", file.path(PM_DIR, "plan", "decode.yaml"))
GEN       <- file.path(PM_DIR, "generated")
LOGS      <- file.path(PM_DIR, "logs")
source(file.path(TOOLS_DIR, "plan_io.R"))

# =============================================================================
# BUILD
# =============================================================================

# Human label for a recurring instance ("3/11"); empty for one-offs.
seq_label <- function(seq, n) ifelse(n > 1, sprintf(" (%d/%d)", seq, n), "")

# Which four-month period a payment application covers, from its due date.
pay_period <- function(d) {
  md <- format(d, "%m-%d")
  y  <- as.integer(format(d, "%Y"))
  ifelse(md == "01-20", sprintf("Sep-Dec %d", y - 1L),
  ifelse(md == "05-20", sprintf("Jan-Apr %d", y),
  ifelse(md == "09-20", sprintf("May-Aug %d", y), NA_character_)))
}

build_agenda <- function(p) {
  rows <- list()
  # `lead` = days of advance warning, used for the calendar alarm. Obligations
  # carry their own lead_days; everything else gets a plain one-week notice.
  add <- function(date, type, id, item, owner, ref, lead = 7)
    rows[[length(rows) + 1]] <<- data.frame(
      date = as.Date(date), type = type, id = id, item = item,
      owner = owner %||% NA_character_, ref = ref, lead = lead,
      stringsAsFactors = FALSE)

  phases <- plan_phases(p)
  tasks  <- plan_tasks(p)
  ms     <- plan_milestones(p)
  ev     <- plan_events(p)
  oi     <- obligation_instances(p)
  ob     <- plan_obligations(p)
  pi_id  <- p$charter$pi %||% NA_character_

  # Phase boundaries — the skeleton the rest hangs on.
  for (i in seq_len(nrow(phases))) {
    add(phases$start[i],  "Phase", phases$id[i],
        sprintf("%s — starts", phases$name[i]), pi_id, phases$id[i])
    add(phases$finish[i], "Phase", phases$id[i],
        sprintf("%s — ends",   phases$name[i]), pi_id, phases$id[i])
  }

  # An obligation may cross-reference the milestone that discharges it (e.g.
  # ob-dmp -> m-dmp). Those are one event, not two: keep the milestone row and
  # fold the obligation's legal basis into its reference.
  src      <- setNames(ob$source, ob$id)
  linked   <- ob[!is.na(ob$milestone), ]
  ob_of_ms <- setNames(linked$id, linked$milestone)

  # Milestones; deliverables called out as their own type.
  wp_lead <- setNames(tasks$lead, tasks$id)
  for (i in seq_len(nrow(ms))) {
    w  <- ms$on[i]
    ob_id <- if (ms$id[i] %in% names(ob_of_ms)) ob_of_ms[[ms$id[i]]] else NA_character_
    ref <- if (is.na(w)) "-" else w
    lead <- 7
    if (!is.na(ob_id)) {
      ref  <- sprintf("%s; %s", ref, src[[ob_id]])
      lead <- ob$lead_days[ob$id == ob_id]
    }
    add(ms$date[i], if (ms$deliverable[i]) "Deliverable" else "Milestone",
        ms$id[i], ms$name[i],
        if (!is.na(w) && w %in% names(wp_lead)) wp_lead[[w]] else pi_id,
        ref, lead)
  }

  # Obligation instances, with the funder's legal basis as the reference.
  for (i in seq_len(nrow(oi))) {
    if (oi$obligation_id[i] %in% ob_of_ms) next   # already shown as a milestone
    extra <- if (oi$obligation_id[i] == "ob-pay")
               sprintf(" — period %s", pay_period(oi$date[i])) else ""
    add(oi$date[i], "Obligation", oi$obligation_id[i],
        sprintf("%s%s%s", oi$name[i], extra,
                seq_label(oi$seq[i], oi$n_seq[i])),
        oi$owner[i], src[[oi$obligation_id[i]]] %||% "-",
        as.integer(oi$date[i] - oi$lead_date[i]))
  }

  # Mobility: one row at departure, carrying the return date.
  if (!is.null(ev)) for (i in seq_len(nrow(ev)))
    add(ev$start[i], "Mobility", ev$id[i],
        sprintf("%s (to %s)", ev$name[i], format(ev$finish[i], "%d %b %Y")),
        ev$who[i], "-")

  a <- do.call(rbind, rows)
  ord <- c(Phase = 1, Obligation = 2, Deliverable = 3, Milestone = 4, Mobility = 5)
  a <- a[order(a$date, ord[a$type], a$id), ]
  rownames(a) <- NULL
  a
}

# Resolve resource ids to display names.
with_owner_names <- function(a, p) {
  res <- plan_resources(p)
  nm  <- setNames(res$name, res$id)
  a$owner_label <- ifelse(
    is.na(a$owner), "-",
    ifelse(a$owner %in% names(nm), nm[a$owner],
           c(pi = "PI", site = "LUKE (site of research)",
             shared = "PI + LUKE")[a$owner]))
  a$owner_label[is.na(a$owner_label)] <- a$owner[is.na(a$owner_label)]
  a
}

# =============================================================================
# OUTPUTS
# =============================================================================

tex_escape <- function(x) {
  x <- gsub("\\\\", "\\\\textbackslash{}", x)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x)
  x <- gsub("\\^", "\\\\textasciicircum{}", x)
  gsub("[–—]", "--", x)
}

# longtable body, grouped by calendar year, one \input-able fragment.
write_tex <- function(a, path) {
  out <- c(
    "% Generated by project_management/tools/agenda.R — do not edit by hand.",
    sprintf("%% Source: %s", basename(PLAN)),
    sprintf("%% Generated: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
    "\\begin{longtable}{@{}l l p{68mm} l@{}}",
    "\\toprule",
    "\\textbf{Date} & \\textbf{Type} & \\textbf{Item} & \\textbf{Owner} \\\\",
    "\\midrule",
    "\\endfirsthead",
    "\\toprule",
    "\\textbf{Date} & \\textbf{Type} & \\textbf{Item} & \\textbf{Owner} \\\\",
    "\\midrule",
    "\\endhead",
    "\\bottomrule",
    "\\endlastfoot")
  for (y in unique(format(a$date, "%Y"))) {
    d <- a[format(a$date, "%Y") == y, ]
    out <- c(out,
             sprintf("\\multicolumn{4}{@{}l}{\\textbf{%s}}\\\\[2pt]", y))
    out <- c(out, sprintf("%s & %s & %s & %s \\\\",
                          format(d$date, "%d %b"),
                          tex_escape(d$type),
                          tex_escape(d$item),
                          tex_escape(d$owner_label)))
    out <- c(out, "\\addlinespace")
  }
  out <- c(out, "\\end{longtable}")
  writeLines(out, path)
}

ics_escape <- function(x) {
  x <- gsub("\\\\", "\\\\\\\\", x)
  x <- gsub("([,;])", "\\\\\\1", x)
  gsub("\n", "\\\\n", x)
}

# Fold long lines to 75 octets as RFC 5545 requires.
ics_fold <- function(lines) {
  unlist(lapply(lines, function(l) {
    if (nchar(l, type = "bytes") <= 75) return(l)
    parts <- character(); rest <- l; first <- TRUE
    while (nchar(rest, type = "bytes") > 0) {
      lim <- if (first) 75 else 74
      n <- min(nchar(rest), lim)
      parts <- c(parts, paste0(if (first) "" else " ", substr(rest, 1, n)))
      rest <- substring(rest, n + 1); first <- FALSE
    }
    parts
  }))
}

write_ics <- function(a, p, path) {
  stamp <- format(as.POSIXlt(Sys.time(), tz = "UTC"), "%Y%m%dT%H%M%SZ")
  ev <- c()
  for (i in seq_len(nrow(a))) {
    r <- a[i, ]
    # All-day event: DTEND is exclusive, so it is the following day.
    lead <- max(r$lead, 0)
    ev <- c(ev,
      "BEGIN:VEVENT",
      sprintf("UID:%s-%s@decode.luke.fi", r$id, format(r$date, "%Y%m%d")),
      sprintf("DTSTAMP:%s", stamp),
      sprintf("DTSTART;VALUE=DATE:%s", format(r$date, "%Y%m%d")),
      sprintf("DTEND;VALUE=DATE:%s", format(r$date + 1, "%Y%m%d")),
      sprintf("SUMMARY:%s", ics_escape(sprintf("DECODE %s: %s", r$type, r$item))),
      sprintf("DESCRIPTION:%s", ics_escape(sprintf(
        "Owner: %s\nPlan id: %s\nReference: %s", r$owner_label, r$id, r$ref))),
      "CATEGORIES:DECODE",
      "TRANSP:TRANSPARENT",
      if (lead > 0) c(
        "BEGIN:VALARM",
        sprintf("TRIGGER:-P%dD", lead),
        "ACTION:DISPLAY",
        sprintf("DESCRIPTION:%s", ics_escape(sprintf("Upcoming: %s", r$item))),
        "END:VALARM"),
      "END:VEVENT")
  }
  cal <- c("BEGIN:VCALENDAR", "VERSION:2.0",
           "PRODID:-//LUKE//DECODE project agenda//EN",
           "CALSCALE:GREGORIAN", "METHOD:PUBLISH",
           sprintf("X-WR-CALNAME:DECODE (%s)", p$charter$acronym %||% "DECODE"),
           ev, "END:VCALENDAR")
  writeLines(ics_fold(cal), path, sep = "\r\n")
}

# Console view of the rolling window.
print_next <- function(a, days, today = Sys.Date()) {
  w <- a[a$date >= today & a$date <= today + days, ]
  cat(sprintf("\nDECODE — agenda for the next %d days (from %s)\n\n",
              days, today))
  if (!nrow(w)) { cat("  nothing scheduled.\n\n"); return(invisible(NULL)) }
  cat(sprintf("  %-12s %-11s %-4s %s\n", "DATE", "TYPE", "IN", "ITEM"))
  for (i in seq_len(nrow(w)))
    cat(sprintf("  %-12s %-11s %-4s %s  [%s]\n",
                format(w$date[i], "%Y-%m-%d"), w$type[i],
                sprintf("%dd", as.integer(w$date[i] - today)),
                w$item[i], w$owner_label[i]))
  cat("\n")
}

# =============================================================================
# DRIVER
# =============================================================================
if (sys.nframe() == 0) {
  args <- commandArgs(TRUE)
  p <- read_plan(PLAN)
  a <- with_owner_names(build_agenda(p), p)

  if ("--next" %in% args) {
    k <- suppressWarnings(as.integer(args[match("--next", args) + 1]))
    print_next(a, if (is.na(k)) 90 else k)
    quit(status = 0)
  }

  dir.create(GEN,  showWarnings = FALSE, recursive = TRUE)
  dir.create(LOGS, showWarnings = FALSE, recursive = TRUE)
  write_tex(a, file.path(GEN, "agenda-table.tex"))
  write.csv(a[, c("date", "type", "id", "item", "owner_label", "ref")],
            file.path(GEN, "agenda.csv"), row.names = FALSE)
  write_ics(a, p, file.path(GEN, "decode.ics"))

  msg <- c(sprintf("DECODE agenda — %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
           sprintf("Plan: %s", PLAN),
           sprintf("Rows: %d  (%s)", nrow(a),
                   paste(sprintf("%s %d", names(table(a$type)), table(a$type)),
                         collapse = ", ")),
           sprintf("Span: %s .. %s", min(a$date), max(a$date)),
           sprintf("Wrote: %s", file.path(GEN, "agenda-table.tex")),
           sprintf("       %s", file.path(GEN, "agenda.csv")),
           sprintf("       %s", file.path(GEN, "decode.ics")))
  cat(paste(msg, collapse = "\n"), "\n")
  writeLines(msg, file.path(LOGS, format(Sys.time(), "agenda_%Y%m%d_%H%M%S.log")))
}
