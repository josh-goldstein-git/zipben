ZIP-code Social Security benefits and longevity in the BUNMD
================

This vignette links a 20,000-person sample of the Berkeley Unified
Numident Mortality Database (BUNMD) to `zip_ben`, the average monthly
Social Security benefit of retired workers in each person’s ZIP code of
residence at death. It then asks whether people from higher-benefit ZIP
codes live longer.

`zip_ben` is a neighborhood measure of lifetime earnings: benefits are
set by a worker’s earnings history, so ZIP codes where retirees get
larger checks are ZIP codes of people who earned more.

## Data

``` r
library(data.table)

## 20,000 BUNMD deaths, cohorts 1910-1919, deaths
## 1988-2005 (see data-raw/make_bunmd_sample.R)
bunmd <- fread("data/bunmd_vignette_sample.csv",
               colClasses = list(character = "zip5"))

## SSA 2005 OASDI beneficiaries by ZIP code. Keep the
## ZIP rows; the rest are state and office totals.
oasdi <- fread("data/oasdi_zip05_combined_new.csv",
               colClasses = list(character = "zip"))
zipben <- oasdi[!is.na(zip_ben), .(zip, zip_ben)]

d <- merge(bunmd, zipben, by.x = "zip5", by.y = "zip")
nrow(d)
```

    ## [1] 20000

``` r
summary(d$zip_ben)  # $1000s per month
```

    ##    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
    ##  0.3614  0.9385  1.0006  0.9986  1.0610  1.6066

`zip_ben` is in thousands of dollars per month, so the median ZIP code’s
retirees received about \$1001 a month in 2005.

## Longevity by ZIP-code benefit level

Everyone in the sample died between 1988 and 2005, so age at death is
compared within birth cohorts. The regression includes cohort and sex
fixed effects.

``` r
fit <- lm(death_age ~ zip_ben + factor(byear) +
              factor(sex), data = d)
coef(summary(fit))["zip_ben", ]
```

    ##     Estimate   Std. Error      t value     Pr(>|t|) 
    ## 3.036901e+00 3.181139e-01 9.546583e+00 1.490095e-21

``` r
confint(fit)["zip_ben", ]
```

    ##    2.5 %   97.5 % 
    ## 2.413371 3.660430

Each additional \$1,000 of average monthly benefit is associated with
about 3.0 more years of life. A more useful scale is one standard
deviation of `zip_ben` (\$106), which is worth about 0.3 years.

The same regression on the full BUNMD (6.7 million people born 1910-1919
with matched ZIP codes) gives 2.8 years per \$1,000 (SE 0.02).

``` r
## Age at death net of cohort, plus the overall mean
d[, age_adj := death_age - mean(death_age) +
        mean(d$death_age), by = byear]
## Mean in each twentieth of zip_ben
d[, q := cut(zip_ben,
             quantile(zip_ben, 0:20 / 20),
             include.lowest = TRUE, labels = FALSE)]
qm <- d[, .(zip_ben = mean(zip_ben),
            age = mean(age_adj),
            se = sd(age_adj) / sqrt(.N)), by = q]

par(mar = c(4.5, 4.5, 1, 1))
plot(qm$zip_ben, qm$age, pch = 19,
     ylim = range(qm$age + c(-2, 2) * max(qm$se)),
     xlab = "ZIP-code mean retired-worker benefit, 2005 ($1000s/month)",
     ylab = "Mean age at death (cohort-adjusted)")
abline(lm(age_adj ~ zip_ben, d), col = "firebrick", lwd = 2)
arrows(qm$zip_ben, qm$age - 1.96 * qm$se,
       qm$zip_ben, qm$age + 1.96 * qm$se,
       angle = 90, code = 3, length = 0.03)
```

![](figures/figure-1.png)<!-- -->

Points are mean age at death in each twentieth of `zip_ben` (1,000
people each), with 95% confidence intervals. The red line is the
individual-level regression.

## Caveats

- **Truncation.** Deaths are observed only from 1988 to 2005, so a
  regression of age at death understates differences in life expectancy.
  The `gompertztrunc` R package fits mortality models that account for
  this.
- **ZIP code at death.** Residence is recorded at death, not earlier in
  life, so it reflects any moves in old age.
- **Ecological measure.** `zip_ben` describes a person’s neighbors, not
  the person.
