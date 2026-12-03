#' @keywords internal
#' @importFrom stats as.formula coef cor formula lm na.omit sd var gaussian
#' @importFrom graphics abline axis box layout par rect text
#' @importFrom grDevices colorRamp densCols hcl.colors rgb
#' @importFrom utils combn tail
#' @importFrom KernSmooth bkde2D
"_PACKAGE"

## Column names used inside dplyr/tidyr pipelines (non-standard evaluation)
utils::globalVariables(c(
  ".", "BA_eo", "NHANES3", "NHANES4", "age", "albumin", "albumin_gL", "alp", "bap",
  "basopa", "bmi", "bun", "cadmium", "cor_zlim", "creat", "creat_umol", "crp",
  "crp_cat", "cyst", "dbp", "eosnpa", "estimate", "fev", "fev_1000", "gender", "ggt",
  "glucose", "glucose_fasting", "glucose_mmol", "hba1c", "hdl", "insulin", "k", "ldl",
  "lnalp", "lnbun", "lncreat", "lncreat_umol", "lncrp", "lnhba1c", "lnuap", "lymph",
  "mcv", "meanbp", "measure", "method", "monopa", "neut", "pregnant", "pulse", "r",
  "rbc", "rdw", "s", "sampleID", "sbp", "std.error", "term", "totchol", "trig", "ttbl",
  "uap", "vitaminA", "vitaminB12", "vitaminC", "vitaminE", "wbc", "x", "y", "yvalue"))
