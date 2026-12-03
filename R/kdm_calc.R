#build a formula
form = function(y,x){
  return(as.formula(paste0(y,'~',x)))
}

#get effects from linear models on biomarkers
get_effs = function(mod){
  m = summary(mod)
  res = data.frame(q=coef(mod)['(Intercept)'],k=coef(mod)[2],s=NA,r=NA)
  if('glm' %in% attr(mod,'class')){
    #sd of residuals is the RMSE
    res$s = sd(mod$residuals)
    #calculate s=pseudo r-squared
    res$r = 1-(mod$deviance/mod$null.deviance)
  }else{
    res$s = m$sigma
    res$r = m$r.squared
  }

  return(res)
}

#' Projecting KDM algorithm onto new data.
#'
#' @title kdm_calc
#' @description Project KDM algorithm onto new data.
#' @param data A projection dataset.
#' @param biomarkers A character vector indicating the names of the biomarkers included in the KDM Biological Age algorithm.
#' @param fit An S3 object for model fit. If the value is NULL, then the parameters to use for training KDM Biological Age are calculated.
#' @param s_ba2 A particular fit parameter. Advanced users can modify this parameter to control the variance of KDM Biological Age. If left NULL, it is estimated from people with all biomarkers observed.
#' @param max_missing The largest number of missing biomarkers allowed for a person to be scored. People with more missing biomarkers get \code{NA}. The default, 0, scores complete cases only. With a larger value, KDM for a person with missing biomarkers is computed from the biomarkers they have (both sums in the KDM equation run over the observed biomarkers only). A message reports how many rows were set to \code{NA}.
#' @details The biomarker-on-age regressions use all available rows for each biomarker. The variance parameter \code{s_ba2} is estimated from complete cases only.
#' @return An object of class "kdm". This object is a list with two elements (data and fit). The dataset can be drawn by typing 'data'. The model can be drawn by typing 'fit'.
#' @examples
#' \donttest{
#' #Train using the NHANES III
#' train = kdm_calc(NHANES3,
#'                  biomarkers = c("fev","sbp","totchol","hba1c","albumin",
#'                  "creat","lncrp","alp","bun"))
#'
#' #Project into the NHANES IV
#' kdm = kdm_calc(NHANES4,
#'                biomarkers = c("fev","sbp","totchol","hba1c","albumin",
#'                "creat","lncrp","alp","bun"),
#'                fit = train$fit,
#'                s_ba2 = train$fit$s_ba2)
#'
#' #Extract KDM dataset
#' data = kdm$data
#'
#' }
#'
#' @export
#' @import dplyr
#' @import survey


kdm_calc = function (data, biomarkers, fit = NULL, s_ba2 = NULL, max_missing = 0) {

  dat = as.data.frame(data); rm(data)
  bm = biomarkers; rm(biomarkers)

  if (length(max_missing) != 1 || is.na(max_missing) || max_missing < 0)
    stop("max_missing must be a single number >= 0")

  if (is.null(fit)) {

    design=survey::svydesign(id=~1,weights=~1,data=dat)

    #biomarker-on-age regressions use all available rows for each biomarker
    lm_age = lapply(bm,function(marker){
      survey::svyglm(form(marker,"age"),
             design=design,
             family=gaussian())
    })


    agev = do.call(rbind,lapply(lm_age,get_effs)) %>%
      mutate(bm = bm,
             r1=abs((k/s)*sqrt(r)),
             r2=abs(k/s),
             n2=(k/s)^2); rm(lm_age)

    age_range = range(dat$age, na.rm = TRUE)
    rchar = sum(agev$r1)/sum(agev$r2)
    s_r = ((1-(rchar^2))/(rchar^2))*(((age_range[2]-age_range[1])^2)/(12*nrow(agev)))

  }

  else {

    agev = fit$lm_age
    s_r = fit$s_r

  }

  #per-biomarker terms (x - q) * k / s^2
  ev = agev[match(bm, agev$bm), ]
  if (anyNA(ev$bm)) stop("biomarkers not found in fit: ", paste(bm[is.na(ev$bm)], collapse = ", "))
  x = as.matrix(dat[, bm, drop = FALSE])
  n1 = sweep(sweep(x, 2, ev$q), 2, ev$k/(ev$s^2), "*")

  #sums over each person's observed biomarkers only (numerator and denominator)
  obs_mask = !is.na(n1)
  BA_nmiss = rowSums(!obs_mask)
  BAe_n = rowSums(n1, na.rm = TRUE)
  BAe_d = as.vector(obs_mask %*% ev$n2)
  BA_e = BAe_n/BAe_d

  #s2: variance of BA_E - CA among complete cases
  complete = BA_nmiss == 0 & !is.na(dat$age)
  s2 = stats::var(BA_e[complete] - dat$age[complete])

  if (is.null(s_ba2)) {

    s_ba2 = s2 - s_r

  }

  scored = BA_nmiss <= max_missing & !is.na(dat$age)
  nobs = sum(scored)

  dat$kdm = (BAe_n + (dat$age/s_ba2))/(BAe_d + (1/s_ba2))
  dat$kdm[!scored] = NA
  dat$kdm_advance = dat$kdm - dat$age

  n_excl = sum(!scored)
  if (n_excl > 0) {
    message("kdm_calc: ", n_excl, " of ", nrow(dat), " rows set to NA (more than ",
            max_missing, " of ", length(bm), " biomarkers missing, or age missing).")
  }

  fit = list(lm_age = agev, s_r = s_r, s_ba2 = s_ba2, s2 = s2, nobs = nobs)

  kdm = list(data = dat, fit = fit)
  class(kdm) = append(class(kdm), "kdm")
  return(kdm)

}
