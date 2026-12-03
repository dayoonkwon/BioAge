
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

### Table 1. Associations of biological aging measures with mortality

``` r
table_surv(data, agevar, label)
```

<table class="gmisc_table" style="border-collapse: collapse; margin-top: 1em; margin-bottom: 1em;">

<thead>

<tr>

<td colspan="7" style="text-align: left;">

Table 1. Associations of biological aging measures with mortality.
BioAge coefficients in the table are hazard ratios estimated from Cox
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
measurements.
</td>

</tr>

<tr>

<th style="border-bottom: 1px solid grey; border-top: 2px solid grey;">

</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Homeostatic Dysregulation
</th>

<th style="font-weight: 900; width: 300px; font-size: .83em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Log Homeostatic Dysregulation
</th>

</tr>

</thead>

<tbody>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: center;">

Hazard Ratio (95% CI)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Full Sample
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

8233
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

37512
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

48762
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

35885
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

35885
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

35885
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.48 (1.37, 1.61)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.48 (1.45, 1.52)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.28 (1.25, 1.31)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.44 (1.4, 1.49)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.34 (1.3, 1.38)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.45 (1.4, 1.5)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Gender
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Men
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

4113
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

18069
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

23529
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

17376
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

17376
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

17376
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.5 (1.36, 1.66)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.47 (1.42, 1.52)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.33 (1.29, 1.37)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.46 (1.4, 1.52)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.32 (1.28, 1.37)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.42 (1.35, 1.48)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Women
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

4120
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

19443
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

25233
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

18509
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

18509
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

18509
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.45 (1.28, 1.65)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.51 (1.45, 1.57)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.22 (1.18, 1.26)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.42 (1.35, 1.48)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.36 (1.31, 1.42)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.5 (1.41, 1.59)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Race
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

White
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

3936
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

17298
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

21789
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

16680
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

16680
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

16680
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.49 (1.34, 1.66)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.52 (1.47, 1.57)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.27 (1.24, 1.32)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.47 (1.41, 1.53)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.39 (1.34, 1.45)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.5 (1.43, 1.57)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Black
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1467
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

7215
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

9811
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

6809
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

6809
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

6809
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.62 (1.37, 1.92)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.41 (1.34, 1.49)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.28 (1.22, 1.34)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.37 (1.29, 1.45)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.34 (1.26, 1.42)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.48 (1.36, 1.62)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Other
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

2830
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

12999
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

17162
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

12396
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

12396
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

12396
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.6 (1.32, 1.94)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.46 (1.38, 1.54)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.28 (1.21, 1.34)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.41 (1.32, 1.51)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.3 (1.22, 1.37)
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

1.38 (1.28, 1.49)
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

People Aged 65 and Younger
</td>

</tr>

<tr>

<td colspan="7" style="width: 300px; font-size: .83em; font-weight: 900; text-align: left;">

Aged 65 and Younger
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; text-align: left;">

  n
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

6915
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

28690
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

37528
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

27510
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

27510
</td>

<td style="width: 300px; font-size: .83em; text-align: left;">

27510
</td>

</tr>

<tr>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

  BioAge
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.66 (1.48, 1.85)
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.64 (1.57, 1.72)
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.48 (1.42, 1.54)
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.6 (1.52, 1.68)
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.49 (1.42, 1.56)
</td>

<td style="width: 300px; font-size: .83em; border-bottom: 2px solid grey; text-align: left;">

1.62 (1.53, 1.72)
</td>

</tr>

</tbody>

</table>

### Table 2. Associations of biological aging measures with healthspan-related characteristics

The linear regression models and sample sizes in “Table 2” and “Table 3”
below are saved as part of the list structure. Regression model can be
drawn by typing `table`. Sample size can be drawn by typing `n`.

``` r
table2 = table_health(data,agevar,outcome = c("health","adl","lnwalk","grip_scaled"), label)

#pull table
table2$table
```

<table class="gmisc_table" style="border-collapse: collapse; margin-top: 1em; margin-bottom: 1em;">

<thead>

<tr>

<td colspan="7" style="text-align: left;">

Table 2. Associations of biological aging measures with
healthspan-related characteristics. Coefficients are from linear
regressions of healthspan-related characteristics on biological aging
measures. Outcome variables were standardized to have M=0, SD=1 for
analysis. Standardization was performed separately for men and women in
the case of grip strength. Walk speed was log transformed prior to
standardization to reduce skew. KDM Biological Age and Levine Phenotypic
Age measures were differenced from chronological age for analysis
(i.e. values = BA-CA). These differenced values were then standardized
to have M=0, SD=1 separately for men and women within the analysis
sample so that effect-sizes are denominated in terms of a sex-specific 1
SD unit increase in biological age advancement. Models included
covariates for chronological age and sex. The original KDM Biological
Age algorithm (left-most column) was projected onto data from NHANES
2007-2010 only because other NHANES IV waves did not include spirometry
measurements. The original Levine Phenotypic Age algorithm (second
column from left) was projected onto data from NHANES 1999-2010 and
2015-2023 only because the intervening waves did not include CRP
measurements. Walk speed was measured only in NHANES 1999-2002 and is
available only for participants aged 50 and older. Grip strength was
measured only in NHANES 2011-2014.
</td>

</tr>

<tr>

<th style="border-bottom: 1px solid grey; border-top: 2px solid grey;">

</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Homeostatic Dysregulation
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.77em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Log Homeostatic Dysregulation
</th>

</tr>

</thead>

<tbody>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: center;">

b (95% CI)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Full Sample
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.25 (0.23, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.2, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.14, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.18, 0.2)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.24 (0.23, 0.25)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.24 (0.23, 0.25)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.1, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.16, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.07, 0.09)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.13, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.11 (0.1, 0.13)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.11, 0.14)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.18, 0.24)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.05, 0.1)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.12, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.12, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.13, 0.2)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.02 (0.01, 0.04)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Gender
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Men
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.23 (0.2, 0.26)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.22 (0.2, 0.23)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.18, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.22 (0.21, 0.24)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.23 (0.21, 0.24)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.13, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.09 (0.07, 0.11)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.1, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.09 (0.07, 0.11)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.1 (0.08, 0.13)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.13, 0.2)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.04, 0.11)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.1 (0.07, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.09, 0.17)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0 (-0.02, 0.03)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Women
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.27 (0.24, 0.3)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.2, 0.23)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.12, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.17, 0.2)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.26 (0.24, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.26 (0.24, 0.28)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.09, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.17, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.07 (0.05, 0.09)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.12, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.13, 0.19)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.27 (0.22, 0.31)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.04, 0.12)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.15, 0.23)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.13, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.2 (0.15, 0.26)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.04 (0.01, 0.07)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Race
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

White
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.3 (0.27, 0.33)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.27 (0.26, 0.28)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.26 (0.24, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.25 (0.24, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.25 (0.24, 0.27)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.11, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.2 (0.18, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.06, 0.1)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.15, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.11, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.11, 0.16)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.24 (0.2, 0.28)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.1 (0.07, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.18 (0.14, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.11, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.12, 0.2)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

-0.03 (-0.05, 0)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Black
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.13, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.18)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.13, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.18)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.17, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.18, 0.24)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.1, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.07 (0.04, 0.1)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.11 (0.07, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.07, 0.17)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.07, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.01 (-0.06, 0.07)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.1 (0.03, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.01, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.11 (0.02, 0.2)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.01 (-0.03, 0.06)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Other
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.11, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.13, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.1, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.13, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.18 (0.16, 0.2)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.17, 0.21)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.09, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.13, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.09 (0.07, 0.12)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.09, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.1 (0.07, 0.13)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.16)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.1, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.01 (-0.04, 0.06)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.03, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.06 (0.01, 0.11)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.07 (0.01, 0.13)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.02 (-0.01, 0.05)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Age
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Age 20-40
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.17, 0.25)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.15, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.12, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.11, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.2 (0.17, 0.22)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.18)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.02 (-0.08, 0.13)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.06, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.03 (-0.02, 0.08)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.07 (0.02, 0.12)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.06 (0, 0.13)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.06 (0, 0.11)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.2 (0.16, 0.24)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Age 40-60
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.28 (0.25, 0.32)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.25 (0.24, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.19 (0.17, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.22 (0.21, 0.24)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.29 (0.27, 0.31)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.29 (0.27, 0.31)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.18 (0.09, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.12, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.04, 0.12)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.15 (0.1, 0.19)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.12, 0.22)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.22 (0.17, 0.27)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.12 (0.08, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.17 (0.13, 0.21)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.2 (0.16, 0.25)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.16, 0.26)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.01 (-0.03, 0.04)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.77em; font-weight: 900; text-align: left;">

Age 60-80
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.26 (0.22, 0.3)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.2, 0.23)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.12, 0.14)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.2, 0.23)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.24 (0.22, 0.25)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.28 (0.26, 0.3)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.11 (0.08, 0.15)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.14, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.07, 0.09)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.12, 0.16)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.11 (0.1, 0.13)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.13 (0.11, 0.15)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.21 (0.17, 0.25)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.08 (0.05, 0.12)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.1, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.14 (0.1, 0.17)
</td>

<td style="width: 600px; font-size: 0.77em; text-align: left;">

0.16 (0.12, 0.2)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

-0.02 (-0.05, 0.01)
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.77em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

</tr>

</tbody>

</table>

``` r
#pull sample sizes
table2$n
```

<table class="gmisc_table" style="border-collapse: collapse; margin-top: 1em; margin-bottom: 1em;">

<thead>

<tr>

<td colspan="7" style="text-align: left;">

Table 2.1. Sample sizes for regression in Table 2. Coefficients are from
linear regressions of healthspan-related characteristics on biological
aging measures.
</td>

</tr>

<tr>

<th style="border-bottom: 1px solid grey; border-top: 2px solid grey;">

</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Homeostatic Dysregulation
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Log Homeostatic Dysregulation
</th>

</tr>

</thead>

<tbody>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center;">

n
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Full Sample
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7885
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

36343
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

46634
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

35339
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

35339
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

35339
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2811
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14005
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18024
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13509
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13509
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13509
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3608
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3732
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3529
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3529
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3529
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9199
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Gender
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Men
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3973
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17585
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

22674
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17168
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17168
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17168
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1406
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6922
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

8908
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6715
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6715
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6715
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1798
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1870
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1768
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1768
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1768
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

4545
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Women
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3912
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18758
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

23960
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18171
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18171
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18171
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1405
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7083
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9116
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6794
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6794
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6794
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1810
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1862
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1761
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1761
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1761
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

4654
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Race
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

White
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3801
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17802
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

22056
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17387
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17387
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17387
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1536
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7467
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9320
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7256
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7256
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7256
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2123
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2173
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2098
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2098
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2098
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3845
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Black
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1397
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6538
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

8888
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6299
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6299
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6299
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

501
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2484
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3396
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2354
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2354
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2354
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

546
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

583
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

524
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

524
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

524
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2069
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Other
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2687
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12003
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15690
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11653
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11653
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11653
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

774
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

4054
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

5308
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3899
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3899
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3899
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

939
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

976
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

907
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

907
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

907
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3285
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Age
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 20-40
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2864
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11782
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15156
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11445
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11445
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11445
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

298
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1337
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1750
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1286
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1286
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1286
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3284
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 40-60
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2830
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11379
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14770
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11106
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11106
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11106
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

497
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2180
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2897
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2092
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2092
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2092
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1016
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1040
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

990
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

990
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

990
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3103
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 60-80
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  health
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2191
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12330
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15830
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12004
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12004
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12004
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  adl
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2016
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9620
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12481
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9319
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9319
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9319
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  lnwalk
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2134
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2217
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2091
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2091
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2091
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

  grip_scaled
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

2812
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

\-
</td>

</tr>

</tbody>

</table>

### Table 3. Associations of socioeconomic circumstances measures with measures of biological aging

``` r
table3 = table_ses(data,agevar,exposure = c("edu","annual_income","poverty_ratio"), label)

#pull table
table3$table
```

<table class="gmisc_table" style="border-collapse: collapse; margin-top: 1em; margin-bottom: 1em;">

<thead>

<tr>

<td colspan="7" style="text-align: left;">

Table 3. Associations of socioeconomic circumstances measures with
measures of biological aging. Coefficients are from linear regressions
of biological aging measures on measures of socioeconomic circumstances.
KDM Biological Age and Levine Phenotypic Age measures were differenced
from chronological age for analysis (i.e. values = BA-CA). These
differenced values were then standardized to have M=0, SD=1 separately
for men and women within the analysis sample. Socioeconomic
circumstances measures were standardized to M=0, SD=1 for analysis so
that effect-sizes are denominated in terms of a 1 SD unit improvement in
socioeconomic circumstances. Models included covariates for
chronological age and sex. The original KDM Biological Age algorithm
(left-most column) was projected onto data from NHANES 2007-2010 only
because other NHANES IV waves did not include spirometry measurements.
The original Levine Phenotypic Age algorithm (second column from left)
was projected onto data from NHANES 1999-2010 and 2015-2023 only because
the intervening waves did not include CRP measurements.
</td>

</tr>

<tr>

<th style="border-bottom: 1px solid grey; border-top: 2px solid grey;">

</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Homeostatic Dysregulation
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.69em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Log Homeostatic Dysregulation
</th>

</tr>

</thead>

<tbody>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: center;">

b (95% CI)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Full Sample
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.19 (-0.22, -0.17)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.07, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.1, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.13, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.12)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.17 (-0.19, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.11, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.12, -0.11)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.19 (-0.21, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.07, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.12, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Gender
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Men
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.21 (-0.24, -0.18)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.09, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.11, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.1)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.16 (-0.19, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.12, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.12, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.12, -0.09)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.18 (-0.21, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.14, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.14, -0.11)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Women
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.18 (-0.21, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.07, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.1, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.18 (-0.21, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.09, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.15, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.14, -0.11)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.19 (-0.22, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.16, -0.14)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.07, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.15, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.15, -0.12)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Race
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

White
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.24 (-0.27, -0.21)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.18 (-0.2, -0.17)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.12)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.18 (-0.21, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.16, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.09, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.16 (-0.18, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.14, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.13, -0.11)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.19 (-0.22, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.16 (-0.17, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.09, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.17 (-0.19, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.14, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.14, -0.11)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Black
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.17, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.03 (-0.06, 0)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.07, -0.03)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.11, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.08, -0.04)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.18, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.12, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.14, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.13, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.06)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.17, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.16, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.09, -0.04)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.13, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.13, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.11, -0.06)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Other
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.13, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.01 (-0.03, 0)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.07, -0.04)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.07, -0.04)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.11, -0.08)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.13, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.03 (-0.05, -0.01)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.04 (-0.06, -0.03)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.06)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.12 (-0.15, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.04 (-0.05, -0.02)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.09, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.11, -0.07)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Age
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Age 20-40
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.18, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.02 (-0.03, -0.01)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.07)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.12, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.06 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.01 (-0.02, 0)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.06, -0.03)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.03 (-0.05, -0.02)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.07, -0.03)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.16, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.01 (-0.02, 0)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.06, -0.03)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.06, -0.04)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.05)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Age 40-60
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.2 (-0.24, -0.17)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.09, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.09, -0.06)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.09 (-0.11, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.15, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.15, -0.12)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.19 (-0.23, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.17, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.08 (-0.1, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.17, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.16, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.17, -0.13)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.2 (-0.23, -0.16)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.17 (-0.19, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.07 (-0.08, -0.05)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.15, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.16, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.15 (-0.17, -0.14)
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.69em; font-weight: 900; text-align: left;">

Age 60-80
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.24 (-0.28, -0.2)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.05 (-0.07, -0.03)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.12, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.11 (-0.13, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.16 (-0.18, -0.15)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.16, -0.13)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.24 (-0.29, -0.19)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.12, -0.07)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.1 (-0.12, -0.08)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.13 (-0.15, -0.11)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.16 (-0.19, -0.14)
</td>

<td style="width: 600px; font-size: 0.69em; text-align: left;">

-0.14 (-0.16, -0.12)
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.25 (-0.3, -0.21)
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.12 (-0.14, -0.1)
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.11 (-0.13, -0.09)
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.14 (-0.16, -0.13)
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.2 (-0.22, -0.18)
</td>

<td style="width: 600px; font-size: 0.69em; border-bottom: 2px solid grey; text-align: left;">

-0.17 (-0.19, -0.16)
</td>

</tr>

</tbody>

</table>

``` r
#pull sample sizes
table3$n
```

<table class="gmisc_table" style="border-collapse: collapse; margin-top: 1em; margin-bottom: 1em;">

<thead>

<tr>

<td colspan="7" style="text-align: left;">

Table 3.1: Sample sizes for regression in Table 3. Coefficients are from
linear regressions of biological aging measures on measures of
socioeconomic circumstances.
</td>

</tr>

<tr>

<th style="border-bottom: 1px solid grey; border-top: 2px solid grey;">

</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-KDM Biological Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Modified-Levine Phenotypic Age Advancement
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Homeostatic Dysregulation
</th>

<th style="font-weight: 900; width: 600px; font-size: 0.8em; border-bottom: 1px solid grey; border-top: 2px solid grey; text-align: center;">

Log Homeostatic Dysregulation
</th>

</tr>

</thead>

<tbody>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center;">

n
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Full Sample
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

8233
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

42794
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

54203
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

41012
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

41012
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

41012
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7552
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

34249
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

44601
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

32814
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

32814
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

32814
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7552
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

38843
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

49330
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

37277
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

37277
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

37277
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Gender
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Men
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

4115
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

20446
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

25986
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19703
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19703
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19703
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3784
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16567
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

21576
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15949
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15949
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15949
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3784
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18628
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

23700
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17966
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17966
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17966
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Women
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

4118
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

22348
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

28217
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

21309
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

21309
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

21309
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3768
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17682
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

23025
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16865
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16865
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16865
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3768
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

20215
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

25630
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19311
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19311
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19311
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Race
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

White
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3936
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

20467
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

25040
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19765
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19765
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19765
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3727
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16196
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

20453
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15641
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15641
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15641
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3727
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

19017
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

23346
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18392
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18392
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18392
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Black
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1468
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7817
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10432
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7385
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7385
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7385
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1336
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6526
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

8886
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6164
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6164
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6164
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

1336
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

7025
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

9405
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6639
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6639
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

6639
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Other
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2829
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14510
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18731
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13862
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13862
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13862
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2489
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11527
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15262
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11009
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11009
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11009
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2489
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12801
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16579
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12246
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12246
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12246
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: center; border-top: 1px solid #BEBEBE;">

Stratified by Age
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 20-40
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

3014
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14282
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

18077
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13635
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13635
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13635
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2791
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11951
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15458
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11428
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11428
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11428
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2791
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13109
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

16644
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12543
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12543
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12543
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 40-60
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2961
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13309
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17154
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12797
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12797
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12797
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2714
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10823
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14299
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10398
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10398
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10398
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2714
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

12162
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

15685
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11710
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11710
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

11710
</td>

</tr>

<tr>

<td colspan="7" style="width: 600px; font-size: 0.8em; font-weight: 900; text-align: left;">

Age 60-80
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  edu
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2258
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

14058
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

17786
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13537
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13537
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13537
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

  annual_income
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

2047
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10449
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

13779
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10047
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10047
</td>

<td style="width: 600px; font-size: 0.8em; text-align: left;">

10047
</td>

</tr>

<tr>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

  poverty_ratio
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

2047
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

12546
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

15936
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

12083
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

12083
</td>

<td style="width: 600px; font-size: 0.8em; border-bottom: 2px solid grey; text-align: left;">

12083
</td>

</tr>

</tbody>

</table>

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
#>       kdm            phenoage           hd             hd_log     
#>  Min.   : 9.531   Min.   :12.77   Min.   :0.5082   Min.   :1.552  
#>  1st Qu.:22.884   1st Qu.:28.02   1st Qu.:1.2929   1st Qu.:3.498  
#>  Median :28.219   Median :33.66   Median :1.5637   Median :3.952  
#>  Mean   :29.945   Mean   :33.30   Mean   :1.8743   Mean   :4.129  
#>  3rd Qu.:35.768   3rd Qu.:38.71   3rd Qu.:2.1281   3rd Qu.:4.636  
#>  Max.   :59.143   Max.   :51.71   Max.   :8.1349   Max.   :7.967  
#>  NAs    :1        NAs    :13      NAs    :13       NAs    :13
```
