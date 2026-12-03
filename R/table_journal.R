# Internal helper for format = "html" in table_surv(), table_health() and
# table_ses(): a compact journal-style htmlTable built from the same cells as
# the markdown tables. Horizontal rules only, a short caption above, the note
# below the bottom rule, cells that never wrap, right-aligned numbers, bold
# section rows (Full sample, Sex, Race/ethnicity, Age) with indented strata.
#
#   cells    character matrix of estimates, one row per table row
#   row_lab  row labels (outcome / exposure names); all "" for one-row strata
#   grp      stratum label of each row (e.g. "Men")
#   sec      section label of each row ("Full sample", "Sex", ...)
#   header   column labels of the measures
journal_table = function(cells, row_lab, grp, sec, header, caption, note = NULL,
                         cgroup = NULL, n.cgroup = NULL, row_header = "Outcome") {

  two_col = any(nzchar(row_lab))
  n_lab = if (two_col) 2 else 1
  base = "white-space: nowrap; padding: 3px 10px;"
  ind1 = "padding-left: 22px;"

  lab = list(); val = list(); css = list()
  add = function(l, v, row_css = "", first_css = "") {
    lab[[length(lab) + 1]] <<- l
    val[[length(val) + 1]] <<- v
    css[[length(css) + 1]] <<- c(paste(base, row_css, first_css),
                                 rep(paste(base, row_css), length(l) + length(v) - 1))
  }
  blank = rep("", ncol(cells))
  rule = function(first) if (first) "" else "border-top: 1px solid #bbb;"
  bold = "font-weight: bold;"

  first = TRUE
  for (s in unique(sec)) {
    rs = which(sec == s)
    if (!two_col && length(rs) == 1 && grp[rs] == s) {
      # one-row section (the full sample in Table 1): the bold label carries the values
      add(s, cells[rs, ], rule(first), bold)
      first = FALSE
      next
    }
    add(c(s, rep("", n_lab - 1)), blank, rule(first), bold)
    first = FALSE
    for (g in unique(grp[rs])) {
      rr = rs[grp[rs] == g]
      for (i in seq_along(rr)) {
        r = rr[i]
        stratum = if (g == s || i > 1) "" else g
        if (two_col) {
          add(c(stratum, row_lab[r]), cells[r, ], "", ind1)
        } else {
          add(stratum, cells[r, ], "", ind1)
        }
      }
    }
  }

  x = cbind(do.call(rbind, lab), do.call(rbind, val))
  colnames(x) = NULL
  css.cell = do.call(rbind, css)
  align = paste(c(rep("l", n_lab), rep("r", ncol(cells))), collapse = "")
  head = c(if (two_col) c("Sample", row_header) else "Sample", header)

  if (!is.null(cgroup)) {
    if (is.null(n.cgroup)) n.cgroup = rep(1, length(cgroup))
    cgroup = c("", cgroup)
    n.cgroup = c(n_lab, n.cgroup)
  }
  if (!is.null(note)) {
    # width 0 / min-width 100%: the note wraps to the table's width instead of
    # widening the table
    note = paste0("<div style='width: 0; min-width: 100%; white-space: normal; ",
                  "font-size: 0.85em; line-height: 1.35; color: #333; padding-top: 4px;'>",
                  note, "</div>")
  }

  tab = htmlTable::addHtmlTableStyle(
    x,
    align = align,
    align.header = align,
    css.table = paste("border-collapse: collapse; font-family: Helvetica, Arial, sans-serif;",
                      "font-size: 13px; color: #111; background: #fff; margin: 0;"),
    css.header = "font-weight: bold; white-space: nowrap; padding: 4px 10px;",
    css.header.border_bottom = "border-bottom: 1px solid black;",
    css.cgroup = "font-weight: bold; white-space: nowrap; padding: 4px 10px 0 10px;",
    css.cell = css.cell,
    spacer.celltype = "skip",
    pos.caption = "top")
  tab = htmlTable::htmlTable(tab, header = head, rnames = FALSE,
                             cgroup = cgroup, n.cgroup = n.cgroup,
                             caption = paste0("<span style='font-weight: bold; color: #111;'>", caption, "</span>"),
                             tfoot = note)

  # draw the rules in black (htmlTable uses grey)
  tab[1] = gsub("solid grey", "solid black", tab[1], fixed = TRUE)
  tab
}
