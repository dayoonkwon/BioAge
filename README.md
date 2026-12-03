
<!-- README.md is generated from README.Rmd. Please edit that file -->

# BioAge

This package measures biological aging using data from the National
Health and Nutrition Examination Survey (NHANES). The package uses
published biomarker algorithms to calculate three biological aging
measures: Klemera-Doubal Method (KDM) biological age, phenotypic age,
and homeostatic dysregulation.

**Citing the package**

Kwon, D., Belsky, D.W. A toolkit for quantification of biological age
from blood chemistry and organ function test data: BioAge. GeroScience
43, 2795–2808 (2021). <https://doi.org/10.1007/s11357-021-00480-5>

## Installation (via devtools):

You can install the released version of BioAge from
(<https://github.com/dayoonkwon/BioAge>) with:

``` r
install.packages("devtools")
devtools::install_github("dayoonkwon/BioAge")
```

## Example

This serves as an example of training biological aging measures using
the NHANES III (1988 - 1994) and projecting into NHANES IV (1999 - 2018
and 2021 - 2023) dataset. It also provides documentation for fit
parameters contained in the `BioAge` package. The cleaned NHANES dataset
is loaded as the dataset `NHANES3` and `NHANES4`. The original KDM
bioage and phenoage values are saved as `kdm0` and `phenoage0` as part
of NHANES dataset.

``` r
library(BioAge) #topic of example
library(dplyr)
```

## Step 1: train algorithms in NHANES III and project biological aging measures in NHANES IV

I train in the NHANES III and project biological aging measures into the
NHANES IV by using the `hd_nhanes`, `kdm_nhanes`, and `phenoage_nhanes`
function of the `BioAge` package.

``` r
#HD using NHANES (separate training for men and women)
hd = hd_nhanes(biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"))

#KDM bioage using NHANES (separate training for men and women)
kdm = kdm_nhanes(biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"))

#phenoage using NHANES
phenoage = phenoage_nhanes(biomarkers=c("albumin_gL","alp","lncrp","totchol","lncreat_umol","hba1c","sbp","bun","uap","lymph","mcv","wbc"))
```

## Step 2: compare original KDM bioage and phenoage algorithms with algorithms composed with new biomarker set

The projected data and estimated models are saved as part of the list
structure. The dataset can be drawn by typing `data`. The model can be
drawn by typing `fit`.

``` r
#assemble NHANES IV dataset with projected biological aging measures for analysis
data = merge(hd$data, kdm$data) %>% merge(., phenoage$data)
```

### Figure1. Association of biological aging measures with chronological age in NAHNES IV dataset

In the figure below, the graphs titled “KDM Biological Age” and “Levine
Phenotypic Age” show measures based on the original biomarker sets
published in [Levine 2013 J Geron
A](https://doi.org/10.1093/gerona/gls233) and [Levine et al. 2018
AGING](https://doi.org/10.18632/aging.101414). The remaining graphs
shows the new measures computed with the biomarker set specified within
this code.

``` r
#select biological age variables
agevar = c("kdm0","phenoage0","kdm","phenoage","hd","hd_log")

#prepare labels
label = c("KDM\nBiological Age",
          "Levine\nPhenotypic Age",
          "Modified-KDM\nBiological Age",
          "Modified-Levine\nPhenotypic Age",
          "Homeostatic\nDysregulation",
          "Log\nHomeostatic\nDysregulation")

#plot age vs bioage
plot_ba(data, agevar, label)
```

![](man/figures/README-unnamed-chunk-5-1.png)<!-- -->

### Figure2. Correlations among biological aging measures

The figure plots associations among the different biological aging
measures. Cells below the diagonal show scatter plots of the measures
listed above the cell (x-axis) and to the right (y-axis). Cells above
the diagonal show the Pearson correlations for the measures listed below
the cell and to the left. For this analysis, KDM Biological Age and
Levine Phenotypic Age measures are differenced from chronological age
(i.e. plotted values = BA-CA).

``` r
#select biological age variables
agevar = c("kdm_advance0","phenoage_advance0","kdm_advance","phenoage_advance","hd","hd_log")

#prepare labels
#values should be formatted for displaying along diagonal of the plot
#names should be used to match variables and order is preserved
label = c(
  "kdm_advance0"="KDM\nBiological Age\nAdvancement",
  "phenoage_advance0"="Levine\nPhenotypic Age\nAdvancement",
  "kdm_advance"="Modified-KDM\nBiological Age\nAdvancement",
  "phenoage_advance"="Modified-Levine\nPhenotypic Age\nAdvancement",
  "hd" = "Homeostatic\nDysregulation",
  "hd_log" = "Log\nHomeostatic\nDysregulation")

#use variable name to define the axis type ("int" or "float")
axis_type = c(
  "kdm_advance0"="float",
  "phenoage_advance0"="float",
  "kdm_advance"="float",
  "phenoage_advance"="float",
  "hd"="float",
  "hd_log"="float")

#plot BAA corplot
plot_baa(data,agevar,label,axis_type)
```

![](man/figures/README-unnamed-chunk-6-1.png)<!-- -->

### Tables. Associations of biological aging measures with mortality, healthspan and socioeconomic circumstances

The `table_surv`, `table_health` and `table_ses` functions return HTML
tables by default. With `format = "markdown"` they return compact tables
(shown below) that fit a GitHub page or an R Markdown report; use the
chunk option `results = "asis"` to render them. `table_health` and
`table_ses` return a list: the regression table is `table` and the
sample sizes are `n`.

Column key: KDM = KDM Biological Age Advancement; PhenoAge = Levine
Phenotypic Age Advancement (original algorithms); Mod. = modified
algorithms trained with the biomarker set above; HD = Homeostatic
Dysregulation.

``` r
#short column labels for the compact tables
tab_label = c("KDM", "PhenoAge", "Mod. KDM", "Mod. PhenoAge", "HD", "log HD")

table_surv(data, agevar, tab_label, format = "markdown")
```

**Table 1. Hazard ratio (95% CI) for mortality per 1 SD of each
biological aging measure**

|  | KDM | PhenoAge | Mod. KDM | Mod. PhenoAge | HD | log HD |
|:---|---:|---:|---:|---:|---:|---:|
| Full sample | 1.48 (1.37, 1.61) | 1.48 (1.45, 1.52) | 1.28 (1.25, 1.32) | 1.44 (1.40, 1.49) | 1.34 (1.30, 1.38) | 1.45 (1.40, 1.50) |
| **Sex** |  |  |  |  |  |  |
|  Men | 1.50 (1.36, 1.66) | 1.47 (1.42, 1.52) | 1.34 (1.30, 1.39) | 1.46 (1.40, 1.52) | 1.32 (1.28, 1.37) | 1.42 (1.35, 1.48) |
|  Women | 1.45 (1.28, 1.65) | 1.51 (1.45, 1.57) | 1.21 (1.16, 1.26) | 1.42 (1.35, 1.48) | 1.36 (1.31, 1.42) | 1.50 (1.41, 1.59) |
| **Race/ethnicity** |  |  |  |  |  |  |
|  White | 1.49 (1.34, 1.66) | 1.52 (1.47, 1.57) | 1.29 (1.24, 1.33) | 1.47 (1.41, 1.53) | 1.39 (1.34, 1.45) | 1.50 (1.43, 1.57) |
|  Black | 1.62 (1.37, 1.92) | 1.41 (1.34, 1.49) | 1.29 (1.22, 1.37) | 1.37 (1.29, 1.45) | 1.34 (1.26, 1.42) | 1.48 (1.36, 1.62) |
|  Hispanic/other | 1.60 (1.32, 1.94) | 1.46 (1.38, 1.54) | 1.27 (1.20, 1.35) | 1.41 (1.32, 1.51) | 1.30 (1.22, 1.37) | 1.38 (1.28, 1.49) |
| **Age** |  |  |  |  |  |  |
|  65 and younger | 1.66 (1.48, 1.85) | 1.64 (1.57, 1.72) | 1.40 (1.34, 1.48) | 1.60 (1.52, 1.68) | 1.49 (1.42, 1.56) | 1.62 (1.53, 1.72) |

**n per model**

|                    |   KDM | PhenoAge | Mod. KDM | Mod. PhenoAge |     HD | log HD |
|:-------------------|------:|---------:|---------:|--------------:|-------:|-------:|
| Full sample        | 8,233 |   37,512 |   35,885 |        35,885 | 35,885 | 35,885 |
| **Sex**            |       |          |          |               |        |        |
|  Men               | 4,113 |   18,069 |   17,376 |        17,376 | 17,376 | 17,376 |
|  Women             | 4,120 |   19,443 |   18,509 |        18,509 | 18,509 | 18,509 |
| **Race/ethnicity** |       |          |          |               |        |        |
|  White             | 3,936 |   17,298 |   16,680 |        16,680 | 16,680 | 16,680 |
|  Black             | 1,467 |    7,215 |    6,809 |         6,809 |  6,809 |  6,809 |
|  Hispanic/other    | 2,830 |   12,999 |   12,396 |        12,396 | 12,396 | 12,396 |
| **Age**            |       |          |          |               |        |        |
|  65 and younger    | 6,915 |   28,690 |   27,510 |        27,510 | 27,510 | 27,510 |

*BioAge coefficients in the table are hazard ratios estimated from Cox
proportional hazard regressions. KDM Biological Age and Levine
Phenotypic Age measures were differenced from chronological age for
analysis (i.e. values = BA-CA). These differenced values were then
standardized to have M=0, SD=1 separately for men and women within the
analysis sample so that effect-sizes are denominated in terms of a
sex-specific 1 SD unit increase in biological age advancement. Models
included covariates for chronological age and sex. The original KDM
Biological Age algorithm (left-most column) was projected onto data from
NHANES 2007-2010 only because other NHANES IV waves did not include
spirometry measurements. The original Levine Phenotypic Age algorithm
(second column from left) was projected onto data from NHANES 1999-2010
and 2015-2018 only because the intervening waves did not include CRP
measurements and mortality follow-up (2019 linked mortality file) is not
available for NHANES 2021-2023.*

``` r
table2 = table_health(data, agevar, outcome = c("health","adl","lnwalk","grip_scaled"), tab_label, format = "markdown")

#pull table
table2$table
```

**Table 2. Associations of biological aging measures with
healthspan-related characteristics: linear regression coefficient (95%
CI)**

|  | KDM | PhenoAge | Mod. KDM | Mod. PhenoAge | HD | log HD |
|:---|---:|---:|---:|---:|---:|---:|
| *Full sample* |  |  |  |  |  |  |
|  health | 0.25 (0.23, 0.27) | 0.21 (0.20, 0.22) | 0.15 (0.14, 0.16) | 0.19 (0.18, 0.20) | 0.24 (0.23, 0.25) | 0.24 (0.23, 0.25) |
|  adl | 0.13 (0.10, 0.16) | 0.17 (0.16, 0.19) | 0.09 (0.08, 0.11) | 0.14 (0.13, 0.16) | 0.11 (0.10, 0.13) | 0.13 (0.11, 0.14) |
|  lnwalk | \- | 0.21 (0.18, 0.24) | 0.10 (0.07, 0.12) | 0.15 (0.12, 0.17) | 0.14 (0.12, 0.17) | 0.17 (0.13, 0.20) |
|  grip_scaled | \- | \- | \- | \- | \- | \- |
| **Sex** |  |  |  |  |  |  |
|  *Men* |  |  |  |  |  |  |
|   health | 0.23 (0.20, 0.26) | 0.22 (0.20, 0.23) | 0.16 (0.15, 0.18) | 0.19 (0.18, 0.21) | 0.22 (0.21, 0.24) | 0.23 (0.21, 0.24) |
|   adl | 0.12 (0.08, 0.16) | 0.15 (0.13, 0.17) | 0.10 (0.08, 0.12) | 0.12 (0.10, 0.14) | 0.09 (0.07, 0.11) | 0.10 (0.08, 0.13) |
|   lnwalk | \- | 0.16 (0.13, 0.20) | 0.08 (0.05, 0.12) | 0.10 (0.07, 0.14) | 0.12 (0.08, 0.15) | 0.13 (0.09, 0.17) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
|  *Women* |  |  |  |  |  |  |
|   health | 0.27 (0.24, 0.30) | 0.21 (0.20, 0.23) | 0.14 (0.13, 0.16) | 0.19 (0.17, 0.20) | 0.26 (0.24, 0.27) | 0.26 (0.24, 0.28) |
|   adl | 0.14 (0.09, 0.19) | 0.19 (0.17, 0.22) | 0.09 (0.06, 0.11) | 0.16 (0.14, 0.19) | 0.14 (0.12, 0.17) | 0.16 (0.13, 0.19) |
|   lnwalk | \- | 0.27 (0.22, 0.31) | 0.11 (0.07, 0.15) | 0.19 (0.15, 0.23) | 0.17 (0.13, 0.22) | 0.20 (0.15, 0.26) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
| **Race/ethnicity** |  |  |  |  |  |  |
|  *White* |  |  |  |  |  |  |
|   health | 0.30 (0.27, 0.33) | 0.27 (0.26, 0.28) | 0.17 (0.15, 0.18) | 0.26 (0.24, 0.27) | 0.25 (0.24, 0.27) | 0.25 (0.24, 0.27) |
|   adl | 0.15 (0.11, 0.19) | 0.20 (0.18, 0.22) | 0.10 (0.08, 0.12) | 0.17 (0.15, 0.19) | 0.13 (0.11, 0.15) | 0.14 (0.11, 0.16) |
|   lnwalk | \- | 0.24 (0.20, 0.28) | 0.12 (0.08, 0.15) | 0.18 (0.14, 0.22) | 0.15 (0.11, 0.19) | 0.16 (0.12, 0.20) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
|  *Black* |  |  |  |  |  |  |
|   health | 0.17 (0.13, 0.22) | 0.16 (0.14, 0.18) | 0.15 (0.13, 0.17) | 0.16 (0.14, 0.18) | 0.19 (0.17, 0.22) | 0.21 (0.18, 0.24) |
|   adl | 0.08 (0.00, 0.16) | 0.14 (0.10, 0.17) | 0.09 (0.05, 0.12) | 0.12 (0.08, 0.15) | 0.11 (0.07, 0.15) | 0.12 (0.07, 0.17) |
|   lnwalk | \- | 0.14 (0.07, 0.21) | 0.03 (-0.03, 0.10) | 0.10 (0.03, 0.17) | 0.08 (0.01, 0.15) | 0.11 (0.02, 0.20) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
|  *Hispanic/other* |  |  |  |  |  |  |
|   health | 0.15 (0.11, 0.19) | 0.14 (0.13, 0.16) | 0.11 (0.10, 0.13) | 0.14 (0.13, 0.16) | 0.18 (0.16, 0.20) | 0.19 (0.17, 0.21) |
|   adl | 0.15 (0.09, 0.21) | 0.16 (0.13, 0.19) | 0.09 (0.06, 0.12) | 0.12 (0.09, 0.16) | 0.10 (0.07, 0.13) | 0.12 (0.08, 0.16) |
|   lnwalk | \- | 0.16 (0.10, 0.22) | 0.02 (-0.04, 0.07) | 0.08 (0.03, 0.14) | 0.06 (0.01, 0.11) | 0.07 (0.01, 0.13) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
| **Age** |  |  |  |  |  |  |
|  *20-39* |  |  |  |  |  |  |
|   health | 0.21 (0.17, 0.25) | 0.17 (0.15, 0.19) | 0.14 (0.12, 0.16) | 0.13 (0.11, 0.15) | 0.20 (0.17, 0.22) | 0.16 (0.14, 0.18) |
|   adl | 0.02 (-0.08, 0.13) | 0.12 (0.06, 0.17) | 0.04 (-0.02, 0.10) | 0.07 (0.02, 0.12) | 0.06 (0.00, 0.13) | 0.06 (0.00, 0.11) |
|   lnwalk | \- | \- | \- | \- | \- | \- |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
|  *40-59* |  |  |  |  |  |  |
|   health | 0.28 (0.25, 0.32) | 0.25 (0.24, 0.27) | 0.19 (0.17, 0.21) | 0.22 (0.21, 0.24) | 0.29 (0.27, 0.31) | 0.29 (0.27, 0.31) |
|   adl | 0.18 (0.09, 0.27) | 0.17 (0.12, 0.21) | 0.09 (0.05, 0.14) | 0.12 (0.08, 0.17) | 0.15 (0.10, 0.19) | 0.17 (0.12, 0.22) |
|   lnwalk | \- | 0.22 (0.17, 0.27) | 0.15 (0.10, 0.19) | 0.17 (0.13, 0.21) | 0.20 (0.16, 0.25) | 0.21 (0.16, 0.26) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |
|  *60-80* |  |  |  |  |  |  |
|   health | 0.26 (0.22, 0.30) | 0.21 (0.20, 0.23) | 0.14 (0.13, 0.16) | 0.21 (0.20, 0.23) | 0.24 (0.22, 0.25) | 0.28 (0.26, 0.30) |
|   adl | 0.11 (0.08, 0.15) | 0.16 (0.14, 0.17) | 0.09 (0.07, 0.11) | 0.14 (0.12, 0.16) | 0.11 (0.10, 0.13) | 0.13 (0.11, 0.15) |
|   lnwalk | \- | 0.21 (0.17, 0.25) | 0.09 (0.06, 0.12) | 0.14 (0.10, 0.17) | 0.14 (0.10, 0.17) | 0.16 (0.12, 0.20) |
|   grip_scaled | \- | \- | \- | \- | \- | \- |

*Coefficients are from linear regressions of healthspan-related
characteristics on biological aging measures. Outcome variables were
standardized to have M=0, SD=1 for analysis. Standardization was
performed separately for men and women in the case of grip strength.
Walk speed was log transformed prior to standardization to reduce skew.
KDM Biological Age and Levine Phenotypic Age measures were differenced
from chronological age for analysis (i.e. values = BA-CA). These
differenced values were then standardized to have M=0, SD=1 separately
for men and women within the analysis sample so that effect-sizes are
denominated in terms of a sex-specific 1 SD unit increase in biological
age advancement. Models included covariates for chronological age and
sex. The original KDM Biological Age algorithm (left-most column) was
projected onto data from NHANES 2007-2010 only because other NHANES IV
waves did not include spirometry measurements. The original Levine
Phenotypic Age algorithm (second column from left) was projected onto
data from NHANES 1999-2010 and 2015-2023 only because the intervening
waves did not include CRP measurements. Walk speed was measured only in
NHANES 1999-2002 and is available only for participants aged 50 and
older. Grip strength was measured only in NHANES 2011-2014.*

``` r

#pull sample sizes
table2$n
```

**Table 2.1. Sample sizes for the regressions in Table 2**

|                    |   KDM | PhenoAge | Mod. KDM | Mod. PhenoAge |     HD | log HD |
|:-------------------|------:|---------:|---------:|--------------:|-------:|-------:|
| *Full sample*      |       |          |          |               |        |        |
|  health            | 7,885 |   36,343 |   35,339 |        35,339 | 35,339 | 35,339 |
|  adl               | 2,811 |   14,005 |   13,509 |        13,509 | 13,509 | 13,509 |
|  lnwalk            |    \- |    3,608 |    3,529 |         3,529 |  3,529 |  3,529 |
|  grip_scaled       |    \- |       \- |       \- |            \- |     \- |     \- |
| **Sex**            |       |          |          |               |        |        |
|  *Men*             |       |          |          |               |        |        |
|   health           | 3,973 |   17,585 |   17,168 |        17,168 | 17,168 | 17,168 |
|   adl              | 1,406 |    6,922 |    6,715 |         6,715 |  6,715 |  6,715 |
|   lnwalk           |    \- |    1,798 |    1,768 |         1,768 |  1,768 |  1,768 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
|  *Women*           |       |          |          |               |        |        |
|   health           | 3,912 |   18,758 |   18,171 |        18,171 | 18,171 | 18,171 |
|   adl              | 1,405 |    7,083 |    6,794 |         6,794 |  6,794 |  6,794 |
|   lnwalk           |    \- |    1,810 |    1,761 |         1,761 |  1,761 |  1,761 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
| **Race/ethnicity** |       |          |          |               |        |        |
|  *White*           |       |          |          |               |        |        |
|   health           | 3,801 |   17,802 |   17,387 |        17,387 | 17,387 | 17,387 |
|   adl              | 1,536 |    7,467 |    7,256 |         7,256 |  7,256 |  7,256 |
|   lnwalk           |    \- |    2,123 |    2,098 |         2,098 |  2,098 |  2,098 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
|  *Black*           |       |          |          |               |        |        |
|   health           | 1,397 |    6,538 |    6,299 |         6,299 |  6,299 |  6,299 |
|   adl              |   501 |    2,484 |    2,354 |         2,354 |  2,354 |  2,354 |
|   lnwalk           |    \- |      546 |      524 |           524 |    524 |    524 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
|  *Hispanic/other*  |       |          |          |               |        |        |
|   health           | 2,687 |   12,003 |   11,653 |        11,653 | 11,653 | 11,653 |
|   adl              |   774 |    4,054 |    3,899 |         3,899 |  3,899 |  3,899 |
|   lnwalk           |    \- |      939 |      907 |           907 |    907 |    907 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
| **Age**            |       |          |          |               |        |        |
|  *20-39*           |       |          |          |               |        |        |
|   health           | 2,864 |   11,782 |   11,445 |        11,445 | 11,445 | 11,445 |
|   adl              |   298 |    1,337 |    1,286 |         1,286 |  1,286 |  1,286 |
|   lnwalk           |    \- |       \- |       \- |            \- |     \- |     \- |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
|  *40-59*           |       |          |          |               |        |        |
|   health           | 2,830 |   11,379 |   11,106 |        11,106 | 11,106 | 11,106 |
|   adl              |   497 |    2,180 |    2,092 |         2,092 |  2,092 |  2,092 |
|   lnwalk           |    \- |    1,016 |      990 |           990 |    990 |    990 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |
|  *60-80*           |       |          |          |               |        |        |
|   health           | 2,191 |   12,330 |   12,004 |        12,004 | 12,004 | 12,004 |
|   adl              | 2,016 |    9,620 |    9,319 |         9,319 |  9,319 |  9,319 |
|   lnwalk           |    \- |    2,134 |    2,091 |         2,091 |  2,091 |  2,091 |
|   grip_scaled      |    \- |       \- |       \- |            \- |     \- |     \- |

``` r
table3 = table_ses(data, agevar, exposure = c("edu","annual_income","poverty_ratio"), tab_label, format = "markdown")

#pull table
table3$table
```

**Table 3. Associations of socioeconomic circumstances measures with
measures of biological aging: linear regression coefficient (95% CI)**

|  | KDM | PhenoAge | Mod. KDM | Mod. PhenoAge | HD | log HD |
|:---|---:|---:|---:|---:|---:|---:|
| *Full sample* |  |  |  |  |  |  |
|  edu | -0.19 (-0.22, -0.17) | -0.06 (-0.07, -0.05) | -0.07 (-0.08, -0.06) | -0.09 (-0.10, -0.08) | -0.13 (-0.13, -0.12) | -0.12 (-0.13, -0.12) |
|  annual_income | -0.17 (-0.19, -0.15) | -0.10 (-0.11, -0.09) | -0.08 (-0.09, -0.06) | -0.12 (-0.13, -0.11) | -0.12 (-0.13, -0.11) | -0.11 (-0.12, -0.11) |
|  poverty_ratio | -0.19 (-0.21, -0.16) | -0.13 (-0.14, -0.12) | -0.07 (-0.08, -0.06) | -0.11 (-0.12, -0.10) | -0.13 (-0.14, -0.12) | -0.13 (-0.14, -0.12) |
| **Sex** |  |  |  |  |  |  |
|  *Men* |  |  |  |  |  |  |
|   edu | -0.21 (-0.24, -0.18) | -0.07 (-0.08, -0.06) | -0.08 (-0.10, -0.07) | -0.10 (-0.11, -0.09) | -0.12 (-0.13, -0.10) | -0.12 (-0.13, -0.10) |
|   annual_income | -0.16 (-0.19, -0.13) | -0.09 (-0.11, -0.08) | -0.06 (-0.08, -0.05) | -0.11 (-0.12, -0.09) | -0.11 (-0.12, -0.09) | -0.10 (-0.12, -0.09) |
|   poverty_ratio | -0.18 (-0.21, -0.15) | -0.11 (-0.13, -0.10) | -0.07 (-0.09, -0.06) | -0.11 (-0.13, -0.10) | -0.12 (-0.14, -0.11) | -0.12 (-0.14, -0.11) |
|  *Women* |  |  |  |  |  |  |
|   edu | -0.18 (-0.21, -0.15) | -0.07 (-0.08, -0.05) | -0.07 (-0.08, -0.05) | -0.09 (-0.10, -0.08) | -0.13 (-0.14, -0.12) | -0.13 (-0.14, -0.12) |
|   annual_income | -0.18 (-0.21, -0.15) | -0.12 (-0.13, -0.10) | -0.09 (-0.10, -0.07) | -0.13 (-0.15, -0.12) | -0.13 (-0.14, -0.12) | -0.12 (-0.14, -0.11) |
|   poverty_ratio | -0.19 (-0.22, -0.16) | -0.15 (-0.16, -0.14) | -0.07 (-0.09, -0.06) | -0.12 (-0.13, -0.10) | -0.14 (-0.15, -0.13) | -0.13 (-0.15, -0.12) |
| **Race/ethnicity** |  |  |  |  |  |  |
|  *White* |  |  |  |  |  |  |
|   edu | -0.24 (-0.27, -0.21) | -0.12 (-0.13, -0.10) | -0.10 (-0.12, -0.09) | -0.18 (-0.20, -0.17) | -0.13 (-0.14, -0.12) | -0.13 (-0.14, -0.12) |
|   annual_income | -0.18 (-0.21, -0.15) | -0.14 (-0.16, -0.13) | -0.09 (-0.10, -0.07) | -0.16 (-0.18, -0.15) | -0.12 (-0.14, -0.11) | -0.12 (-0.13, -0.11) |
|   poverty_ratio | -0.19 (-0.22, -0.16) | -0.16 (-0.17, -0.15) | -0.09 (-0.10, -0.07) | -0.17 (-0.19, -0.16) | -0.13 (-0.14, -0.11) | -0.12 (-0.14, -0.11) |
|  *Black* |  |  |  |  |  |  |
|   edu | -0.11 (-0.17, -0.06) | -0.03 (-0.06, 0.00) | -0.05 (-0.08, -0.02) | -0.08 (-0.10, -0.05) | -0.08 (-0.11, -0.06) | -0.06 (-0.08, -0.04) |
|   annual_income | -0.12 (-0.18, -0.07) | -0.10 (-0.12, -0.07) | -0.10 (-0.13, -0.08) | -0.11 (-0.14, -0.09) | -0.10 (-0.13, -0.08) | -0.08 (-0.10, -0.06) |
|   poverty_ratio | -0.12 (-0.17, -0.06) | -0.14 (-0.16, -0.11) | -0.09 (-0.12, -0.07) | -0.11 (-0.13, -0.08) | -0.11 (-0.13, -0.08) | -0.08 (-0.11, -0.06) |
|  *Hispanic/other* |  |  |  |  |  |  |
|   edu | -0.10 (-0.13, -0.07) | -0.01 (-0.03, 0.00) | -0.05 (-0.06, -0.03) | -0.05 (-0.07, -0.04) | -0.09 (-0.11, -0.08) | -0.10 (-0.11, -0.08) |
|   annual_income | -0.09 (-0.13, -0.05) | -0.03 (-0.05, -0.01) | -0.03 (-0.05, -0.01) | -0.08 (-0.10, -0.07) | -0.08 (-0.10, -0.07) | -0.08 (-0.10, -0.06) |
|   poverty_ratio | -0.12 (-0.15, -0.08) | -0.06 (-0.08, -0.05) | -0.03 (-0.05, -0.01) | -0.07 (-0.09, -0.05) | -0.10 (-0.11, -0.08) | -0.09 (-0.11, -0.07) |
| **Age** |  |  |  |  |  |  |
|  *20-39* |  |  |  |  |  |  |
|   edu | -0.14 (-0.18, -0.11) | -0.07 (-0.08, -0.06) | -0.02 (-0.03, -0.01) | -0.06 (-0.08, -0.05) | -0.07 (-0.08, -0.05) | -0.08 (-0.10, -0.07) |
|   annual_income | -0.09 (-0.12, -0.06) | -0.06 (-0.08, -0.05) | 0.00 (-0.02, 0.01) | -0.05 (-0.06, -0.03) | -0.03 (-0.05, -0.02) | -0.05 (-0.07, -0.03) |
|   poverty_ratio | -0.13 (-0.16, -0.10) | -0.10 (-0.11, -0.08) | -0.01 (-0.02, 0.00) | -0.05 (-0.06, -0.03) | -0.05 (-0.06, -0.04) | -0.07 (-0.08, -0.05) |
|  *40-59* |  |  |  |  |  |  |
|   edu | -0.20 (-0.24, -0.17) | -0.08 (-0.09, -0.06) | -0.08 (-0.10, -0.07) | -0.09 (-0.11, -0.08) | -0.13 (-0.15, -0.11) | -0.14 (-0.15, -0.12) |
|   annual_income | -0.19 (-0.23, -0.16) | -0.15 (-0.17, -0.13) | -0.09 (-0.11, -0.08) | -0.15 (-0.17, -0.13) | -0.15 (-0.16, -0.13) | -0.15 (-0.17, -0.13) |
|   poverty_ratio | -0.20 (-0.23, -0.16) | -0.17 (-0.19, -0.15) | -0.08 (-0.09, -0.06) | -0.13 (-0.15, -0.11) | -0.15 (-0.16, -0.13) | -0.15 (-0.17, -0.14) |
|  *60-80* |  |  |  |  |  |  |
|   edu | -0.24 (-0.28, -0.20) | -0.05 (-0.07, -0.03) | -0.10 (-0.12, -0.08) | -0.11 (-0.13, -0.09) | -0.16 (-0.18, -0.15) | -0.14 (-0.16, -0.13) |
|   annual_income | -0.24 (-0.29, -0.19) | -0.10 (-0.12, -0.07) | -0.11 (-0.14, -0.09) | -0.13 (-0.15, -0.11) | -0.16 (-0.19, -0.14) | -0.14 (-0.16, -0.12) |
|   poverty_ratio | -0.25 (-0.30, -0.21) | -0.12 (-0.14, -0.10) | -0.13 (-0.15, -0.11) | -0.14 (-0.16, -0.13) | -0.20 (-0.22, -0.18) | -0.17 (-0.19, -0.16) |

*Coefficients are from linear regressions of biological aging measures
on measures of socioeconomic circumstances. KDM Biological Age and
Levine Phenotypic Age measures were differenced from chronological age
for analysis (i.e. values = BA-CA). These differenced values were then
standardized to have M=0, SD=1 separately for men and women within the
analysis sample. Socioeconomic circumstances measures were standardized
to M=0, SD=1 for analysis so that effect-sizes are denominated in terms
of a 1 SD unit improvement in socioeconomic circumstances. Models
included covariates for chronological age and sex. The original KDM
Biological Age algorithm (left-most column) was projected onto data from
NHANES 2007-2010 only because other NHANES IV waves did not include
spirometry measurements. The original Levine Phenotypic Age algorithm
(second column from left) was projected onto data from NHANES 1999-2010
and 2015-2023 only because the intervening waves did not include CRP
measurements.*

``` r

#pull sample sizes
table3$n
```

**Table 3.1. Sample sizes for the regressions in Table 3**

|                    |   KDM | PhenoAge | Mod. KDM | Mod. PhenoAge |     HD | log HD |
|:-------------------|------:|---------:|---------:|--------------:|-------:|-------:|
| *Full sample*      |       |          |          |               |        |        |
|  edu               | 8,233 |   42,794 |   41,012 |        41,012 | 41,012 | 41,012 |
|  annual_income     | 7,552 |   34,249 |   32,814 |        32,814 | 32,814 | 32,814 |
|  poverty_ratio     | 7,552 |   38,843 |   37,277 |        37,277 | 37,277 | 37,277 |
| **Sex**            |       |          |          |               |        |        |
|  *Men*             |       |          |          |               |        |        |
|   edu              | 4,115 |   20,446 |   19,703 |        19,703 | 19,703 | 19,703 |
|   annual_income    | 3,784 |   16,567 |   15,949 |        15,949 | 15,949 | 15,949 |
|   poverty_ratio    | 3,784 |   18,628 |   17,966 |        17,966 | 17,966 | 17,966 |
|  *Women*           |       |          |          |               |        |        |
|   edu              | 4,118 |   22,348 |   21,309 |        21,309 | 21,309 | 21,309 |
|   annual_income    | 3,768 |   17,682 |   16,865 |        16,865 | 16,865 | 16,865 |
|   poverty_ratio    | 3,768 |   20,215 |   19,311 |        19,311 | 19,311 | 19,311 |
| **Race/ethnicity** |       |          |          |               |        |        |
|  *White*           |       |          |          |               |        |        |
|   edu              | 3,936 |   20,467 |   19,765 |        19,765 | 19,765 | 19,765 |
|   annual_income    | 3,727 |   16,196 |   15,641 |        15,641 | 15,641 | 15,641 |
|   poverty_ratio    | 3,727 |   19,017 |   18,392 |        18,392 | 18,392 | 18,392 |
|  *Black*           |       |          |          |               |        |        |
|   edu              | 1,468 |    7,817 |    7,385 |         7,385 |  7,385 |  7,385 |
|   annual_income    | 1,336 |    6,526 |    6,164 |         6,164 |  6,164 |  6,164 |
|   poverty_ratio    | 1,336 |    7,025 |    6,639 |         6,639 |  6,639 |  6,639 |
|  *Hispanic/other*  |       |          |          |               |        |        |
|   edu              | 2,829 |   14,510 |   13,862 |        13,862 | 13,862 | 13,862 |
|   annual_income    | 2,489 |   11,527 |   11,009 |        11,009 | 11,009 | 11,009 |
|   poverty_ratio    | 2,489 |   12,801 |   12,246 |        12,246 | 12,246 | 12,246 |
| **Age**            |       |          |          |               |        |        |
|  *20-39*           |       |          |          |               |        |        |
|   edu              | 3,014 |   14,282 |   13,635 |        13,635 | 13,635 | 13,635 |
|   annual_income    | 2,791 |   11,951 |   11,428 |        11,428 | 11,428 | 11,428 |
|   poverty_ratio    | 2,791 |   13,109 |   12,543 |        12,543 | 12,543 | 12,543 |
|  *40-59*           |       |          |          |               |        |        |
|   edu              | 2,961 |   13,309 |   12,797 |        12,797 | 12,797 | 12,797 |
|   annual_income    | 2,714 |   10,823 |   10,398 |        10,398 | 10,398 | 10,398 |
|   poverty_ratio    | 2,714 |   12,162 |   11,710 |        11,710 | 11,710 | 11,710 |
|  *60-80*           |       |          |          |               |        |        |
|   edu              | 2,258 |   14,058 |   13,537 |        13,537 | 13,537 | 13,537 |
|   annual_income    | 2,047 |   10,449 |   10,047 |        10,047 | 10,047 | 10,047 |
|   poverty_ratio    | 2,047 |   12,546 |   12,083 |        12,083 | 12,083 | 12,083 |

## Step 3: Project biological aging measures onto new data

In this example, the projection dataset is from the CALERIE randomized
controlled trial (data are not included in the package). For this
analysis, CALERIE data were previously cleaned and units of measure and
variable names were harmonized to match the NHANES data included with
the package. All algorithms were trained using the NHANES III data and
projected into the CALERIE using the `hd_calc`, `kdm_calc`, and
`phenoage_calc` functions of the `BioAge` package.

### Projecting HD into the CALERIE using NHANES III

For HD, the constructed variable is based on a malhanobis distance
statistic, which is theoretically the distance between observations and
a hypothetically healthy, young cohort. In this example, I train
separately for men and women who are between the ages of 20 and 30 and
not pregnant, and have observe biomarker data within clinically
acceptable distributions. For clinical guidelines, I relied upon the
ranges reported by the [Mayo Clinic
website](http://www.mayomedicallaboratories.com/test-catalog/Clinical+and+Interpretive/8340).

``` r
#The CALERIE dataset is loaded from my local drive that has previously been downloaded and cleaned
#projecting HD into the CALERIE using NHANES III (separate training for gender)
hd_fem = hd_calc(data = CALERIE %>%
                      filter(gender == 2)%>%
                      mutate(lncrp = log(1+crp)),
                    reference = NHANES3_HDTrain %>%
                      filter(gender == 2)%>%
                      mutate(lncrp = log(1+crp)),
                    biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"))

hd_male = hd_calc(data = CALERIE %>%
                       filter(gender == 1)%>%
                       mutate(lncrp = log(1+crp)),
                     reference = NHANES3_HDTrain %>%
                       filter(gender == 1)%>%
                       mutate(lncrp = log(1+crp)),
                     biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"))

#pull the HD dataset
hd_data = rbind(hd_fem$data, hd_male$data)
```

### Projecting KDM bioage into the CALERIE using NHANES III

Having estimated biological aging models using NHANES III in “Step 1”, I
can project KDM bioage and phenoage into the CALERIE data by running
`kdm_calc` and `phenoage_calc` and supplying a `fit` argument.

``` r
#projecting KDM bioage into the CALERIE using NHANES III (separate training for gender)
kdm_fem = kdm_calc(data = CALERIE %>%
                        filter (gender == 2),
                      biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"),
                   fit = kdm$fit$female,
                   s_ba2 = kdm$fit$female$s_ba2)

kdm_male = kdm_calc(data = CALERIE %>%
                         filter (gender == 1),
                       biomarkers=c("albumin","alp","lncrp","totchol","lncreat","hba1c","sbp","bun","uap","lymph","mcv","wbc"),
                   fit = kdm$fit$male,
                   s_ba2 = kdm$fit$male$s_ba2)

#pull the KDM dataset
kdm_data = rbind(kdm_fem$data, kdm_male$data)
```

### Projecting phenoage into the CALERIE using NHANES III

``` r
phenoage_CALERIE = phenoage_calc(data = CALERIE,
                            biomarkers = c("albumin_gL","alp","lncrp","totchol","lncreat_umol","hba1c","sbp","bun","uap","lymph","mcv","wbc"),
                            fit = phenoage$fit)

phenoage_data = phenoage_CALERIE$data

#pull the full dataset
newdata = left_join(CALERIE, hd_data[, c("sampleID", "hd", "hd_log")], by = "sampleID") %>%
  left_join(., kdm_data[, c("sampleID", "kdm", "kdm_advance")], by = "sampleID") %>%
  left_join(., phenoage_data[, c("sampleID","phenoage","phenoage_advance")], by = "sampleID") 
```

### Summary statistics of calculated biological aging measures for the CALERIE at pre-intervention baseline

``` r
summary(newdata %>% filter(fu==0) %>% select(kdm, phenoage, hd, hd_log)) 
#>       kdm           phenoage           hd             hd_log     
#>  Min.   :17.89   Min.   :12.77   Min.   :0.5082   Min.   :1.552  
#>  1st Qu.:29.03   1st Qu.:28.02   1st Qu.:1.2929   1st Qu.:3.498  
#>  Median :34.19   Median :33.66   Median :1.5637   Median :3.952  
#>  Mean   :34.17   Mean   :33.30   Mean   :1.8743   Mean   :4.129  
#>  3rd Qu.:38.24   3rd Qu.:38.71   3rd Qu.:2.1281   3rd Qu.:4.636  
#>  Max.   :52.50   Max.   :51.71   Max.   :8.1349   Max.   :7.967  
#>  NAs    :13      NAs    :13      NAs    :13       NAs    :13
```
