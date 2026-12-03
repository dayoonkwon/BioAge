ses_res = function (dat, agevar, exposure, covar, label) {

  covars = paste(covar, collapse = "+")

  res = dat %>%
    select(all_of(agevar), all_of(exposure), all_of(covar)) %>%
    tidyr::pivot_longer(all_of(agevar), names_to = "y", values_to = "yvalue") %>%
    mutate(y = factor(y, levels = agevar)) %>%
    tidyr::pivot_longer(all_of(exposure), names_to = "x", values_to = "xvalue") %>%
    group_by(y, x) %>%
    na.omit() %>%
    do(broom::tidy(lm(paste("yvalue~xvalue+", covars), data =.))) %>%
    filter(term == "xvalue") %>%
    mutate(estimate = fmt_ci(estimate, estimate - 1.96 * std.error, estimate + 1.96 * std.error)) %>%
    select(y, x, estimate) %>%
    tidyr::spread(y,estimate) %>%
    ungroup()

  match=match(exposure, res$x)

  table=res[match,] %>%
    mutate(x = exposure) %>%
    mutate_at(vars(all_of(agevar)), list(~replace(., is.na(.), "-")))

  return(table)

}

ses_n = function (dat, agevar, exposure, covar, label) {

  n = dat %>%
    select(all_of(agevar), all_of(exposure), all_of(covar)) %>%
    tidyr::pivot_longer(all_of(agevar), names_to = "y", values_to = "yvalue") %>%
    mutate(y = factor(y, levels = agevar)) %>%
    tidyr::pivot_longer(all_of(exposure), names_to = "x", values_to = "xvalue") %>%
    group_by(y, x) %>%
    na.omit() %>%
    summarise(n = length(which(!is.na(yvalue)))) %>%
    tidyr::spread(y,n) %>%
    ungroup()

  match = match(exposure, n$x)

  n = n[match,] %>%
    mutate(x = exposure) %>%
    mutate_at(vars(all_of(agevar)), list(~replace(., is.na(.), "-")))

  return(n)

}



#' Coefficients are from linear regressions of biological aging measures on measures of socioeconomic circumstances. KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA). These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample. Socioeconomic circumstances measures were standardized to M=0, SD=1 for analysis so that effect-sizes are denominated in terms of a 1 SD unit improvement in socioeconomic circumstances.
#'
#' @title table_ses
#' @description Associations of socioeconomic circumstances measures with measures of biological aging.
#' @param data A dataset with projected biological aging measures for analysis.
#' @param agevar A character vector indicating the names of the biological aging measures.
#' @param exposure A character vector indicating the name of the socioeconomic circumstances.
#' @param label A character vector indicating the labels of the biological aging measures.
#' @param format Output format: "html" (default; compact journal-style
#'   htmlTables) or "markdown" (compact pipe tables that render on GitHub and in
#'   R Markdown and can be copied as text; use the chunk option
#'   results = "asis"). Both have Full sample / Sex / Race/ethnicity / Age
#'   section rows.
#' @param exposure_label Optional row labels for the exposures, named by
#'   exposure (e.g. c(edu = "Education")) or in the order of \code{exposure}.
#'   Defaults to the variable names.
#' @param cgroup Optional column-spanner labels over the measure columns
#'   (format = "html" only), e.g. c("Original", "Modified", "Homeostatic dysregulation").
#' @param n.cgroup Number of measure columns under each \code{cgroup} label,
#'   e.g. c(2, 2, 2).
#' @return The result is a list with two elements (table and  n). The regression table can be drawn by typing 'table'. The sample size table can be drawn by typing 'n'.
#' @note Chronological age, gender, and race/ethnicity variables need to be named "age", "gender", and "race".
#' @examples
#' \donttest{
#' bm = c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc")
#' hd = hd_nhanes(biomarkers = bm)
#' kdm = kdm_nhanes(biomarkers = bm)
#' phenoage = phenoage_nhanes(biomarkers = c("albumin_gL","alp","lncrp","totchol","lncreat_umol",
#'                                           "hba1c","sbp","bun","uap","lymph","mcv","wbc"))
#' data = merge(merge(hd$data, kdm$data), phenoage$data)
#'
#' table3 = table_ses(data,
#'                    agevar = c("kdm_advance0","phenoage_advance0",
#'                                "kdm_advance","phenoage_advance",
#'                                "hd","hd_log"),
#'                    exposure = c("edu","annual_income","poverty_ratio"),
#'                    label = c("KDM\nBiological Age\nAdvancement",
#'                              "Levine\nPhenotypic Age\nAdvancement",
#'                              "Modified-KDM\nBiological Age\nAdvancement",
#'                              "Modified-Levine\nPhenotypic Age\nAdvancement",
#'                              "Homeostatic\nDysregulation",
#'                              "Log\nHomeostatic\nDysregulation"))
#'
#' table3$table
#' table3$n
#' }
#'
#' @export
#' @import dplyr
#' @import tidyr
#' @import broom
#' @import htmlTable

table_ses = function (data, agevar, exposure, label, format = c("html", "markdown"),
                       exposure_label = NULL, cgroup = NULL, n.cgroup = NULL) {

  format = match.arg(format)

  dat = data %>%
    mutate_at(vars(all_of(exposure)), list(~scale(.))) %>%
    group_by(gender) %>%
    mutate_at(vars(all_of(agevar)), list(~scale(.))) %>%
    ungroup() %>%
    mutate(gender = as.factor(gender),
           age_cat = ifelse(age>=20&age<40,1,
                            ifelse(age>=40&age<60,2,
                                   ifelse(age>=60&age<=80,3,"NA"))))

  #full sample
  table1 = ses_res(dat, agevar, exposure, covar = c("age", "gender"), label)
  n1 = ses_n(dat, agevar, exposure, covar = c("age", "gender"), label)

  #gender stratification
  dat_gender = split(dat, dat$gender)
  table2 = lapply(dat_gender, function(x) ses_res(x, agevar, exposure, covar = "age", label))
  table2 = do.call("rbind", table2)

  n2 = lapply(dat_gender, function(x) ses_n(x, agevar, exposure, covar = "age", label))
  n2 = do.call("rbind", n2)

  #race stratification
  dat_race = split(dat, dat$race)
  table3 = lapply(dat_race, function(x) ses_res(x, agevar, exposure, covar = c("age","gender"), label))
  table3 = do.call("rbind", table3)

  n3 = lapply(dat_race, function(x) ses_n(x, agevar, exposure, covar = c("age","gender"), label))
  n3 = do.call("rbind", n3)

  #age stratification
  dat_age = split(dat, dat$age_cat)
  dat_age$'NA' = NULL
  table4 = lapply(dat_age, function(x) ses_res(x, agevar, exposure, covar = c("age","gender"), label))
  table4 = do.call("rbind", table4)

  n4 = lapply(dat_age, function(x) ses_n(x, agevar, exposure, covar = c("age","gender"), label))
  n4 = do.call("rbind", n4)

  #combine tables
  table = rbind(table1, table2, table3, table4)
  n = rbind(n1, n2, n3, n4)

  k = length(exposure)

  table_cap = "Table 3. Associations of socioeconomic circumstances measures with measures of biological aging.
                               Coefficients are from linear regressions of biological aging measures on measures of socioeconomic circumstances.
                               KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA).
                               These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample.
                               Socioeconomic circumstances measures were standardized to M=0, SD=1 for analysis so that effect-sizes are denominated in terms of a 1 SD unit improvement in socioeconomic circumstances.
                               Models included covariates for chronological age and sex. The original KDM Biological Age algorithm was projected onto data from NHANES 2007-2010 only because other NHANES IV waves did not include spirometry measurements.
                               The original Levine Phenotypic Age algorithm was projected onto data from NHANES 1999-2010 and 2015-2023 only because the intervening waves did not include CRP measurements."

  sec = rep(md_sections(length(dat_gender), length(dat_race), length(dat_age)), each = k)
  grp = rep(c("Full sample", label_gender(names(dat_gender)), label_race(names(dat_race)),
              sub("^Age ", "", label_agecat(names(dat_age)))), each = k)
  header = md_label(label)
  cells = matrix(as.character(as.matrix(table[, -1])), nrow = nrow(table))
  ncells = matrix(fmt_n(as.matrix(n[, -1])), nrow = nrow(n))
  rows = rep(row_labels(exposure, exposure_label), times = nrow(table) / k)
  note = sub("^Table 3\\.[^.]*\\.\\s*", "", gsub("\\s+", " ", table_cap))
  cap = "Table 3. \u03b2 (95% CI) for biological aging measures per 1 SD improvement in socioeconomic circumstances"
  cap_n = "Table 3.1. Sample sizes for the models in Table 3"

  if (format == "markdown") {
    return(list(table = as_bioage_md(md_grouped(cells, rows, grp, sec, c("", header)), caption = cap, note = note),
                n = as_bioage_md(md_grouped(ncells, rows, grp, sec, c("", header)), caption = cap_n)))
  }

  list(table = journal_table(cells, rows, grp, sec, header, caption = cap, note = note,
                             cgroup = cgroup, n.cgroup = n.cgroup, row_header = "Exposure"),
       n = journal_table(ncells, rows, grp, sec, header, caption = cap_n,
                         cgroup = cgroup, n.cgroup = n.cgroup, row_header = "Exposure"))

}
