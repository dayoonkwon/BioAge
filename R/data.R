#' NHANES III (1988-1994) analysis dataset
#'
#' Participants aged 20 and older from the third National Health and Nutrition
#' Examination Survey, with demographics, physical measures, blood chemistry,
#' linked mortality follow-up, and the original KDM biological age and Levine
#' phenotypic age. Used as the training sample for \code{kdm_nhanes()},
#' \code{phenoage_nhanes()} and (via \code{NHANES3_HDTrain}) \code{hd_nhanes()}.
#'
#' @format A data frame with one row per participant. Variable names, units,
#'   codes and the NHANES cycles each variable is available in are listed in
#'   the package codebook (\code{data-raw/NHANES_codebook.csv} in the source
#'   repository). Key columns: \code{sampleID} (\code{"<year>_<seqn>"}),
#'   \code{year}, \code{wave} (0), \code{gender} (1 = male, 2 = female),
#'   \code{age}, biomarkers, \code{status} (1 = deceased) and \code{time}
#'   (months of follow-up), \code{kdm0}, \code{kdm_advance0}, \code{phenoage0},
#'   \code{phenoage_advance0}.
#' @source National Center for Health Statistics, NHANES III public-use data
#'   files and public-use Linked Mortality Files,
#'   \url{https://wwwn.cdc.gov/nchs/nhanes/nhanes3/default.aspx}. Built by
#'   \code{data-raw/nhanes_all.R}.
"NHANES3"

#' Continuous NHANES analysis dataset
#'
#' Participants aged 20 and older from the continuous National Health and
#' Nutrition Examination Survey, in the same format as \code{NHANES3}. Used as
#' the test sample into which the NHANES III-trained algorithms are projected.
#'
#' @format A data frame with one row per participant; \code{wave} identifies
#'   the 2-year cycle (1 = 1999-2000, 2 = 2001-2002, ...). See \code{NHANES3}
#'   and the package codebook for variable definitions.
#' @source National Center for Health Statistics, NHANES public-use data
#'   (\url{https://wwwn.cdc.gov/nchs/nhanes/}) retrieved with the nhanesA
#'   package, and the public-use Linked Mortality Files. Built by
#'   \code{data-raw/nhanes_all.R}.
"NHANES4"

#' NHANES III training sample for homeostatic dysregulation
#'
#' The subset of \code{NHANES3} used to train homeostatic dysregulation (HD):
#' participants aged 20-30, not pregnant, BMI < 30, with each biomarker set to
#' \code{NA} when outside its clinical reference range
#' (\code{data-raw/clinical_ranges.csv}).
#'
#' @format A data frame with the same columns as \code{NHANES3}.
#' @source Derived from \code{NHANES3} by \code{data-raw/nhanes_all.R}.
"NHANES3_HDTrain"
