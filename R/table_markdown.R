# Internal helpers for format = "markdown" in table_surv(), table_health()
# and table_ses(). They build compact pipe tables that render well on GitHub
# (README.md) and in R Markdown documents: one line per row, estimates with
# their 95% CI on one line, and bold section headers (Sex, Race/ethnicity,
# Age) above the strata.

# "1.48 (1.37, 1.61)" with two decimals
fmt_ci = function(est, lower, upper) {
  r = function(v) round(v, 2) + 0  # + 0 turns -0 into 0, avoiding "-0.00"
  out = sprintf("%.2f (%.2f, %.2f)", r(est), r(lower), r(upper))
  out[is.na(est)] = "-"
  out
}

# Format a column of sample sizes with thousands separators; keep "-"
fmt_n = function(x) {
  num = suppressWarnings(as.numeric(as.character(x)))
  out = as.character(x)
  out[!is.na(num)] = format(num[!is.na(num)], big.mark = ",", trim = TRUE)
  out
}

# Column labels: collapse line breaks used for the HTML tables / plots
md_label = function(label) gsub("\\s*\n\\s*", " ", label)

# Render a character matrix as a pipe table
md_pipe = function(m, header) {
  esc = function(x) gsub("|", "\\|", x, fixed = TRUE)
  line = function(x) paste0("| ", paste(esc(x), collapse = " | "), " |")
  align = paste0("|:--|", paste(rep("--:", length(header) - 1), collapse = "|"), "|")
  # body cells: non-breaking spaces so each estimate stays on one line
  m[] = gsub(" ", "\u00a0", m, fixed = TRUE)
  c(line(header), align, apply(m, 1, line))
}

# Keep a first-column label on one line: spaces become non-breaking spaces
# and a word joiner follows "/" and "-" so browsers cannot wrap there
md_nobreak = function(x) {
  x = gsub(" ", "\u00a0", x, fixed = TRUE)
  gsub("([/-])", "\\1\u2060", x)
}

# Build a grouped pipe table.
#   cells   character matrix, one row per table row (no row-label column)
#   row_lab row labels (e.g. outcome names); "" for one-row strata
#   grp     stratum label of each row (e.g. "Men")
#   sec     section label of each row ("Full sample", "Sex", ...)
# A stratum whose label equals its section label (the full sample) has no
# subheader: its rows sit directly under the bold section row, or, for a
# single unlabelled row, the bold section label carries the values itself.
md_grouped = function(cells, row_lab, grp, sec, header) {
  ind = strrep("\u00a0", 4)
  blank = rep("", ncol(cells))
  bold = function(x) paste0("**", md_nobreak(x), "**")
  it = function(x) paste0("*", md_nobreak(x), "*")
  lab = function(x, lvl) paste0(strrep(ind, lvl), md_nobreak(x))
  out = list()
  add = function(x) out[[length(out) + 1]] <<- x
  for (s in unique(sec)) {
    rs = which(sec == s)
    if (length(rs) == 1 && grp[rs] == s && !nzchar(row_lab[rs])) {
      add(c(bold(s), cells[rs, ]))
      next
    }
    add(c(bold(s), blank))
    for (g in unique(grp[rs])) {
      rr = rs[grp[rs] == g]
      if (g == s) {
        for (r in rr) add(c(lab(row_lab[r], 1), cells[r, ]))
      } else if (length(rr) == 1 && !nzchar(row_lab[rr])) {
        add(c(lab(g, 1), cells[rr, ]))
      } else {
        add(c(paste0(ind, it(g)), blank))
        for (r in rr) add(c(lab(row_lab[r], 2), cells[r, ]))
      }
    }
  }
  md_pipe(do.call(rbind, out), header)
}

# Section label for each stratum group: full sample, sex, race, age
md_sections = function(n_gender, n_race, n_age) {
  c("Full sample", rep("Sex", n_gender), rep("Race/ethnicity", n_race), rep("Age", n_age))
}

# Wrap lines (and an optional caption) as a printable markdown object
as_bioage_md = function(lines, caption = NULL, note = NULL) {
  txt = lines
  if (!is.null(caption)) txt = c(paste0("**", caption, "**"), "", txt)
  if (!is.null(note)) txt = c(txt, "", paste0("*", gsub("\\s+", " ", trimws(note)), "*"))
  structure(paste(txt, collapse = "\n"), class = "bioage_md")
}

#' Print a markdown table produced by the table_* functions
#'
#' Tables made with \code{format = "markdown"} print as plain markdown text.
#' In an R Markdown document use the chunk option \code{results = "asis"} so
#' the table is rendered.
#' @param x A \code{bioage_md} object.
#' @param ... Not used.
#' @return \code{x}, invisibly.
#' @export
print.bioage_md = function(x, ...) {
  cat("\n", unclass(x), "\n\n", sep = "")
  invisible(x)
}
