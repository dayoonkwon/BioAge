# Internal helpers: map stratum codes to display labels by value (not by
# position), so labels stay correct whatever the coding or sort order.
# Unknown codes are shown as their raw value.
label_gender = function(x) {
  x = as.character(x)
  key = toupper(trimws(x))
  out = x
  out[key %in% c("1", "M", "MALE", "MAN", "MEN")] = "Men"
  out[key %in% c("2", "F", "FEMALE", "WOMAN", "WOMEN")] = "Women"
  out
}

label_race = function(x) {
  x = as.character(x)
  out = x
  out[trimws(x) == "1"] = "White"
  out[trimws(x) == "2"] = "Black"
  out[trimws(x) == "3"] = "Hispanic/other"
  out
}

label_agecat = function(x) {
  x = as.character(x)
  lab = c("1" = "Age 20-39", "2" = "Age 40-59", "3" = "Age 60-80")
  out = x
  out[x %in% names(lab)] = lab[x[x %in% names(lab)]]
  out
}

health_res = function (dat, agevar, outcome, covar, label, style = "html") {

  covars = paste(covar, collapse = "+")

  res = dat %>%
    select(all_of(agevar), all_of(outcome), all_of(covar))%>%
    tidyr::pivot_longer(all_of(outcome), names_to = "y", values_to = "yvalue") %>%
    tidyr::pivot_longer(all_of(agevar), names_to = "x", values_to = "xvalue") %>%
    mutate(x = factor(x, levels = agevar, labels = label)) %>%
    group_by(y, x) %>%
    na.omit() %>%
    do(broom::tidy(lm(paste("yvalue~xvalue+", covars), data =.))) %>%
    filter(term == "xvalue") %>%
    mutate(estimate = if (style == "html") paste(round(estimate, 2), " (", round(estimate - 1.96 * std.error, 2), ", ", round(estimate + 1.96 * std.error, 2), ")", sep = "") else fmt_ci(estimate, estimate - 1.96 * std.error, estimate + 1.96 * std.error)) %>%
    select(y, x, estimate) %>%
    tidyr::spread(x,estimate) %>%
    ungroup()

  match = match(outcome, res$y)

  table = res[match,] %>%
    mutate(y = outcome) %>%
    mutate_at(vars(all_of(label)), list(~replace(., is.na(.), "-")))

  return(table)

}

health_n = function (dat, agevar, outcome, covar, label) {

  n = dat %>%
    select(all_of(agevar), all_of(outcome), all_of(covar))%>%
    tidyr::pivot_longer(all_of(outcome), names_to = "y", values_to = "yvalue") %>%
    tidyr::pivot_longer(all_of(agevar), names_to = "x", values_to = "xvalue") %>%
    mutate(x = factor(x, levels = agevar, labels = label)) %>%
    group_by(y, x) %>%
    na.omit() %>%
    summarise(n = length(which(!is.na(yvalue)))) %>%
    tidyr::spread(x,n) %>%
    ungroup()

  match = match(outcome, n$y)

  n = n[match,] %>%
    mutate(y = outcome) %>%
    mutate_at(vars(all_of(label)), list(~replace(., is.na(.), "-")))

  return(n)

}


#' Coefficients are from linear regressions of healthspan-related characteristics on biological aging measures. Outcome variables were standardized to have M=0, SD=1 for analysis. KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA). These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample so that effect-sizes are denominated in terms of a sex-specific 1 SD unit increase in biological age advancement. Models included covariates for chronological age and sex.
#'
#' @title table_health
#' @description Associations of biological aging measures with healthspan-related characteristics.
#' @param data A dataset with projected biological aging measures for analysis.
#' @param agevar A character vector indicating the names of the biological aging measures.
#' @param outcome A character vector indicating the name of the healthspan-related characteristics.
#' @param label A character vector indicating the labels of the biological aging measures.
#' @param format Output format: "html" (default; htmlTables) or "markdown"
#'   (compact pipe tables with Sex / Race/ethnicity / Age section headers that
#'   render on GitHub and in R Markdown; use the chunk option results = "asis").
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
#' table2 = table_health(data,
#'                       agevar = c("kdm_advance0","phenoage_advance0",
#'                                "kdm_advance","phenoage_advance",
#'                                "hd","hd_log"),
#'                       outcome = c("health","adl","lnwalk","grip_scaled"),
#'                       label = c("KDM\nBiological Age\nAdvancement",
#'                                 "Levine\nPhenotypic Age\nAdvancement",
#'                                 "Modified-KDM\nBiological Age\nAdvancement",
#'                                 "Modified-Levine\nPhenotypic Age\nAdvancement",
#'                                 "Homeostatic\nDysregulation",
#'                                 "Log\nHomeostatic\nDysregulation"))
#'
#' table2$table
#' table2$n
#' }
#'
#' @export
#' @import dplyr
#' @import tidyr
#' @import broom
#' @import htmlTable

table_health = function (data, agevar, outcome, label, format = c("html", "markdown")) {

  format = match.arg(format)

  dat = data %>%
    mutate_at(vars(all_of(outcome)), list(~scale(.))) %>%
    group_by(gender) %>%
    mutate_at(vars(all_of(agevar)), list(~scale(.))) %>%
    ungroup() %>%
    mutate(gender = as.factor(gender),
           age_cat = ifelse(age>=20&age<40,1,
                            ifelse(age>=40&age<60,2,
                                   ifelse(age>=60&age<=80,3,"NA"))))

  #full sample
  table1 = health_res(dat, agevar, outcome, covar = c("age", "gender"), label, style = format)
  n1 = health_n(dat, agevar, outcome, covar = c("age", "gender"), label)

  #gender stratification
  dat_gender = split(dat, dat$gender)
  table2 = lapply(dat_gender, function(x) health_res(x, agevar, outcome, covar = "age", label, style = format))
  table2 = do.call("rbind", table2)

  n2 = lapply(dat_gender, function(x) health_n(x, agevar, outcome, covar = "age", label))
  n2 = do.call("rbind", n2)

  #race stratification
  dat_race = split(dat, dat$race)
  table3 = lapply(dat_race, function(x) health_res(x, agevar, outcome, covar = c("age","gender"), label, style = format))
  table3 = do.call("rbind", table3)

  n3 = lapply(dat_race, function(x) health_n(x, agevar, outcome, covar = c("age","gender"), label))
  n3 = do.call("rbind", n3)

  #age stratification
  dat_age = split(dat, dat$age_cat)
  dat_age$'NA' = NULL
  table4 = lapply(dat_age, function(x) health_res(x, agevar, outcome, covar = c("age","gender"), label, style = format))
  table4 = do.call("rbind", table4)

  n4 = lapply(dat_age, function(x) health_n(x, agevar, outcome, covar = c("age","gender"), label))
  n4 = do.call("rbind", n4)

  #combine tables
  table = rbind(table1, table2, table3, table4)
  n = rbind(n1, n2, n3, n4)

  #row-group labels and counts, computed from the strata actually present
  k = length(outcome)
  rgroup = c("Full Sample", label_gender(names(dat_gender)),
             label_race(names(dat_race)), label_agecat(names(dat_age)))
  n.rgroup = rep(k, length(rgroup))
  n.tspanner = k * c(1, length(dat_gender), length(dat_race), length(dat_age))
  align = strrep("l", ncol(table) - 1)

  table_cap = "Table 2. Associations of biological aging measures with healthspan-related characteristics.
                       Coefficients are from linear regressions of healthspan-related characteristics on biological aging measures.
                       Outcome variables were standardized to have M=0, SD=1 for analysis.
                       Standardization was performed separately for men and women in the case of grip strength.
                       Walk speed was log transformed prior to standardization to reduce skew.
                       KDM Biological Age and Levine Phenotypic Age measures were differenced from chronological age for analysis (i.e. values = BA-CA).
                       These differenced values were then standardized to have M=0, SD=1 separately for men and women within the analysis sample so that effect-sizes are denominated in terms of a sex-specific 1 SD unit increase in biological age advancement.
                       Models included covariates for chronological age and sex.
                       The original KDM Biological Age algorithm (left-most column) was projected onto data from NHANES 2007-2010 only because other NHANES IV waves did not include spirometry measurements.
                       The original Levine Phenotypic Age algorithm (second column from left) was projected onto data from NHANES 1999-2010 and 2015-2023 only because the intervening waves did not include CRP measurements.
                       Walk speed was measured only in NHANES 1999-2002 and is available only for participants aged 50 and older.
                       Grip strength was measured only in NHANES 2011-2014."

  if (format == "markdown") {
    sec = rep(md_sections(length(dat_gender), length(dat_race), length(dat_age)), each = k)
    grp = rep(c("Full sample", label_gender(names(dat_gender)), label_race(names(dat_race)),
                sub("^Age ", "", label_agecat(names(dat_age)))), each = k)
    header = c("", md_label(label))
    cells = matrix(as.character(as.matrix(table[, -1])), nrow = nrow(table))
    ncells = matrix(fmt_n(as.matrix(n[, -1])), nrow = nrow(n))
    rows = as.character(table[["y"]])
    note = sub("^Table 2\\.[^.]*\\.\\s*", "", gsub("\\s+", " ", table_cap))
    return(list(table = as_bioage_md(md_grouped(cells, rows, grp, sec, header), caption = "Table 2. Associations of biological aging measures with healthspan-related characteristics: linear regression coefficient (95% CI)", note = note),
                n = as_bioage_md(md_grouped(ncells, rows, grp, sec, header), caption = "Table 2.1. Sample sizes for the regressions in Table 2")))
  }

  #make final table
  table = htmlTable::htmlTable(table[,-1],
                       rnames = table$y,
                       align = align,
                       rgroup = rgroup,
                       n.rgroup = n.rgroup,
                       tspanner = c("b (95% CI)",
                                    "Stratified by Gender",
                                    "Stratified by Race",
                                    "Stratified by Age"),
                       n.tspanner = n.tspanner,
                       css.rgroup = "font-weight: 900; text-align: left; font-size: 0.77em;",
                       css.tspanner = "font-weight: 900; text-align: center; font-size: 0.77em;",
                       css.cell = rbind(rep("width: 600px; font-size: 0.77em;", times=ncol(table)),
                                        matrix("width: 600px; font-size: 0.77em;", ncol=ncol(table), nrow=nrow(table))),
                       caption = table_cap)

  n = htmlTable::htmlTable(n[,-1],
                           rnames = n$y,
                           align = align,
                           rgroup = rgroup,
                           n.rgroup = n.rgroup,
                           tspanner = c("n",
                                        "Stratified by Gender",
                                        "Stratified by Race",
                                        "Stratified by Age"),
                           n.tspanner = n.tspanner,
                           css.rgroup = "font-weight: 900; text-align: left; font-size: 0.8em;",
                           css.tspanner = "font-weight: 900; text-align: center; font-size: 0.8em;",
                           css.cell = rbind(rep("width: 600px; font-size: 0.8em;", times=ncol(n)),
                                            matrix("width: 600px; font-size: 0.8em;", ncol=ncol(n), nrow=nrow(n))),
                           caption = "Table 2.1. Sample sizes for regression in Table 2.
                       Coefficients are from linear regressions of healthspan-related characteristics on biological aging measures.")

  result = list(table = table, n = n)

  return(result)


}
