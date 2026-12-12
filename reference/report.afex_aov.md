# Report afex ANOVA models

Create a report for models fitted with
[`afex::aov_ez()`](https://rdrr.io/pkg/afex/man/aov_car.html),
[`afex::aov_car()`](https://rdrr.io/pkg/afex/man/aov_car.html) or
[`afex::aov_4()`](https://rdrr.io/pkg/afex/man/aov_car.html). The report
describes the ANOVA table stored in the object, which is the table that
[`print()`](https://rdrr.io/r/base/print.html) shows. It therefore uses
the sphericity correction set with the `anova_table` argument of the
model. See
[`report.aov()`](https://easystats.github.io/report/reference/report.aov.md).

## Usage

``` r
# S3 method for class 'afex_aov'
report(x, ...)
```

## Arguments

- x:

  An object of class `afex_aov`.

- ...:

  Arguments passed to
  [`report.aov()`](https://easystats.github.io/report/reference/report.aov.md).

## Value

An object of class
[`report()`](https://easystats.github.io/report/reference/report.md).

## Examples

``` r
# \donttest{
library(afex)
#> ************
#> Welcome to afex. For support visit: http://afex.singmann.science/
#> - Functions for ANOVAs: aov_car(), aov_ez(), and aov_4()
#> - Methods for calculating p-values with mixed(): 'S', 'KR', 'LRT', and 'PB'
#> - 'afex_aov' and 'mixed' objects can be passed to emmeans() for follow-up tests
#> - Get and set global package options with: afex_options()
#> - Set sum-to-zero contrasts globally: set_sum_contrasts()
#> - For example analyses see: browseVignettes("afex")
#> ************
#> 
#> Attaching package: ‘afex’
#> The following object is masked from ‘package:lme4’:
#> 
#>     lmer
data(obk.long, package = "afex")
model <- aov_ez("id", "value", obk.long, between = "treatment", within = "phase")
#> Warning: More than one observation per design cell, aggregating data using `fun_aggregate = mean`.
#> To turn off this warning, pass `fun_aggregate = mean` explicitly.
#> Contrasts set to contr.sum for the following variables: treatment
report(model)
#> Type 3 ANOVAs only give sensible and informative results when covariates
#>   are mean-centered and factors are coded with orthogonal contrasts (such
#>   as those produced by `contr.sum`, `contr.poly`, or `contr.helmert`, but
#>   *not* by the default `contr.treatment`).
#> The Type III ANOVA with Greenhouse-Geisser correction suggests that:
#> 
#>   - The main effect of treatment is statistically not significant and large
#> (F(2.00, 13.00) = 2.91, p = 0.090; Eta2 (partial) = 0.31, 95% CI [0.00, 1.00])
#>   - The main effect of phase is statistically significant and large (F(1.74,
#> 22.64) = 19.29, p < .001; Eta2 (partial) = 0.60, 95% CI [0.35, 1.00])
#>   - The interaction between treatment and phase is statistically significant and
#> large (F(3.48, 22.64) = 5.43, p = 0.004; Eta2 (partial) = 0.46, 95% CI [0.14,
#> 1.00])
#> 
#> Effect sizes were labelled following Field's (2013) recommendations.
# }
```
