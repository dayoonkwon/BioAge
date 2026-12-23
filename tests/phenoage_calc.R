#phenoage_calc() must stay finite when the mortality probability rounds to 1 or 0
library(BioAge)

#a fit written by hand, so that the test does not depend on the optimizer
fit = list(coef = data.frame(coef = c(0.0077, -18, 1, 0.08),
                             row.names = c("shape", "rate", "marker", "age")),
           m_n = -(exp(120 * 0.0077) - 1), m_d = 0.0077,
           BA_n = -0.0063, BA_d = 0.088, BA_i = 140)

#one unit of marker adds one unit to the linear predictor, which is 1 / BA_d years
marker = c(-50, 0, 8, 12, 50)
dat = phenoage_calc(data.frame(marker = c(marker, NA), age = 70), "marker", fit = fit)
stopifnot(all.equal(diff(dat$data$phenoage[1:5]), diff(marker) / fit$BA_d),
          is.na(dat$data$phenoage[6]),
          dat$fit$nobs == 5)

#an ordinary value agrees with the formula written with the probability
m = 1 - exp(fit$m_n * exp(-18 + 8 + 0.08 * 70) / fit$m_d)
stopifnot(all.equal(dat$data$phenoage[3], log(fit$BA_n * log(1 - m)) / fit$BA_d + fit$BA_i))

#original Phenotypic Age: finite for every complete row, equal to the values stored in NHANES4
bm = c("albumin_gL", "lymph", "mcv", "glucose_mmol", "rdw", "creat_umol", "lncrp", "alp", "wbc")
fit$coef = data.frame(coef = c(0.0077, -18, rep(0, 9), 0.08),
                      row.names = c("shape", "rate", bm, "age"))
orig = phenoage_calc(NHANES4, bm, fit = fit, orig = TRUE)$data$phenoage0
stored = !is.na(NHANES4$phenoage0)
stopifnot(identical(is.finite(orig), unname(complete.cases(NHANES4[, c(bm, "age")]))),
          all.equal(orig[stored], NHANES4$phenoage0[stored]))

#one complete row has no stored value because the probability rounds to 1 there
#the expected value is the original formula evaluated with 80 digits
stopifnot(all.equal(orig[is.finite(orig) & !stored], 126.66048011))
