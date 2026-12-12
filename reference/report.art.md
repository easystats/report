# Report aligned rank transform models

Create a report for models fitted with
[`ARTool::art()`](https://rdrr.io/pkg/ARTool/man/art.html). The report
describes the ANOVA of the aligned rank transformed data, see
[`report.aov()`](https://easystats.github.io/report/reference/report.aov.md).

## Usage

``` r
# S3 method for class 'art'
report(x, ...)
```

## Arguments

- x:

  An object of class `art`.

- ...:

  Arguments passed to
  [`report.aov()`](https://easystats.github.io/report/reference/report.aov.md).

## Value

An object of class
[`report()`](https://easystats.github.io/report/reference/report.md).

## Examples

``` r
# \donttest{
library(ARTool)
model <- art(Sepal.Length ~ Species, data = iris)
report(model)
#> The ANOVA of aligned rank transformed data suggests that:
#> 
#>   - The main effect of Species is statistically significant and large (F(2, 147)
#> = 136.85, p < .001; Eta2 (partial) = 0.65, 95% CI [0.58, 1.00])
#> 
#> Effect sizes were labelled following Field's (2013) recommendations.
# }
```
