# visualize.R — draft plan visualizations from project_management/plan/decode.yaml.
# Run from anywhere:  Rscript project_management/tools/visualize.R
# Figures -> project_management/figures/ ; run log -> project_management/logs/.

suppressPackageStartupMessages({
  library(ggplot2)
  library(scales)
})

# --- self-locate so paths work regardless of working directory ---------------
script_path <- function() {
  a <- commandArgs(FALSE)
  m <- grep("^--file=", a, value = TRUE)
  if (length(m)) normalizePath(sub("^--file=", "", m[1]))
  else normalizePath("project_management/tools/visualize.R")  # interactive fallback
}
TOOLS_DIR <- dirname(script_path())
PM_DIR    <- dirname(TOOLS_DIR)
PLAN      <- file.path(PM_DIR, "plan", "decode.yaml")
FIG       <- file.path(PM_DIR, "figures")
LOGS      <- file.path(PM_DIR, "logs")
dir.create(FIG,  showWarnings = FALSE, recursive = TRUE)
dir.create(LOGS, showWarnings = FALSE, recursive = TRUE)
source(file.path(TOOLS_DIR, "plan_io.R"))

# --- logging (console + timestamped logfile) ---------------------------------
LOGCON <- NULL
log_msg <- function(fmt, ...) {
  line <- paste0(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "  ",
                 sprintf(fmt, ...))
  cat(line, "\n")
  if (!is.null(LOGCON)) writeLines(line, LOGCON)
}

# Wrap long strings onto multiple lines.
wrap <- function(s, w = 42) vapply(s, function(x)
  paste(strwrap(x, width = w), collapse = "\n"), character(1))
wrap_dot <- function(s, w = 22) vapply(s, function(x)
  paste(strwrap(x, width = w), collapse = "\\n"), character(1))

phase_palette <- function(phases) setNames(
  hue_pal()(nrow(phases)), phases$id)

# =============================================================================
# 1. GANTT — work packages over time, phase-banded, with dependency arrows
#    and milestone diamonds.
# =============================================================================
make_gantt <- function(p, file = file.path(FIG, "gantt.png")) {
  phases <- plan_phases(p)
  tasks  <- plan_tasks(p)
  ms     <- plan_milestones(p)
  deps   <- plan_deps(p)
  pal    <- phase_palette(phases)

  tasks$phase_id <- factor(tasks$phase_id, levels = phases$id)
  tasks <- tasks[order(tasks$phase_id, tasks$start), ]
  n <- nrow(tasks)
  tasks$ynum <- n - seq_len(n) + 1            # first task at top
  ypos <- setNames(tasks$ynum, tasks$id)

  pname <- setNames(phases$name, phases$id)
  tasks$phase_label <- factor(pname[as.character(tasks$phase_id)],
                              levels = pname[phases$id])

  xr <- range(c(tasks$start, tasks$finish))
  band <- do.call(rbind, lapply(split(tasks, tasks$phase_id), function(d)
    if (nrow(d)) data.frame(phase_id = d$phase_id[1],
                            ymin = min(d$ynum) - 0.5,
                            ymax = max(d$ynum) + 0.5) else NULL))
  band$xmin <- xr[1]; band$xmax <- xr[2]

  if (nrow(deps)) {
    fin <- setNames(tasks$finish, tasks$id)
    st  <- setNames(tasks$start,  tasks$id)
    deps$x    <- fin[deps$from]; deps$xend <- st[deps$to]
    deps$y    <- ypos[deps$from]; deps$yend <- ypos[deps$to]
    deps <- deps[!is.na(deps$x) & !is.na(deps$y) &
                 !is.na(deps$xend) & !is.na(deps$yend), ]
  }

  ms$ynum <- ypos[ms$on]
  ms_ok <- ms[!is.na(ms$ynum), ]

  g <- ggplot() +
    geom_rect(data = band, aes(xmin = xmin, xmax = xmax,
              ymin = ymin, ymax = ymax, fill = phase_id), alpha = 0.10) +
    geom_segment(data = tasks, aes(x = start, xend = finish,
              y = ynum, yend = ynum, color = phase_label),
              linewidth = 6, lineend = "round")
  if (nrow(deps))
    g <- g + geom_segment(data = deps, aes(x = x, xend = xend,
              y = y, yend = yend),
              arrow = arrow(length = unit(0.12, "cm"), type = "closed"),
              color = "grey35", linewidth = 0.3, alpha = 0.7)
  g <- g +
    geom_point(data = ms_ok, aes(x = date, y = ynum),
               shape = 23, size = 3, fill = "black", color = "white") +
    geom_text(data = ms_ok, aes(x = date, y = ynum, label = id),
              size = 2.4, vjust = -1.1, color = "grey20") +
    scale_y_continuous(breaks = tasks$ynum, labels = wrap(tasks$name, 50)) +
    scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
    scale_color_manual(values = setNames(pal[phases$id], pname[phases$id]),
                       name = "Phase") +
    scale_fill_manual(values = pal, guide = "none") +
    labs(title = "DECODE — Schedule (Gantt)",
         subtitle = "Work packages, dependencies (arrows), milestones (diamonds)",
         x = NULL, y = NULL) +
    theme_minimal(base_size = 11) +
    theme(panel.grid.major.y = element_blank(),
          legend.position = "bottom",
          axis.text.y = element_text(size = 8, lineheight = 0.9),
          plot.background  = element_rect(fill = "white", color = NA),
          panel.background = element_rect(fill = "white", color = NA))

  # scale height with task count so wrapped row labels don't overlap
  h <- max(7, 0.5 * n + 2)
  ggsave(file, g, width = 12, height = h, dpi = 150, bg = "white")
  log_msg("wrote %s", file)
}

# =============================================================================
# 2. WBS TREE — hierarchical box chart (WBS Chart Pro style) via Graphviz.
# =============================================================================
make_wbs <- function(p, file = file.path(FIG, "wbs.png")) {
  phases <- plan_phases(p)
  tasks  <- plan_tasks(p)
  pal    <- phase_palette(phases)

  esc <- function(s) gsub('"', '\\"', s, fixed = TRUE)
  nodes <- ""; edges <- ""

  nodes <- sprintf(
    '"root" [label="%s\\n%s – %s", fillcolor="#37474F", fontcolor="white", fontsize=13];\n',
    esc(p$charter$acronym), substr(as.character(p$charter$start), 1, 7),
    substr(as.character(p$charter$finish), 1, 7))

  for (i in seq_len(nrow(phases))) {
    pid <- phases$id[i]; col <- pal[[pid]]
    nodes <- paste0(nodes, sprintf(
      '"%s" [label="%s", fillcolor="%s", fontcolor="white"];\n',
      pid, wrap_dot(phases$name[i], 26), col))
    edges <- paste0(edges, sprintf('"root" -> "%s";\n', pid))
    wps <- tasks[tasks$phase_id == pid, ]
    for (j in seq_len(nrow(wps))) {
      wid <- wps$id[j]
      nodes <- paste0(nodes, sprintf(
        '"%s" [label="%s\\n%s", fillcolor="white", color="%s", penwidth=2];\n',
        wid, wid, wrap_dot(wps$name[j], 24), col))
      edges <- paste0(edges, sprintf('"%s" -> "%s";\n', pid, wid))
    }
  }

  # Left-to-right so the many leaf WPs stack vertically (tall + narrow) instead
  # of spreading into a very wide horizontal row.
  dot <- paste0(
    'digraph WBS {\n',
    'graph [rankdir=LR, nodesep=0.12, ranksep=0.55, fontname="Helvetica"];\n',
    'node [shape=box, style="filled,rounded", fontname="Helvetica", fontsize=10];\n',
    'edge [arrowhead=none, color="grey50"];\n',
    nodes, edges, '}\n')

  svg <- DiagrammeRsvg::export_svg(DiagrammeR::grViz(dot))
  rsvg::rsvg_png(charToRaw(svg), file, width = 1500)
  log_msg("wrote %s", file)
}

# =============================================================================
# 3. MILESTONE ROADMAP — clean deliverable timeline.
# =============================================================================
make_roadmap <- function(p, file = file.path(FIG, "milestones.png")) {
  ms <- plan_milestones(p)
  ms <- ms[order(ms$date), ]
  ms$lvl <- rep(c(1, 1.7, -1, -1.7), length.out = nrow(ms))

  g <- ggplot(ms, aes(date, 0)) +
    geom_hline(yintercept = 0, color = "grey40") +
    geom_segment(aes(xend = date, y = 0, yend = lvl), color = "grey70") +
    geom_point(aes(color = deliverable), size = 3.5) +
    geom_text(aes(y = lvl, label = wrap(name, 28),
                  vjust = ifelse(lvl > 0, -0.25, 1.15)), size = 2.7) +
    scale_color_manual(values = c(`TRUE` = "#C62828", `FALSE` = "#1565C0"),
                       labels = c(`TRUE` = "Deliverable", `FALSE` = "Milestone"),
                       name = NULL) +
    scale_x_date(date_breaks = "6 months", date_labels = "%b %Y",
                 expand = expansion(mult = 0.06)) +
    coord_cartesian(ylim = c(-2.6, 2.6)) +
    labs(title = "DECODE — Milestones & Deliverables roadmap", x = NULL, y = NULL) +
    theme_minimal(base_size = 11) +
    theme(axis.text.y = element_blank(), axis.title.y = element_blank(),
          panel.grid = element_blank(), legend.position = "bottom",
          axis.line.x = element_line(color = "grey40"),
          plot.background  = element_rect(fill = "white", color = NA),
          panel.background = element_rect(fill = "white", color = NA))

  ggsave(file, g, width = 12, height = 5, dpi = 150, bg = "white")
  log_msg("wrote %s", file)
}

# =============================================================================
# 4. RISK MATRIX — probability x impact heatmap with risks placed.
# =============================================================================
make_risk <- function(p, file = file.path(FIG, "risk_matrix.png")) {
  r <- plan_risks(p)
  grid <- expand.grid(probability = 1:5, impact = 1:5)
  grid$score <- grid$probability * grid$impact

  r$key <- paste(r$probability, r$impact)
  r$idx <- ave(seq_len(nrow(r)), r$key, FUN = seq_along)
  r$cnt <- ave(seq_len(nrow(r)), r$key, FUN = length)
  r$px <- r$probability + (r$idx - (r$cnt + 1) / 2) * 0.18
  r$py <- r$impact

  cap <- paste(sprintf("%s: %s", r$id, r$name), collapse = "   |   ")

  g <- ggplot() +
    geom_tile(data = grid, aes(probability, impact, fill = score),
              color = "white") +
    scale_fill_gradient(low = "#2E7D32", high = "#C62828",
                        name = "Risk score") +
    geom_point(data = r, aes(px, py), size = 7, shape = 21,
               fill = "white", color = "black") +
    geom_text(data = r, aes(px, py, label = id), size = 3) +
    scale_x_continuous(breaks = 1:5, limits = c(0.5, 5.5), expand = c(0, 0)) +
    scale_y_continuous(breaks = 1:5, limits = c(0.5, 5.5), expand = c(0, 0)) +
    labs(title = "DECODE — Risk matrix",
         x = "Probability", y = "Impact", caption = wrap(cap, 110)) +
    coord_equal() +
    theme_minimal(base_size = 11) +
    theme(panel.grid = element_blank(),
          plot.caption = element_text(hjust = 0, size = 7),
          plot.background  = element_rect(fill = "white", color = NA),
          panel.background = element_rect(fill = "white", color = NA))

  ggsave(file, g, width = 9, height = 7.5, dpi = 150, bg = "white")
  log_msg("wrote %s", file)
}

# --- main --------------------------------------------------------------------
if (sys.nframe() == 0) {
  LOGCON <- file(file.path(LOGS, format(Sys.time(), "render_%Y%m%d_%H%M%S.log")), "w")
  on.exit(close(LOGCON))
  log_msg("Rendering DECODE plan visualizations from %s", PLAN)
  p <- read_plan(PLAN)
  make_gantt(p)
  make_wbs(p)
  make_roadmap(p)
  make_risk(p)
  log_msg("Done. Figures in %s", FIG)
}
