# report (devel)

New features

* `report_sample()` gains the argument `test` (default `FALSE`). With `by`, `test = TRUE` adds a column `p` with the p-value of a group test per variable: Welch t-test or Welch one-way ANOVA for numeric variables with `centrality = "mean"`, Wilcoxon rank-sum or Kruskal-Wallis test with `centrality = "median"`, and the chi-squared test for categorical variables, or Fisher's exact test for 2x2 tables with any expected count below 5. Tests are not available with `weights` (#72).

* `report()` and the other `report_*()` functions support cumulative link models from `ordinal::clm()` and `ordinal::clmm()` (#267).

Bug fixes

* `report()` now supports `survival::survfit()` objects. The text reports the number of observations, the number of events and the median survival time with its confidence interval for the whole sample or each stratum. `report_table()` returns the same values as a table. Together with the Cox, conditional logistic and parametric survival model descriptions, this closes the survival model support request (#150).

* `report()` now supports `afex_aov` models from the afex package. It reports the ANOVA table stored in the model, which `print()` shows, and names its sphericity correction. ANOVA reports include the denominator degrees of freedom when the table stores them as `df_error`, e.g. for `afex` and `lmerTest` tables (#147, #425).

* `report()` now supports `ARTool::art()` models and reports the ANOVA of the aligned rank transformed data. Reports of ARTool `anova()` tables name the aligned rank transform, include the residual degrees of freedom, and use the term names for models with `Error()` terms. Terms listed more than once, in several error strata or with `anova(all.rows = TRUE)`, get the stratum or the aligned term in their name (#337).

* `report()` now supports `mediation::mediate()` objects. The text reports the ACME, the ADE, the total effect and the proportion mediated with intervals at the confidence level of the model. For nonlinear outcome models and treatment-mediator interactions, it reports the averages over the control and treated conditions (#485).

* `report()` now supports `geepack::geeglm()` models. The text names generalized estimating equations as the estimation method, the clustering variable and the working correlation structure, and no longer calls the model a mixed model (#233).

* `report()` for `mcnemar.test()`, `binom.test()`, `fligner.test()` and `mantelhaen.test()` results now stops with an error naming the unsupported test instead of failing with "object 'out' not found".

* `report()` and `format_model()` describe `coxph` models as Cox proportional hazards models and `clogit` models as conditional logistic models, instead of logistic models. All `survreg` models are described as survival models, instead of logistic or linear models for some distributions (#150).

* `report()` keeps `OR`, `RR`, and `IRR` labels when the parameter table's
  `Component` column is entirely `NA` (#182).

* `report()` names the reference level in the intercept sentence for factors created in the formula, e.g. `as.factor(cyl)`, instead of reporting `cyl = 0`.

* `report()` labels exponentiated coefficients as `OR` (logit link), `RR` or `IRR` (log link), and their standardized versions as `Std. OR`, `Std. RR` or `Std. IRR`, instead of `beta` when `exponentiate = TRUE` (#182).

* `report()` with `exponentiate = TRUE` or `exponentiate = "nongaussian"` uses 1 as the null value for the direction of exponentiated estimates, such as odds ratios, so an estimate below 1 is described as negative. `report_effectsize()` interprets exponentiated standardized estimates on the log scale, so its effect size labels no longer change with `exponentiate`.

* `report_table()` for `bayesfactor_models` objects no longer fails when printed, because the table no longer contains an unnamed `log_BF` column (#323).

* Linear model reports handle models without an intercept and omit reference-level wording when contrasts have no unique reference level (#156).

* `report()` now reports intercept-only linear models with composite responses without refitting them to obtain standardized coefficients (#296).

## New supported model classes

* `report()` supports `survey::svyglm()` models (#173). Standardized parameters
  use the `"basic"` method with design-weighted SDs. The text lists the model
  predictors and names the survey-weighted estimating equations. The table
  reports the design-based AIC and omits AICc, BIC, sigma and adjusted R2.

* `report()` supports `betareg` models and labels their pseudo R2 as Ferrari's
  R2. `report()` and `format_model()` describe beta regression models, including
  `glmmTMB` models with a beta family, as beta models instead of logistic models
  (#386).

* `report()` supports `TukeyHSD()` results, including mean differences,
  simultaneous confidence intervals, and Tukey-adjusted p-values (#259).

* `report()` now supports `afex_aov` models from the afex package. It reports
  the ANOVA table stored in the model, which `print()` shows, and names its
  sphericity correction. ANOVA reports include the denominator degrees of
  freedom when the table stores them as `df_error`, e.g. for `afex` and
  `lmerTest` tables (#147, #425).

* `report()` now supports `ARTool::art()` models and reports the ANOVA of the
  aligned rank transformed data. Reports of ARTool `anova()` tables name the
  aligned rank transform, include the residual degrees of freedom, and use the
  term names for models with `Error()` terms. Terms listed more than once, in
  several error strata or with `anova(all.rows = TRUE)`, get the stratum or the
  aligned term in their name (#337).

* `report()` now supports `mediation::mediate()` objects. The text reports the
  ACME, the ADE, the total effect and the proportion mediated with intervals at
  the confidence level of the model. For nonlinear outcome models and
  treatment-mediator interactions, it reports the averages over the control and
  treated conditions (#485).

* `report()` now supports `geepack::geeglm()` models. The text names generalized
  estimating equations as the estimation method, the clustering variable and the
  working correlation structure, and no longer calls the model a mixed model
  (#233).

* `report()` handles `var.test()` results and reports the F statistic with both
  degrees of freedom, the p-value, and the variance ratio with its confidence
  interval (#238).

## Changes

* `report()` names the type of sums of squares in ANOVA reports, for example
  "The Type III ANOVA suggests that:", using the type returned by
  `parameters::model_parameters()` (#159).

* `report()` works for `anova()` tables of model comparisons (`lm`, `glm`),
  sequential analyses of deviance (`glm`) and `anova()` of `lmer` models (#53),
  and for `car::leveneTest()` (#53, #257). Comparisons report the F or
  chi-squared test of each model against the previous one. For `lmer` models,
  denominator degrees of freedom and p-values are reported only if available,
  which requires lmerTest.

* `report()` for linear models and `estimate_contrasts` objects writes "not
  statistically significant" instead of "statistically non-significant" (#158).

* `report()` for ANOVA models obtains effect sizes from
  `parameters::model_parameters()` and gains the argument `es_type` (`"eta"`,
  `"omega"` or `"epsilon"`). Non-partial omega squared was labeled "Epsilon2"
  and is now labeled "Omega2" (#108).

* `report()` adds `(approximate)` to the label of the effect size of a t-test
  when *effectsize* computed it from the test statistic because the data of the
  test could not be retrieved, for example for a formula test that is called
  inside a function (#184). `report_effectsize()` stores this in the
  `approximate` attribute. The documentation of `report.htest()` describes how
  to obtain the exact effect size.

* `report()` labels exponentiated coefficients as `OR` (logit link), `RR` or
  `IRR` (log link), and their standardized versions as `Std. OR`, `Std. RR` or
  `Std. IRR`, instead of `beta` when `exponentiate = TRUE` (#182).

* `report()` displays the grouping label without the `as.factor()` wrapper in
  Kruskal-Wallis test summaries (#401).

* `report()` and `format_model()` now describe multinomial and ordinal models
  with a logit or probit link as "multinomial logistic", "ordinal logistic", or
  "ordinal probit" models, instead of "logistic" or "probit" models (@jmgirard,
  #616).

## Bug fixes

* `report()` for `mcnemar.test()`, `binom.test()`, `fligner.test()` and
  `mantelhaen.test()` results now stops with an error naming the unsupported
  test instead of failing with "object 'out' not found".

* `report()` for `BFBayesFactor` objects with linear models, such as
  `BayesFactor::lmBF()` and `anovaBF()`, no longer fails with the error `the
  condition has length > 1`. `report()` reports the model comparison (#410).

* `report_table()` for linear models matches the standardized coefficients of
  terms such as `factor(cyl)` to their parameters, so they are no longer printed
  in separate rows without a parameter name (#4).

* `report()` keeps `OR`, `RR`, and `IRR` labels when the parameter table's
  `Component` column is entirely `NA` (#182).

* `report()` names the reference level in the intercept sentence for factors
  created in the formula, e.g. `as.factor(cyl)`, instead of reporting `cyl = 0`.

* `report()` with `exponentiate = TRUE` or `exponentiate = "nongaussian"` uses 1
  as the null value for the direction of exponentiated estimates, such as odds
  ratios, so an estimate below 1 is described as negative. `report_effectsize()`
  interprets exponentiated standardized estimates on the log scale, so its
  effect size labels no longer change with `exponentiate`.

* `report_table()` for `bayesfactor_models` objects no longer fails when
  printed, because the table no longer contains an unnamed `log_BF` column
  (#323).

* Linear model reports handle models without an intercept and omit
  reference-level wording when contrasts have no unique reference level (#156).

* `report()` now reports intercept-only linear models with composite responses
  without refitting them to obtain standardized coefficients (#296).

* Hypothesis-test reports now label one-sided confidence intervals (#205, #199).

* Fixed `report()` for survey logistic models by retaining t-test degrees of
  freedom, and removed partial matching of degrees-of-freedom columns in
  linear-model statistics (#613, #228). Supplied performance tables are now
  reused, avoiding unnecessary model refits and repeated diagnostics.

* `report()` now preserves the test statistic and p-value from `shapiro.test()`
  and `bartlett.test()`, and includes degrees of freedom for `bartlett.test()`
  (#256).

* Fixed confidence interval headers in `report_table()` for hypothesis tests
  using a non-default confidence level (#408).

* `report()` now includes the instruments in the formula it prints for `ivreg`
  models (#281).

* Fixed an issue in `report()` where the reference level for logical predictors
  was incorrectly displayed as `[?]` instead of `FALSE` for the intercept
  (@M-Colley, #598).

* `report()` preserves data-frame reports and variable names when only one
  supported column remains.

* Fixed `report()` text for `stanreg` and `brmsfit` models with predictors out
  of alphabetical order, which gave parameters the wrong Rhat and ESS. Earlier
  reports of such models had wrong values (@jmgirard, #343).

* Fixed `report()` for character vectors when `n_entries = "all"`, and corrected
  empty summaries when `n_entries = 0` or there are no observed entries.

* Fixed `report()` for `stanreg` and `brmsfit` models, where the text no longer
  showed ESS with recent versions of *bayestestR*. It now shows the tail ESS
  (@jmgirard, #343).

* Fixed `report()` for numeric vectors ignoring `n = TRUE` in summary text and
  tables.

* Fixed an issue in `report()` where the random effects of mixed models named
  only the first grouping factor, or named a random slope instead of its
  grouping factor. Interaction grouping factors such as `island:sex` are now
  described as "the interaction of island and sex" (@jmgirard, #616).

* Fixed factor reports when a real level is named `"missing"`, and corrected
  automatic percentages in factor summaries.

* Structural equation model reports preserve the sign and integer part of fit
  indices, and Bayesian diagnostics filter `only_when_insufficient` per
  parameter and support bulk effective sample size columns.

* Fixed duplicated report text for data frames grouped by multiple variables.

New features

* `report()` supports `t_test()`, `wilcox_test()` and the pairwise tests of the rstatix package (#111).

* `report()` supports `betareg` models and labels their pseudo R2 as Ferrari's R2. `report()` and `format_model()` describe beta regression models, including `glmmTMB` models with a beta family, as beta models instead of logistic models (#386).

* `report()` names the type of sums of squares in ANOVA reports, for example "The Type III ANOVA suggests that:", using the type returned by `parameters::model_parameters()` (#159).

* `report()` supports `TukeyHSD()` results, including mean differences, simultaneous confidence intervals, and Tukey-adjusted p-values (#259).

# report 0.6.4

## New features

* `report_ai()`: add support for `glm`, `merMod` (`lme4`), and `glmmTMB` model classes.

* `report_ai()`: `## Model` section now includes a CI / degrees-of-freedom estimation line (e.g., `Inference: 95% CI [Satterthwaite df]`) when the information is available from `parameters::model_parameters()`.

* `report_ai.default()`: instead of stopping with an error, now emits a warning and falls back to the standard `report()` output so that documents continue to render for unsupported model classes.

* `report()`: new `audience` argument (`"humans"` (default) or `"ai"`). When `"ai"`, `report()` delegates to `report_ai()`. The default can be set globally via `options(report_audience = "ai")`.

* New vignette: *AI-Optimized Reports* — explains `report_ai()`, the `audience` argument, and how to convert an entire Quarto document with a single option.

## Bug fixes

* `report_participants()`: fix CRAN failure on r-devel due to `row names contain missing values` error by replacing `datawizard::data_tabulate()` with a direct `table()` call for country and race frequency tables (#593).

* Fix `report()` crash when character vector has only one unique value (#578).

# report 0.6.3

## Bug fixes

* Hotfix patch for change in `attr()` in R-devel (#590) to prevent CRAN removal.

# report 0.6.2

## Bug fixes

* Fixed issue where `report_effectsize.htest()` called internal effectsize functions with undefined `table` parameter (#459)
* `report.brmsfit()`: significantly improved performance by using faster `method = "basic"` instead of `method = "refit"` for effect size calculation, reducing execution time from hours to minutes for large Bayesian models (#568)
* `report.brmsfit()`: fix issue where report text was printed multiple times when different parameters had different priors (#543)
* Fixed duplicated text output in `report()` for glmmTMB objects by addressing both regex pattern and redundant CI information concatenation in `report_info.lm()` (#481)
* Fixed issue with missing effect size for the Intercept term in type 3 anova tables (#451)

## Minor changes
* Fixed a lot of linting issues across the package.
* Increased test coverage across the package.

# report 0.6.1

## Bug fixes

* Fixed CRAN check failures.

# report 0.6.0

## Minor changes

* `report_htest_chi2` stops supporting rule "chen2010" (following change in `effectsize`).

# report 0.5.9

## Breaking

* Arguments named `group`, `at` and `group_by` will be deprecated in future
  releases. of _easystats_ packages. Please use `by` instead. This affects
  following functions in *report*:

  * `report_participants()`
  * `report_sample()`

## Minor changes

* `report` now supports reporting of Bayesian model comparison with variables of class `brms::loo_compare`.
* `report` now supports reporting of BayesFactor objects with variables of class `BFBayesFactor`.
* `report_sample()` now suggests valid column names for misspelled columns in the `select`, `by`, `weights` and `exclude` arguments.

## Bug fixes

* Fixed issues with incorrectly passing additional arguments to downstream
  functions in `report()` for `htest` objects.

# report 0.5.8

## New features

* `report_s()` to report the interpretation of S- and p-values in an easy-to-understand
  language.

## Major Changes

* This release changes the licensing model of `{report}` to an MIT license.

## Minor changes

* `report` now supports variables of class `htest` for the Chi2, Friedman test, Fisher's exact test, and Kruskal-Wallis.

* `report` now supports variables of class `Date`, treating them like factors.

* `report` now supports objects of class `estimate_contrasts`, from easystats'
  `modelbased::estimate_contrasts`, outputting either the results in text form,
  or as a table.

* `report_sample`
  * now reports the weighted number of observations when data
  is both grouped an weighted.
  * gains `ci`, `ci_method` and `ci_adjust` arguments, to compute
  confidence intervals for proportions of factor levels. Currently, two different
  methods (*Wald* and *Wilson*) are available.
  * now works on grouped data frame, using the defined groups as
  values for the `group_by` argument.
  * can now summarize data based on more than one grouping variable
  (i.e. `group_by` is allowed to be longer than 1).

* The `print` method for `report_sample` gains a `layout` argument, to print
  tables either in `"horizontal"` or `"vertical"` layout.

## Bug fixes

* Fixed issue in `report_participants`, which did not print the `"gender"`
  category for grouped output when that argument was written in lower-case.
  Gender now also supports more alternate spellings, and age converts the
  respective column to numeric.

* Fixed printing issue for intercept-only models.

# report 0.5.7

Hotfix for CRAN reverse dependency compatibility.

# report 0.5.6

## Breaking Changes

- The minimum needed R version has been bumped to `3.6`.

## Minor changes

* `report_sample` improvement
  * Gains an `n` argument to also optionally include sample size.
  * Fixes bug whereas the `total` parameter was not respected.

* `report_effectsize` improvement
  * For `t.test` (htest) objects, now support the `type` (one of `c("d", "g")`)
    and `rules` (one of `c"cohen1988", "sawilowsky2009", "gignac2016")`)
    arguments.

# report 0.5.5

## Breaking CHANGES

* The minimum needed R version is now bumped to 3.5.

## Minor changes

* `report_participants` improvement (@rempsyc, #260)

    * Now correctly reports NA values as % missing

    * Adds support for country and race demographic information

## Bug fixes

* Fixed bug with truncated output about confidence interval distribution in
  `report()`.

# report 0.5.1

* Hotfix release to fix failing tests and to unarchive package on CRAN.

# report 0.5.0

## Breaking CHANGES

* The following functions have been removed from `{report}` and now live in
  [`{datawizard}`](https://easystats.github.io/datawizard/reference/index.html)
  package:

Data wrangling helpers:

- `data_addprefix()`

- `data_addsuffix()`

- `data_findcols()`

- `data_remove()`

- `data_rename()`

- `data_reorder()`

Text formatting helpers:

- `format_text()`

- `text_fullstop()`

- `text_lastchar()`

- `text_concatenate()`

- `text_paste()`

- `text_remove()`

- `text_wrap()`

## Major Changes

* Reporting participant's sex/gender information has improved (thanks to
  @drfeinberg, #212)

    - Separated sex and gender into different searches/columns

    - Sex is reported % female, % male, % other, % missing if any cases are missing

    - Gender is reported % Women, % Men, % Non-Binary, % missing if any cases are missing

    - Age reports % missing if any cases are missing.

# report 0.4.0

* Maintenance release.

# report 0.3.5

* Fixed issue with possibly wrong numbers in the `total` column from
  `report_sample()`, when grouping variable contained missing values.

# report 0.3.1

* Added support for models of class `ivreg` (*ivreg*).

# report 0.3.0

* Initial release of the package.
