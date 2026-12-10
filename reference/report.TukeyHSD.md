# Report Tukey's honestly significant difference test

Report the pairwise comparisons from
[`stats::TukeyHSD()`](https://rdrr.io/r/stats/TukeyHSD.html), including
mean differences, simultaneous confidence intervals, and Tukey-adjusted
p-values.

## Usage

``` r
# S3 method for class 'TukeyHSD'
report(x, ...)

# S3 method for class 'TukeyHSD'
report_table(x, ...)

# S3 method for class 'TukeyHSD'
report_text(x, table = NULL, ...)
```

## Arguments

- x:

  An object of class `TukeyHSD`.

- ...:

  Arguments passed to or from other methods.

- table:

  A table from
  [`report_table()`](https://easystats.github.io/report/reference/report_table.md)
  for the same test result.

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
model <- aov(breaks ~ wool + tension, data = warpbreaks)
report(TukeyHSD(model, "tension", conf.level = 0.90))
#> Tukey's honestly significant difference test gave the following pairwise
#> comparisons:
#> 
#>   - tension: M-L (difference = -10.00, 90% CI [-18.13, -1.87], Tukey-adjusted p =
#> 0.034).
#>   - tension: H-L (difference = -14.72, 90% CI [-22.86, -6.59], Tukey-adjusted p =
#> 0.001).
#>   - tension: H-M (difference = -4.72, 90% CI [-12.86, 3.41], Tukey-adjusted p =
#> 0.447).
```
