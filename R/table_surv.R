# Cox fits for each measure, returned as numbers
surv_fit = function(dat, agevar, covar) {
  do.call(rbind, lapply(agevar, function(v) {
    form = formula(paste0("survival::Surv(time,status)~", v, "+", paste(covar, collapse = "+")))
    s = summary(survival::coxph(form, data = dat))
    data.frame(measure = v, estimate = s$conf.int[1, 1], lower = s$conf.int[1, 3],
               upper = s$conf.int[1, 4], n = s$n)
  }))
}

#' BioAge coefficients in the table are hazard ratios estimated from Cox proportional hazard regressions. KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA). These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample so that effect-sizes are  denominated in terms of a sex-specific 1 SD unit increase in biological age advancement. Models included covariates for chronological age and sex.
#'
#' @title table_surv
#' @description Associations of biological aging measures with mortality.
#' @param data A dataset with projected biological aging measures for analysis.
#' @param agevar A character vector indicating the names of the biological aging measures.
#' @param label A character vector indicating the labels of the biological aging measures.
#' @param format Output format: "html" (default; compact journal-style
#'   htmlTables) or "markdown" (compact pipe tables that render on GitHub and in
#'   R Markdown and can be copied as text; use the chunk option
#'   results = "asis"). Both have Full sample / Sex / Race/ethnicity / Age
#'   section rows.
#' @param cgroup Optional column-spanner labels over the measure columns
#'   (format = "html" only), e.g. c("Original", "Modified", "Homeostatic dysregulation").
#' @param n.cgroup Number of measure columns under each \code{cgroup} label,
#'   e.g. c(2, 2, 2).
#' @return A list with two elements: \code{table}, the hazard ratios (Table 1), and \code{n}, the number of participants in each model (Table 1.1).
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
#' table1 = table_surv(data,
#'                     agevar = c("kdm_advance0","phenoage_advance0",
#'                                "kdm_advance","phenoage_advance",
#'                                "hd","hd_log"),
#'                     label = c("KDM\nBiological Age\nAdvancement",
#'                     "Levine\nPhenotypic Age\nAdvancement",
#'                     "Modified-KDM\nBiological Age\nAdvancement",
#'                     "Modified-Levine\nPhenotypic Age\nAdvancement",
#'                     "Homeostatic\nDysregulation",
#'                     "Log\nHomeostatic\nDysregulation"))
#'
#' table1$table
#' table1$n
#' }
#'
#' @export
#' @import dplyr
#' @import survival
#' @import htmlTable


table_surv = function (data, agevar, label, format = c("html", "markdown"),
                       cgroup = NULL, n.cgroup = NULL) {

  format = match.arg(format)

  surv_note = paste(
    "BioAge coefficients in the table are hazard ratios estimated from Cox proportional hazard regressions.",
    "KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA).",
    "These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample so that effect-sizes are denominated in terms of a sex-specific 1 SD unit increase in biological age advancement.",
    "Models included covariates for chronological age and sex.",
    "The original KDM Biological Age algorithm was projected onto data from NHANES 2007-2010 only because other NHANES IV waves did not include spirometry measurements.",
    "The original Levine Phenotypic Age algorithm was projected onto data from NHANES 1999-2010 and 2015-2018 only because the intervening waves did not include CRP measurements and mortality follow-up (2019 linked mortality file) is not available for NHANES 2021-2023.")

  dat = data %>%
    group_by(gender) %>%
    mutate_at(vars(all_of(agevar)), list(~scale(.))) %>%
    ungroup() %>%
    mutate(gender = as.factor(gender))

  dat_gender = split(dat, dat$gender)
  dat_race = split(dat, dat$race)
  fits = c(list(surv_fit(dat, agevar, c("age", "gender"))),
           lapply(dat_gender, surv_fit, agevar = agevar, covar = "age"),
           lapply(dat_race, surv_fit, agevar = agevar, covar = c("age", "gender")),
           list(surv_fit(dat[dat$age <= 65, ], agevar, c("age", "gender"))))
  hr = do.call(rbind, lapply(fits, function(f) fmt_ci(f$estimate, f$lower, f$upper)))
  nn = do.call(rbind, lapply(fits, function(f) fmt_n(f$n)))
  grp = c("Full sample", label_gender(names(dat_gender)), label_race(names(dat_race)), "65 and younger")
  sec = md_sections(length(dat_gender), length(dat_race), 1)
  header = md_label(label)
  lab = rep("", length(grp))
  caption = "Table 1. Hazard ratio (95% CI) for mortality per 1 SD of each biological aging measure"

  cap_n = "Table 1.1. Sample sizes for the models in Table 1"

  if (format == "markdown") {
    return(list(table = as_bioage_md(md_grouped(hr, lab, grp, sec, c("", header)), caption = caption, note = surv_note),
                n = as_bioage_md(md_grouped(nn, lab, grp, sec, c("", header)), caption = cap_n)))
  }

  list(table = journal_table(hr, lab, grp, sec, header, caption = caption, note = surv_note,
                             cgroup = cgroup, n.cgroup = n.cgroup),
       n = journal_table(nn, lab, grp, sec, header, caption = cap_n,
                         cgroup = cgroup, n.cgroup = n.cgroup))
}
