# Report causal mediation analyses

Create reports for causal mediation analyses from
[`mediation::mediate()`](https://rdrr.io/pkg/mediation/man/mediate.html).
The text names the treatment and the mediator and reports the average
causal mediation effect (ACME), the average direct effect (ADE), the
total effect, and the proportion mediated. When the effects differ
between the control and treated conditions (nonlinear outcome models or
treatment-mediator interactions), the text reports their averages.

## Usage

``` r
# S3 method for class 'mediate'
report(x, ...)

# S3 method for class 'mediate'
report_table(x, ci = x$conf.level, ...)

# S3 method for class 'mediate'
report_text(x, table = NULL, ...)
```

## Arguments

- x:

  An object of class `mediate`.

- ...:

  Arguments passed to or from other methods.

- ci:

  Confidence level of the intervals. Defaults to the `conf.level` used
  in
  [`mediation::mediate()`](https://rdrr.io/pkg/mediation/man/mediate.html).

- table:

  A table from
  [`report_table()`](https://easystats.github.io/report/reference/report_table.md)
  for the same object.

## Value

[`report()`](https://easystats.github.io/report/reference/report.md)
returns a
[`report()`](https://easystats.github.io/report/reference/report.md)
object.
[`report_table()`](https://easystats.github.io/report/reference/report_table.md)
returns a
[`report_table()`](https://easystats.github.io/report/reference/report_table.md)
object.
[`report_text()`](https://easystats.github.io/report/reference/report_text.md)
returns a
[`report_text()`](https://easystats.github.io/report/reference/report_text.md)
object.

## Examples

``` r
# \donttest{
library(mediation)
#> Loading required package: MASS
#> 
#> Attaching package: ‘MASS’
#> The following object is masked from ‘package:dplyr’:
#> 
#>     select
#> Loading required package: mvtnorm
#> 
#> Attaching package: ‘mvtnorm’
#> The following object is masked from ‘package:modelbased’:
#> 
#>     standardize
#> Loading required package: sandwich
#> mediation: Causal Mediation Analysis
#> Version: 4.5.1
data(jobs)
b <- lm(job_seek ~ treat + econ_hard + sex + age, data = jobs)
c <- lm(depress2 ~ treat + job_seek + econ_hard + sex + age, data = jobs)
model <- mediate(b, c, sims = 50, treat = "treat", mediator = "job_seek")
report(model)
#> We conducted a causal mediation analysis of the effect of treat on depress2
#> through the mediator job_seek (quasi-Bayesian approximation, 50 simulations).
#> The average causal mediation effect (ACME) is statistically non-significant
#> (estimate = -0.02, 95% CI [-0.05, 5.91e-03], p = 0.200). The average direct
#> effect (ADE) is statistically non-significant (estimate = -0.02, 95% CI [-0.12,
#> 0.05], p = 0.640). The total effect is statistically non-significant (estimate
#> = -0.04, 95% CI [-0.16, 0.03], p = 0.360). The proportion mediated is 0.26 (95%
#> CI [-3.81, 2.45], p = 0.400).
# }
```
