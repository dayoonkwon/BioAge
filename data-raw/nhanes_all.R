## =============================================================================
## data-raw/nhanes_all.R
## -----------------------------------------------------------------------------
## Builds NHANES3.rda, NHANES4.rda, NHANES3_HDTrain.rda for the BioAge package.
##
## Scope of this version: NHANES III (1988-1994), continuous NHANES 1999-2018
## (cycles A through J) and August 2021-August 2023 (cycle L). The 2017-March
## 2020 pre-pandemic files (P_) are NOT used: they re-release the 2017-2018
## participants under new SEQNs, so they would duplicate cycle J and cannot be
## linked to the public mortality files.
## Mortality: 2019 public-use Linked Mortality Files (follow-up through
## 12/31/2019), which cover NHANES III and 1999-2018. Cycle L has no public
## mortality linkage yet, so status/time are NA for 2021-2023.
##
## Requirements:
##   1. Internet connection (uses nhanesA to fetch continuous NHANES tables).
##   2. Local copies of NHANES III Stata files (adult.dta, exam1.dta, exam2.dta,
##      lab.dta) and sscystat.xpt in a folder of your choice.
##   3. The NHANES public-use Linked Mortality Files (.dta) in a folder of your
##      choice. Download from:
##      https://www.cdc.gov/nchs/data-linkage/mortality-public.htm
##   4. Two options set in your ~/.Rprofile (paths are not stored in the repo):
##
##        options(bioage.nhanes3_path   = "/path/to/nhanes3/files")
##        options(bioage.mortality_path = "/path/to/mortality/files")
##
## =============================================================================

library(nhanesA)
library(dplyr)
library(haven)

## -----------------------------------------------------------------------------
## Configuration (read from ~/.Rprofile)
## -----------------------------------------------------------------------------
nhanes3_dir = getOption("bioage.nhanes3_path")
mort_dir    = getOption("bioage.mortality_path")

if (is.null(nhanes3_dir) || !dir.exists(nhanes3_dir)) {
  stop("Set options(bioage.nhanes3_path = '/path/to/nhanes3') in your ~/.Rprofile.\n",
       "Folder must contain adult.dta, exam1.dta, exam2.dta, lab.dta, sscystat.xpt.")
}
if (is.null(mort_dir) || !dir.exists(mort_dir)) {
  stop("Set options(bioage.mortality_path = '/path/to/mortality') in your ~/.Rprofile.\n",
       "Folder must contain NHANES_*_Mort2019Public.dta files (incl. NHANES_III).")
}

## -----------------------------------------------------------------------------
## Helpers
## -----------------------------------------------------------------------------

## Cache so we don't re-download the same NHANES table twice. We ask nhanesA
## NOT to translate categorical codes to factor labels; the downstream logic
## (recoding pregnancy, education, ethnicity, etc.) expects raw numeric codes
## like the old RNHANES-based script.
.nhanes_cache = new.env(parent = emptyenv())
get_table = function(tbl) {
  if (is.null(.nhanes_cache[[tbl]])) {
    .nhanes_cache[[tbl]] = nhanesA::nhanes(tbl, translated = FALSE)
  }
  .nhanes_cache[[tbl]]
}

## Pull a fixed set of variables from one or more NHANES tables (variable names
## must be the same in every listed table) and stack them.
##   tables : character vector of NHANES table names
##   vars   : named vector, names = output column names, values = NHANES codes
bind_tables = function(tables, vars) {
  bind_rows(lapply(tables, function(tbl) {
    d = get_table(tbl)
    out = data.frame(seqn = d$SEQN)
    for (nm in names(vars)) {
      code = vars[[nm]]
      out[[nm]] = if (code %in% names(d)) d[[code]] else NA_real_
    }
    out
  }))
}

## Apply clinical ranges from data-raw/clinical_ranges.csv. Values outside
## (min, max) become NA, stratified by sex when requested. Expects a `gender`
## column in `df` (1 = male, 2 = female).
apply_clinical_ranges = function(df, ranges) {
  for (i in seq_len(nrow(ranges))) {
    r = ranges[i, ]
    if (!r$biomarker %in% names(df)) next
    x = df[[r$biomarker]]
    bad = rep(FALSE, length(x))
    if (!is.na(r$min)) bad = bad | (x < r$min)
    if (!is.na(r$max)) bad = bad | (x > r$max)
    if (r$sex == "both") {
      x[bad] = NA
    } else {
      sex_code = if (r$sex == "F") 2 else 1
      x[bad & df$gender == sex_code] = NA
    }
    df[[r$biomarker]] = x
  }
  df
}

## Remove values more than n_sd SD from the sex-specific mean.
remove_outliers = function(df, vars, n_sd = 5) {
  vars = intersect(vars, names(df))
  df %>%
    group_by(gender) %>%
    mutate(across(all_of(vars),
                  ~ ifelse(. > mean(., na.rm = TRUE) + n_sd * sd(., na.rm = TRUE) |
                           . < mean(., na.rm = TRUE) - n_sd * sd(., na.rm = TRUE),
                           NA, .))) %>%
    ungroup()
}

## If a base biomarker is NA, propagate NA to its derived columns.
propagate_na = function(df) {
  links = list(
    fev_1000     = "fev",
    albumin_gL   = "albumin",
    lnalp        = "alp",
    lnbun        = "bun",
    creat_umol   = "creat",
    lncreat      = "creat",
    lncreat_umol = "creat",
    glucose_mmol = "glucose",
    lnuap        = "uap",
    lncrp        = "crp",
    crp_cat      = "crp",
    lnhba1c      = "hba1c"
  )
  for (derived in names(links)) {
    base = links[[derived]]
    if (derived %in% names(df) && base %in% names(df)) {
      df[[derived]][is.na(df[[base]])] = NA
    }
  }
  df
}

## =============================================================================
## NHANES IV (continuous, 1999-2018)
## =============================================================================

## --- Demographics ------------------------------------------------------------
## 1999-2006 uses family income variable INDFMINC; 2007+ uses INDFMIN2.
pull_demo = function(tbl, income_var) {
  d = get_table(tbl)
  data.frame(seqn          = d$SEQN,
             gender        = d$RIAGENDR,
             age           = d$RIDAGEYR,
             RIDRETH1      = d$RIDRETH1,
             education     = d$DMDEDUC2,
             poverty_ratio = d$INDFMPIR,
             pregnant      = d$RIDEXPRG,
             annual_income = if (income_var %in% names(d)) d[[income_var]] else NA_real_)
}
demo_list = c(
  lapply(c("DEMO","DEMO_B","DEMO_C","DEMO_D"),       pull_demo, income_var = "INDFMINC"),
  lapply(c("DEMO_E","DEMO_F","DEMO_G","DEMO_H","DEMO_I","DEMO_J"),
         pull_demo, income_var = "INDFMIN2"),
  ## 2021-2023 releases only the poverty ratio (no categorical family income)
  list(pull_demo("DEMO_L", income_var = "INDFMIN2"))
)
wave_years = c(1999,2001,2003,2005,2007,2009,2011,2013,2015,2017,2021)
for (i in seq_along(demo_list)) {
  demo_list[[i]]$wave = i
  demo_list[[i]]$year = wave_years[i]
}
Demographics_ALL = bind_rows(demo_list)

## Recode pregnancy: non-women, unknown -> 0 (not pregnant)
Demographics_ALL$pregnant[Demographics_ALL$pregnant %in% c(2, 3)] = 0
Demographics_ALL$pregnant[is.na(Demographics_ALL$pregnant)]       = 0

## Missing / refused indicators
Demographics_ALL$education[Demographics_ALL$education %in% c(7, 9)]               = NA
Demographics_ALL$annual_income[Demographics_ALL$annual_income %in% c(12,13,77,99)] = NA
Demographics_ALL$annual_income[Demographics_ALL$annual_income %in% c(14, 15)]      = 11
Demographics_ALL$income_recode = pmin(Demographics_ALL$annual_income, 8)

## Education: collapse to 4 levels
edu_map = c(`1`=1, `2`=1, `3`=2, `4`=3, `5`=4)
Demographics_ALL$edu = unname(edu_map[as.character(Demographics_ALL$education)])

## Ethnicity: NH-white, NH-black, Mexican-American + Other Hispanic, Other
eth_map = c(`1`=3, `2`=3, `3`=1, `4`=2, `5`=4)
Demographics_ALL$ethnicity = unname(eth_map[as.character(Demographics_ALL$RIDRETH1)])
Demographics_ALL$race      = Demographics_ALL$ethnicity
Demographics_ALL$race[Demographics_ALL$race %in% c(3, 4)] = 3

Demographics_ALL = Demographics_ALL %>%
  select(seqn, year, wave, gender, age, annual_income, income_recode,
         education, edu, ethnicity, race, poverty_ratio, pregnant)

## --- Activities of Daily Living (ADL sum) -----------------------------------
## 1999/2001 use PFQ060*, 2003+ use PFQ061*. Count of difficulties across 19 items.
pfq_tables = c("PFQ","PFQ_B","PFQ_C","PFQ_D","PFQ_E","PFQ_F","PFQ_G","PFQ_H","PFQ_I","PFQ_J")
PFQ_ALL = bind_rows(lapply(pfq_tables, function(tbl) {
  d = get_table(tbl)
  prefix = if (tbl %in% c("PFQ","PFQ_B")) "PFQ060" else "PFQ061"
  vars = paste0(prefix, LETTERS[1:19])
  m = as.matrix(d[, vars])
  m[m >= 7] = NA               ## 7/9 = don't know / refused
  m = ifelse(m == 1, 0, 1)     ## 1 = no difficulty -> 0; anything else -> 1
  data.frame(seqn = d$SEQN, adl = rowSums(m))
}))

## --- BMI ---------------------------------------------------------------------
bmi_tables = c("BMX","BMX_B","BMX_C","BMX_D","BMX_E","BMX_F","BMX_G","BMX_H","BMX_I","BMX_J","BMX_L")
BMI_ALL = bind_tables(bmi_tables,
                      c(bmi="BMXBMI", height="BMXHT", waist="BMXWAIST", weight="BMXWT"))
BMI_ALL = BMI_ALL[, c("seqn","bmi","height","waist","weight")]

## --- Body fat (1999-2004 only) ----------------------------------------------
BIX_ALL = bind_tables(c("BIX","BIX_B","BIX_C"),
                      c(btotpf="BIDPFAT", ffm="BIDFFM", fm="BIDFAT"))
BIX_ALL = BIX_ALL[, c("seqn","btotpf","ffm","fm")]

## --- FEV1 (2007-2012 only) --------------------------------------------------
SPX_ALL = bind_rows(lapply(c("SPX_E","SPX_F","SPX_G"), function(tbl) {
  d = get_table(tbl)
  fev = ifelse(!is.na(d$SPXBFEV1), (d$SPXNFEV1 + d$SPXBFEV1) / 2, d$SPXNFEV1)
  data.frame(seqn = d$SEQN, fev = fev, fev_1000 = fev / 1000)
}))

## --- Grip strength (2011-2014) ----------------------------------------------
MGX_ALL = bind_rows(lapply(c("MGX_G","MGX_H"), function(tbl) {
  d = get_table(tbl)
  hand1 = rowMeans(d[, c("MGXH1T1","MGXH1T2","MGXH1T3")], na.rm = TRUE)
  hand2 = rowMeans(d[, c("MGXH2T1","MGXH2T2","MGXH2T3")], na.rm = TRUE)
  grip_r = ifelse(d$MGATHAND == 1, hand1, hand2)
  grip_l = ifelse(d$MGATHAND == 2, hand1, hand2)
  grip_d = ifelse(d$MGD130 == 1, grip_r, grip_l)
  both = !is.na(d$MGD130) & d$MGD130 == 3   ## "both hands" -> average
  grip_d[both] = ((grip_r + grip_l) / 2)[both]
  data.frame(seqn = d$SEQN, grip_r, grip_l, grip_d)
}))
for (v in c("grip_r","grip_l","grip_d")) MGX_ALL[[v]][is.nan(MGX_ALL[[v]])] = NA
## Sex-scaled grip (z-score within gender). Replaces standardize::scale_by.
MGX_ALL = left_join(Demographics_ALL, MGX_ALL, by = "seqn") %>%
  filter(!is.na(grip_r) & !is.na(grip_l) & !is.na(grip_d)) %>%
  group_by(gender) %>%
  mutate(grip_scaled = as.numeric(scale(grip_d))) %>%
  ungroup() %>%
  select(seqn, grip_r, grip_l, grip_d, grip_scaled)

## --- Self-rated health ------------------------------------------------------
HSQ_ALL = bind_rows(
  bind_tables(c("HSQ_B","HSQ_C","HSQ_D","HSQ_E","HSQ_F","HSQ_G","HSQ_H","HSQ_I","HSQ_J"),
              c(health = "HSD010")),
  ## 2021-2023: general health moved to the HUQ questionnaire (same 1-5 scale)
  bind_tables("HUQ_L", c(health = "HUQ010")))
HSQ_ALL$health[HSQ_ALL$health %in% c(7, 9)] = NA

## --- Walk speed (1999-2002 only) --------------------------------------------
MSX_ALL = bind_rows(
  { d = get_table("MSX");   data.frame(seqn = d$SEQN, lnwalk = log(d$MSXWTIME)) },
  { d = get_table("MSX_B"); data.frame(seqn = d$SEQN, lnwalk = log(d$MSXW20TM)) }
)

## --- VO2 max ----------------------------------------------------------------
CVX_ALL = bind_tables(c("CVX","CVX_B","CVX_C"), c(vomeas = "CVDESVO2"))

## --- Standard biochemistry panel --------------------------------------------
## Most cycles use the same 7 variable names, but L40_B (2001-2002) uses a
## different prefix for some of them. Creatinine has published adjustment
## equations for 1999-2000 and 2005-2006.
sgl_std_vars = c(albumin="LBXSAL", alp="LBXSAPSI", bun="LBXSBU", creat="LBXSCR",
                 glucose="LBXSGL", ttbl="LBXSTB",  uap="LBXSUA")

sgl_1999 = bind_tables("LAB18", sgl_std_vars)
sgl_1999$creat = 1.013 * sgl_1999$creat + 0.147              ## published adjustment

sgl_2001 = local({
  d = get_table("L40_B")
  data.frame(seqn=d$SEQN, albumin=d$LBXSAL, alp=d$LBDSAPSI, bun=d$LBXSBU,
             creat=d$LBDSCR, glucose=d$LBXSGL, ttbl=d$LBDSTB, uap=d$LBXSUA)
})

sgl_2005 = bind_tables("BIOPRO_D", sgl_std_vars)
sgl_2005$creat = -0.016 + 0.978 * sgl_2005$creat             ## published adjustment

sgl_other = bind_tables(c("L40_C","BIOPRO_E","BIOPRO_F","BIOPRO_G",
                          "BIOPRO_H","BIOPRO_I","BIOPRO_J","BIOPRO_L"), sgl_std_vars)

SGL_ALL = bind_rows(sgl_1999, sgl_2001, sgl_2005, sgl_other) %>%
  mutate(
    albumin_gL   = albumin * 10,
    lnalp        = log(1 + alp),
    lnbun        = log(1 + bun),
    creat_umol   = creat * 88.4017,
    lncreat      = log(1 + creat),
    lncreat_umol = log(1 + creat_umol),
    glucose_mmol = glucose * 0.0555,
    lnuap        = log(1 + uap)
  ) %>%
  ## Preserve column order for downstream position-based filters
  select(seqn, albumin, albumin_gL, alp, lnalp, bun, lnbun,
         creat, creat_umol, lncreat, lncreat_umol,
         glucose, glucose_mmol, ttbl, uap, lnuap)

## --- Bone alkaline phosphatase (1999-2004) ----------------------------------
## 1999 values need a 3-piece linear adjustment to align with 2001-2004.
BAP_1999 = local({
  d = get_table("LAB11")
  x = log(d$LBXBAP)
  adj = numeric(length(x))
  low  = !is.na(x) & x <  4.5151
  mid  = !is.na(x) & x >= 4.5151 & x < 4.9030
  high = !is.na(x) & x >= 4.9030
  adj[low]  = exp(-0.5324 + 1.1139 * x[low])
  adj[mid]  = exp(-0.5324 + 1.1139 * x[mid]  - 0.7963 * (x[mid]  - 4.5151))
  adj[high] = exp(-0.5324 + 1.1139 * x[high] - 0.7963 * (x[high] - 4.5151) +
                  0.9660 * (x[high] - 4.9030))
  adj[is.na(x)] = NA
  data.frame(seqn = d$SEQN, bap = adj)
})
BAP_ALL = bind_rows(
  BAP_1999,
  bind_tables("L11_B", c(bap="LBDBAP")),
  bind_tables("L11_C", c(bap="LBXBAP"))
)

## --- CBC panel --------------------------------------------------------------
cbc_tables = c("LAB25","L25_B","L25_C","CBC_D","CBC_E","CBC_F","CBC_G","CBC_H","CBC_I","CBC_J","CBC_L")
WBC_ALL = bind_tables(cbc_tables,
                      c(basopa="LBXBAPCT", eosnpa="LBXEOPCT", lymph="LBXLYPCT",
                        mcv="LBXMCVSI", monopa="LBXMOPCT", neut="LBXNEPCT",
                        rbc="LBXRBCSI", rdw="LBXRDW", wbc="LBXWBCSI"))
## Clip implausible analyzer values
WBC_ALL$wbc[WBC_ALL$wbc <= 0.05 | WBC_ALL$wbc >= 400] = NA
WBC_ALL$rdw[WBC_ALL$rdw <= 10   | WBC_ALL$rdw >= 40]  = NA
WBC_ALL$mcv[WBC_ALL$mcv <= 50   | WBC_ALL$mcv >= 150] = NA
WBC_ALL = WBC_ALL[, c("seqn","basopa","eosnpa","lymph","mcv","monopa","neut","rbc","rdw","wbc")]

## --- Cadmium (1999-2016) ----------------------------------------------------
CAD_ALL = bind_tables(
  c("LAB06","L06_B","L06BMT_C","PbCd_D","PbCd_E","PbCd_F","PbCd_G","PBCD_H","PBCD_I",
    "PBCD_J","PBCD_L"),
  c(cadmium = "LBDBCDSI"))

## --- CRP --------------------------------------------------------------------
## 1999-2010 used regular CRP in mg/dL (LBXCRP). Not measured 2011-2014.
## 2015-2018 used high-sensitivity CRP in mg/L (LBXHSCRP); divide by 10 to
## convert to mg/dL and align with earlier cycles.
CRP_old = bind_tables(c("LAB11","L11_B","L11_C","CRP_D","CRP_E","CRP_F"), c(crp = "LBXCRP"))
CRP_hs  = bind_rows(lapply(c("HSCRP_I","HSCRP_J","HSCRP_L"), function(tbl) {
  d = get_table(tbl)
  data.frame(seqn = d$SEQN, crp = d$LBXHSCRP / 10)
}))
CRP_ALL = bind_rows(CRP_old, CRP_hs) %>%
  mutate(crp_cat = ifelse(crp >= 3, 1, 0),
         lncrp   = log(1 + crp))

## --- Cystatin C (1999-2002 only) --------------------------------------------
CYS_ALL = bind_tables(c("SSCYST_A","SSCYST_B"), c(cyst = "SSCYPC"))

## --- Blood pressure ---------------------------------------------------------
bp_tables = c("BPX","BPX_B","BPX_C","BPX_D","BPX_E","BPX_F","BPX_G","BPX_H","BPX_I","BPX_J")
BPX_ALL = bind_rows(lapply(bp_tables, function(tbl) {
  d = get_table(tbl)
  sbp = rowMeans(d[, c("BPXSY1","BPXSY2","BPXSY3","BPXSY4")], na.rm = TRUE)
  dbp = rowMeans(d[, c("BPXDI1","BPXDI2","BPXDI3","BPXDI4")], na.rm = TRUE)
  sbp[sbp == 0 | is.nan(sbp)] = NA
  dbp[dbp == 0 | is.nan(dbp)] = NA
  data.frame(seqn   = d$SEQN,
             dbp    = dbp,
             sbp    = sbp,
             meanbp = (sbp + 2 * dbp) / 3,
             pulse  = sbp - dbp)
}))
## 2021-2023 measured blood pressure only with an oscillometric device (BPXO),
## not the auscultatory protocol used 1999-2018. Values are not fully
## comparable across that change; see CDC's BPXO_L documentation.
BPX_ALL = bind_rows(BPX_ALL, local({
  d = get_table("BPXO_L")
  sbp = rowMeans(d[, c("BPXOSY1","BPXOSY2","BPXOSY3")], na.rm = TRUE)
  dbp = rowMeans(d[, c("BPXODI1","BPXODI2","BPXODI3")], na.rm = TRUE)
  sbp[sbp == 0 | is.nan(sbp)] = NA
  dbp[dbp == 0 | is.nan(dbp)] = NA
  data.frame(seqn = d$SEQN, dbp = dbp, sbp = sbp,
             meanbp = (sbp + 2 * dbp) / 3, pulse = sbp - dbp)
}))

## --- GGT (2001-2018; 2001 uses a different variable name) ------------------
GGT_ALL = bind_rows(
  bind_tables("L40_2_B", c(ggt = "LB2SGTSI")),
  bind_tables(c("L40_C","BIOPRO_D","BIOPRO_E","BIOPRO_F","BIOPRO_G",
                "BIOPRO_H","BIOPRO_I","BIOPRO_J","BIOPRO_L"), c(ggt = "LBXSGTSI"))
)

## --- Fasting glucose / insulin (cascading cross-wave adjustments) -----------
## Published harmonization equations; see CDC documentation for each GLU_x /
## INS_x cycle. We keep the original script's logic verbatim.
pull_glu = function(tbl) {
  d = get_table(tbl)
  data.frame(seqn   = d$SEQN,
             LBXGLU = d$LBXGLU,
             LBXIN  = d$LBXIN)
}
GLU_1999 = pull_glu("LAB10AM")
GLU_2001 = pull_glu("L10AM_B")
GLU_2003 = pull_glu("L10AM_C")
GLU_2005 = pull_glu("GLU_D")
GLU_2007 = pull_glu("GLU_E")
GLU_2009 = pull_glu("GLU_F")
GLU_2011 = pull_glu("GLU_G")

## 1999-2002 insulin -> 2003-2004 method
GLU_early = bind_rows(GLU_1999, GLU_2001)
GLU_early$LBXIN = 1.0027 * GLU_early$LBXIN - 2.2934

## 2003 insulin: drop values at lower limit of detection
GLU_2003$LBXIN[GLU_2003$LBXIN == 0.71] = NA

## 1999-2004 glucose & insulin -> 2005-2006 (Hitachi 911) method
GLU_middle = bind_rows(GLU_early, GLU_2003)
GLU_middle$LBXGLU = 0.9815 * GLU_middle$LBXGLU + 3.5707
GLU_middle$LBXIN  = 0.9501 * GLU_middle$LBXIN  + 1.4890

## 1999-2006 glucose -> 2007-2008 (Roche ModP) method
GLU_pre2007 = bind_rows(GLU_middle, GLU_2005)
GLU_pre2007$LBXGLU = GLU_pre2007$LBXGLU + 1.148

## 1999-2010 insulin -> 2011-2012 (Roche-equivalent) method
GLU_late = bind_rows(GLU_pre2007, GLU_2007, GLU_2009)
GLU_late$LBXIN = 0.8868 * GLU_late$LBXIN + 0.0011 * GLU_late$LBXIN^2 - 0.0744

## 2013 glucose + insulin are in separate files
GLU_2013 = local({
  g   = get_table("GLU_H")
  ins = get_table("INS_H")
  ins$LBXIN[ins$LBXIN <= 1] = NA                               ## below LLOD
  ins$LBXIN = 10 ^ (0.9765 * log10(ins$LBXIN)) + 0.07832        ## -> 2011-12 method
  full_join(data.frame(seqn = g$SEQN,   LBXGLU = g$LBXGLU),
            data.frame(seqn = ins$SEQN, LBXIN  = ins$LBXIN),
            by = "seqn")
})

## 2015 glucose needs back-adjustment; insulin in separate file
GLU_2015 = local({
  g   = get_table("GLU_I")
  ins = get_table("INS_I")
  ins$LBXIN[ins$LBXIN <= 1] = NA
  full_join(data.frame(seqn = g$SEQN,   LBXGLU = 0.9776 * g$LBXGLU + 0.4994),
            data.frame(seqn = ins$SEQN, LBXIN  = ins$LBXIN),
            by = "seqn")
})

## 2017-2018 and 2021-2023: glucose and insulin in separate files. No
## cross-cycle adjustment is applied here (CHECK against CDC documentation
## for GLU_J/INS_J and GLU_L/INS_L before relying on trends across cycles).
pull_glu_ins = function(glu_tbl, ins_tbl) {
  g   = get_table(glu_tbl)
  ins = get_table(ins_tbl)
  ins$LBXIN[ins$LBXIN <= 1] = NA
  full_join(data.frame(seqn = g$SEQN,   LBXGLU = g$LBXGLU),
            data.frame(seqn = ins$SEQN, LBXIN  = ins$LBXIN),
            by = "seqn")
}
GLU_2017 = pull_glu_ins("GLU_J", "INS_J")
GLU_2021 = pull_glu_ins("GLU_L", "INS_L")

GLU_ALL = bind_rows(GLU_late, GLU_2011, GLU_2013, GLU_2015, GLU_2017, GLU_2021)
GLU_ALL$LBXIN[GLU_ALL$LBXIN <= 1] = NA                         ## blanket LLOD
GLU_ALL = data.frame(seqn            = GLU_ALL$seqn,
                     glucose_fasting = GLU_ALL$LBXGLU,
                     insulin         = GLU_ALL$LBXIN)

## --- Fasting hours ----------------------------------------------------------
PHH_ALL = bind_tables(c("PH","PH_B","PH_C","FASTQX_D","FASTQX_E","FASTQX_F",
                        "FASTQX_G","FASTQX_H","FASTQX_I","FASTQX_J","FASTQX_L"),
                      c(phpfast = "PHAFSTHR"))

## --- HbA1c ------------------------------------------------------------------
HBA_ALL = bind_tables(c("LAB10","L10_B","L10_C","GHB_D","GHB_E","GHB_F","GHB_G",
                        "GHB_H","GHB_I","GHB_J","GHB_L"),
                     c(hba1c = "LBXGH"))
HBA_ALL$lnhba1c = log(HBA_ALL$hba1c)

## --- HDL cholesterol (variable name changes across cycles) -----------------
HDL_ALL = bind_rows(
  bind_tables(c("LAB13","L13_B"), c(hdl = "LBDHDL")),
  bind_tables("L13_C",            c(hdl = "LBXHDD")),
  bind_tables(c("HDL_D","HDL_E","HDL_F","HDL_G","HDL_H","HDL_I","HDL_J","HDL_L"),
              c(hdl = "LBDHDD"))
)

## --- LDL / triglyceride -----------------------------------------------------
LDL_ALL = bind_rows(
  bind_tables(c("LAB13AM","L13AM_B","L13AM_C","TRIGLY_D","TRIGLY_E",
                "TRIGLY_F","TRIGLY_G","TRIGLY_H","TRIGLY_I","TRIGLY_J"),
              c(ldl = "LBDLDL", trig = "LBXTR")),
  ## 2021-2023 renamed serum triglyceride to LBXTLG and changed method (Cobas
  ## 8000, non-glycerol-blanked assay). Bridge back to the earlier
  ## glycerol-blanked LBXTR scale with CDC's backward Deming equation from the
  ## TRIGLY_L documentation (n = 89, r = 0.999):
  ##   LBXTR = -12.19 + 0.9785 * LBXTLG
  ## LDL (LBDLDL) is left as reported.
  local({
    d = bind_tables("TRIGLY_L", c(ldl = "LBDLDL", trig = "LBXTLG"))
    d$trig = -12.19 + 0.9785 * d$trig
    d
  }))

## --- Total cholesterol ------------------------------------------------------
CHL_ALL = bind_tables(c("LAB13","L13_B","L13_C","TCHOL_D","TCHOL_E","TCHOL_F",
                        "TCHOL_G","TCHOL_H","TCHOL_I","TCHOL_J","TCHOL_L"),
                     c(totchol = "LBXTC"))

## --- Vitamins ---------------------------------------------------------------
## vitaminE was not measured in L45VIT_C (2003-2004); bind_tables fills NA.
VITA_ALL = bind_tables(c("LAB06","L06VIT_B","L45VIT_C","VITAEC_D"),
                       c(vitaminA = "LBDVIASI", vitaminE = "LBDVIESI"))
VITAB_ALL = bind_tables(c("LAB06","L06_B","L06NB_C","B12_D","VITB12_G","VITB12_H"),
                        c(vitaminB12 = "LBDB12SI"))
VITAC_ALL = bind_tables(c("L06VIT_C","VIC_D"), c(vitaminC = "LBDVICSI"))

## --- NHANES IV Mortality (2019 public-use Linked Mortality Files) ----------
mort_files_iv = c("NHANES_1999_2000_Mort2019Public.dta",
                  "NHANES_2001_2002_Mort2019Public.dta",
                  "NHANES_2003_2004_Mort2019Public.dta",
                  "NHANES_2005_2006_Mort2019Public.dta",
                  "NHANES_2007_2008_Mort2019Public.dta",
                  "NHANES_2009_2010_Mort2019Public.dta",
                  "NHANES_2011_2012_Mort2019Public.dta",
                  "NHANES_2013_2014_Mort2019Public.dta",
                  "NHANES_2015_2016_Mort2019Public.dta",
                  "NHANES_2017_2018_Mort2019Public.dta")
NHANES_MORT = bind_rows(lapply(file.path(mort_dir, mort_files_iv), function(f) {
  d = haven::read_dta(f)
  d$seqn = as.numeric(sub("^0+", "", d$seqn))
  d
}))
## Treat accident/Alzheimer's/etc. deaths (ucod_leading 4,8,10) as censored
NHANES_MORT$mortstat[NHANES_MORT$ucod_leading %in% c(4, 8, 10)] = 0

## =============================================================================
## Combine NHANES IV
## (join order MUST match original -- the outlier filter in the original used
## position-based column ranges so reordering would silently change behavior)
## =============================================================================
NHANES4 = Demographics_ALL %>%
  full_join(PFQ_ALL,     by = "seqn") %>%
  full_join(BMI_ALL,     by = "seqn") %>%
  full_join(BIX_ALL,     by = "seqn") %>%
  full_join(SPX_ALL,     by = "seqn") %>%
  full_join(MGX_ALL,     by = "seqn") %>%
  full_join(HSQ_ALL,     by = "seqn") %>%
  full_join(MSX_ALL,     by = "seqn") %>%
  full_join(CVX_ALL,     by = "seqn") %>%
  full_join(SGL_ALL,     by = "seqn") %>%
  full_join(BAP_ALL,     by = "seqn") %>%
  full_join(WBC_ALL,     by = "seqn") %>%
  full_join(CAD_ALL,     by = "seqn") %>%
  full_join(CRP_ALL,     by = "seqn") %>%
  full_join(CYS_ALL,     by = "seqn") %>%
  full_join(BPX_ALL,     by = "seqn") %>%
  full_join(GGT_ALL,     by = "seqn") %>%
  full_join(GLU_ALL,     by = "seqn") %>%
  full_join(PHH_ALL,     by = "seqn") %>%
  full_join(HBA_ALL,     by = "seqn") %>%
  full_join(HDL_ALL,     by = "seqn") %>%
  full_join(LDL_ALL,     by = "seqn") %>%
  full_join(CHL_ALL,     by = "seqn") %>%
  full_join(VITA_ALL,    by = "seqn") %>%
  full_join(VITAB_ALL,   by = "seqn") %>%
  full_join(VITAC_ALL,   by = "seqn") %>%
  full_join(NHANES_MORT, by = "seqn") %>%
  distinct()

## =============================================================================
## NHANES III (1988-1994) from local Stata files
## =============================================================================
adult = haven::read_dta(file.path(nhanes3_dir, "adult.dta"))
exam1 = haven::read_dta(file.path(nhanes3_dir, "exam1.dta"))
exam2 = haven::read_dta(file.path(nhanes3_dir, "exam2.dta"))
lab   = haven::read_dta(file.path(nhanes3_dir, "lab.dta"))
exam  = merge(exam1, exam2, by = "seqn")
names(adult) = toupper(names(adult))
names(exam)  = toupper(names(exam))
names(lab)   = toupper(names(lab))

## --- Demographics -----------------------------------------------------------
Demo_III = adult %>%
  transmute(seqn = SEQN, year = 1991, wave = 0,
            gender = HSSEX, age = HSAGEIR,
            income_recode = HFF19R, education = HFA8R,
            ethnicity = DMARETHN, poverty_ratio = DMPPIR,
            health = HAB1)

## Income: bucket into 8 levels matching continuous NHANES
Demo_III$income_recode[Demo_III$income_recode %in% c(88, 99)] = NA
Demo_III$income_recode[Demo_III$income_recode <= 5]           = 1
Demo_III$income_recode[Demo_III$income_recode %in% 6:10]      = 2
Demo_III$income_recode[Demo_III$income_recode %in% 11:15]     = 3
Demo_III$income_recode[Demo_III$income_recode %in% 16:20]     = 4
Demo_III$income_recode[Demo_III$income_recode == 21]          = 5
Demo_III$income_recode[Demo_III$income_recode %in% 22:23]     = 6
Demo_III$income_recode[Demo_III$income_recode %in% 24:25]     = 7
Demo_III$income_recode[Demo_III$income_recode %in% 26:27]     = 8

## Education: collapse to 5 levels, then to 4-level edu
Demo_III$education[Demo_III$education %in% c(88, 99)] = NA
Demo_III$education[Demo_III$education <  9]       = 1
Demo_III$education[Demo_III$education %in% 9:11]  = 2
Demo_III$education[Demo_III$education == 12]      = 3
Demo_III$education[Demo_III$education %in% 13:15] = 4
Demo_III$education[Demo_III$education >= 16]      = 5
Demo_III$edu = unname(edu_map[as.character(Demo_III$education)])

## Race: collapse Hispanic + Other
Demo_III$race = Demo_III$ethnicity
Demo_III$race[Demo_III$race %in% c(3, 4)] = 3

## Missing indicators
Demo_III$poverty_ratio[Demo_III$poverty_ratio == 888888] = NA
Demo_III$health[Demo_III$health >= 8]                    = NA

## --- Exam (BMI + BP + spirometry + pregnancy) -------------------------------
BMI_III = exam %>%
  transmute(seqn = SEQN, pregnant = MAPF12R,
            bmi = BMPBMI, height = BMPHT, waist = BMPWAIST, weight = BMPWT,
            sbp = PEPMNK1R, dbp = PEPMNK5R, fev = SPPFEV1)

BMI_III$pregnant[BMI_III$pregnant %in% c(2, 8, 9)] = 0
BMI_III$pregnant[is.na(BMI_III$pregnant)]          = 0

## Missing sentinels (NHANES III uses 888...)
iii_na = list(bmi=8888, height=88888, waist=88888, weight=888888, sbp=888, dbp=888)
for (col in names(iii_na)) BMI_III[[col]][BMI_III[[col]] == iii_na[[col]]] = NA
BMI_III$fev[BMI_III$fev >= 8880] = NA

BMI_III = BMI_III %>%
  mutate(meanbp   = (sbp + 2 * dbp) / 3,
         pulse    = sbp - dbp,
         fev_1000 = fev / 1000)

## --- Lab biomarkers ---------------------------------------------------------
Bio_III = lab %>%
  transmute(seqn = SEQN, hba1c = GHP, totchol = TCP, hdl = HDP, ldl = LCP,
            trig = TGP, crp = CRP, creat = CEP, glucose = SGP, phpfast = PHPFAST,
            albumin = AMP, alp = APPSI, bun = BUP, uap = UAP,
            lymph = LMPPCNT, wbc = WCPSI, mcv = MVPSI, rdw = RWP,
            monopa = MOPPCNT, rbc = RCPSI, ttbl = TBP, ggt = GGPSI,
            cadmium = UDPSI, insulin = I1P, vitaminB12 = VBPSI, vitaminC = VCP,
            vitaminA = VAPSI, vitaminE = VEPSI)

bio_na = list(hba1c=8888, totchol=888, hdl=888, ldl=888, trig=8888,
              creat=8888, glucose=888, phpfast=88888, albumin=888,
              alp=8888, bun=888, uap=8888, lymph=88888, monopa=88888,
              wbc=88888, mcv=88888, rdw=88888, rbc=8888, ttbl=8888,
              ggt=8888, cadmium=888888, insulin=888888,
              vitaminB12=88888888, vitaminC=8888, vitaminA=8888,
              vitaminE=888888)
for (col in names(bio_na)) Bio_III[[col]][Bio_III[[col]] == bio_na[[col]]] = NA
Bio_III$crp[Bio_III$crp >= 8888.80] = NA       ## CRP uses a threshold sentinel

## NHANES III creatinine alignment + derived columns
Bio_III = Bio_III %>%
  mutate(creat        = creat * 0.960 - 0.184,
         lncrp        = log(1 + crp),
         crp_cat      = ifelse(crp >= 3, 1, 0),
         lncreat      = log(1 + creat),
         creat_umol   = creat * 88.4017,
         lncreat_umol = log(1 + creat_umol),
         glucose_mmol = glucose * 0.0555,
         albumin_gL   = albumin * 10,
         vitaminC     = vitaminC * 56.82,       ## align units with NHANES IV
         lnhba1c      = log(1 + hba1c),
         lnalp        = log(1 + alp),
         lnbun        = log(1 + bun),
         lnuap        = log(1 + uap))

## --- Cystatin C (separate XPT file) -----------------------------------------
NHANESIII_CYST = haven::read_xpt(file.path(nhanes3_dir, "sscystat.xpt"))
## CDC's official file uses upper-case names (SEQN, SSCYSTAT); normalize case
names(NHANESIII_CYST) = tolower(names(NHANESIII_CYST))
NHANESIII_CYST = NHANESIII_CYST %>%
  transmute(seqn = as.numeric(seqn), cyst = as.numeric(sscystat))

## --- NHANES III Mortality ---------------------------------------------------
NHANESIII_MORT = haven::read_dta(file.path(mort_dir, "NHANES_III_Mort2019Public.dta"))
NHANESIII_MORT$seqn = as.numeric(sub("^0+", "", NHANESIII_MORT$seqn))
NHANESIII_MORT$mortstat[NHANESIII_MORT$ucod_leading %in% c(4, 8, 10)] = 0
## Cap follow-up at 240 months to align with NHANES IV
NHANESIII_MORT$mortstat[NHANESIII_MORT$mortstat == 1 &
                        NHANESIII_MORT$permth_exm > 240] = 0
NHANESIII_MORT$permth_exm[NHANESIII_MORT$permth_exm > 240] = 240

NHANES3 = Demo_III %>%
  full_join(BMI_III,        by = "seqn") %>%
  full_join(Bio_III,        by = "seqn") %>%
  full_join(NHANESIII_CYST, by = "seqn") %>%
  full_join(NHANESIII_MORT, by = "seqn") %>%
  distinct()

## =============================================================================
## Merge NHANES III + IV, filter, outlier removal
## =============================================================================
NHANES_ALL = bind_rows(NHANES4, NHANES3) %>%
  distinct() %>%
  filter(!is.na(year) & age >= 20) %>%
  rename(sampleID = seqn, time = permth_exm, status = mortstat) %>%
  mutate(sampleID = paste0(year, "_", sampleID))

## Outlier removal: >5 SD from sex-specific mean. Variables listed explicitly
## (not as position-based dplyr ranges) so the filter is robust to future
## column-order changes.
outlier_vars = c(
  "fev",
  "albumin","albumin_gL","alp",
  "bun",
  "creat","creat_umol",
  "glucose","glucose_mmol","ttbl","uap",
  "bap","basopa","eosnpa","lymph","mcv","monopa","neut","rbc","rdw","wbc",
  "cadmium","crp",
  "cyst","dbp","sbp","meanbp","pulse","ggt","glucose_fasting","insulin",
  "hba1c",
  "hdl","ldl","trig","totchol","vitaminA","vitaminE","vitaminB12","vitaminC"
)

NHANES3 = NHANES_ALL %>%
  filter(wave == 0) %>%
  remove_outliers(outlier_vars) %>%
  propagate_na()

NHANES4 = NHANES_ALL %>%
  filter(wave > 0) %>%
  remove_outliers(outlier_vars) %>%
  propagate_na()

## =============================================================================
## Embed original KDM and PhenoAge values into the saved datasets
## =============================================================================
biomarkers_kdm = c("fev","sbp","totchol","hba1c","albumin","creat","lncrp","alp","bun")

## kdm0 keeps the original (2020) definition: biomarker-on-age regressions are
## fit on all available data, while s_ba2 and the KDM scores use complete cases
## only (all 9 biomarkers present). The current kdm_calc() skips missing
## biomarkers and rescales, which changes s_ba2 (see GitHub issue #53), so
## we reproduce the original values here without changing kdm_calc() itself.
complete_kdm = function(d) d[complete.cases(d[, biomarkers_kdm]), ]
kdm_train_orig = function(d) {
  full = BioAge::kdm_calc(d, biomarkers_kdm)                  # regressions on all rows
  BioAge::kdm_calc(complete_kdm(d), biomarkers_kdm,
                   fit = full$fit, s_ba2 = NULL)              # s_ba2 from complete cases
}

train_f = kdm_train_orig(filter(NHANES3, gender == 2, age >= 30, age <= 75, pregnant == 0))
train_m = kdm_train_orig(filter(NHANES3, gender == 1, age >= 30, age <= 75, pregnant == 0))
test_f  = BioAge::kdm_calc(complete_kdm(filter(NHANES4, gender == 2)), biomarkers_kdm,
                           fit = train_f$fit, s_ba2 = train_f$fit$s_ba2)
test_m  = BioAge::kdm_calc(complete_kdm(filter(NHANES4, gender == 1)), biomarkers_kdm,
                           fit = train_m$fit, s_ba2 = train_m$fit$s_ba2)

kdm_train = bind_rows(train_f$data, train_m$data) %>%
  select(sampleID, kdm0 = kdm, kdm_advance0 = kdm_advance)
kdm_test  = bind_rows(test_f$data, test_m$data) %>%
  select(sampleID, kdm0 = kdm, kdm_advance0 = kdm_advance)

NHANES3 = left_join(NHANES3, kdm_train, by = "sampleID")
NHANES4 = left_join(NHANES4, kdm_test,  by = "sampleID")

## Published PhenoAge (Levine 2018, AGING) - original coefficients.
phenoage_orig = function(df) {
  xb = -19.90667 +
       -0.03359355  * df$albumin_gL +
        0.009506491 * df$creat_umol +
        0.1953192   * df$glucose_mmol +
        0.09536762  * df$lncrp +
       -0.01199984  * df$lymph +
        0.02676401  * df$mcv +
        0.3306156   * df$rdw +
        0.001868778 * df$alp +
        0.05542406  * df$wbc +
        0.08035356  * df$age
  m = 1 - exp((-1.51714 * exp(xb)) / 0.007692696)
  df$phenoage0         = log(-0.0055305 * log(1 - m)) / 0.090165 + 141.50225
  ## m rounds to 1 for extreme biomarker profiles, giving Inf; treat as missing
  df$phenoage0[!is.finite(df$phenoage0)] = NA
  df$phenoage_advance0 = df$phenoage0 - df$age
  df
}
## NHANES3: only a filtered subset (age 20-84, fasted >= 8h) gets phenoage0;
## others are NA. Uses an explicit intermediate to avoid reassigning mid-pipe.
phenoage3 = NHANES3 %>%
  filter(age >= 20 & age <= 84 & phpfast >= 8) %>%
  phenoage_orig() %>%
  select(sampleID, phenoage0, phenoage_advance0)
NHANES3 = left_join(NHANES3, phenoage3, by = "sampleID")

## NHANES4: compute phenoage0 for everyone
NHANES4 = phenoage_orig(NHANES4)

## =============================================================================
## Build the HD training subset (young healthy NHANES III)
## =============================================================================
clinical_ranges = read.csv("data-raw/clinical_ranges.csv", stringsAsFactors = FALSE)

NHANES3_HDTrain = NHANES3 %>%
  filter(age >= 20 & age <= 30 & pregnant == 0 & bmi < 30) %>%
  apply_clinical_ranges(clinical_ranges) %>%
  ## FEV has a dynamic threshold (>= 80% of sample mean), not a fixed range
  mutate(fev = ifelse(fev >= mean(fev, na.rm = TRUE) * 0.8, fev, NA)) %>%
  propagate_na()

## =============================================================================
## Save
## =============================================================================
usethis::use_data(NHANES3, overwrite = TRUE, compress = "xz")
usethis::use_data(NHANES4, overwrite = TRUE, compress = "xz")
usethis::use_data(NHANES3_HDTrain, overwrite = TRUE, compress = "xz")
