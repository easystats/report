---
title: "report: Automated Reporting of Results and Statistical Models in R"
tags:
  - R
  - easystats
authors:
- affiliation: 1
  name: Dominique Makowski
  orcid: 0000-0001-5375-9967
- affiliation: 2
  name: Indrajeet Patil
  orcid: 0000-0003-1995-6531
- affiliation: 3
  name: Mattan S. Ben-Shachar
  orcid: 0000-0002-4287-4801
- affiliation: 4
  name: Brenton M. Wiernik^[Brenton Wiernik is currently an independent researcher and Research Scientist at Meta, Demography and Survey Science. The current work was done in an independent capacity.]
  orcid: 0000-0001-9560-6336
- affiliation: 5
  name: Daniel Lüdecke
  orcid: 0000-0002-8895-3206
  
affiliations:
- index: 1
  name: Nanyang Technological University, Singapore
- index: 2
  name: cynkra Analytics GmbH, Germany
- index: 3
  name: Ben-Gurion University of the Negev, Israel
- index: 4
  name: Independent Researcher
- index: 5
  name: University Medical Center Hamburg-Eppendorf, Germany
    
date: "2022-10-09"
bibliography: paper.bib
output: rticles::joss_article
csl: apa.csl
journal: JOSS
link-citations: yes
---



# Summary

The `{report}` package for the R programming language [@base2021] converts statistical models, hypothesis tests and data frames into text and tables that follow reporting conventions of the behavioral and social sciences. A single call to `report()` returns a description of the model, its parameters, effect sizes and fit indices, together with the corresponding table. The text uses the same numbers as the table, so the report and the analysis cannot diverge. This reduces transcription errors and makes the reporting of statistical results consistent and reproducible.

# Statement of Need

The `{report}` package is part of `{easystats}`, a collection of R packages designed to make statistical analysis easier (@Ben-Shachar2020, @Lüdecke2020parameters, @Lüdecke2020performance, @Lüdecke2021see, @Lüdecke2019, @Makowski2019, @Makowski2020, @Patil2022datawizard). Other packages in the ecosystem compute parameters, effect sizes and model performance. `{report}` formats their results as sentences and tables, which closes the last step between an R analysis and a manuscript. Researchers otherwise copy numbers by hand, which is slow and error-prone.

# Features

The main function is `report()`. It dispatches on the class of the object, and its result contains a detailed text, a short text and a table.

```r
library(report)
model <- lm(mpg ~ wt, data = mtcars)
r <- report(model)
summary(r)
#> We fitted a linear model to predict mpg with wt. The model's explanatory
#> power is substantial (R2 = 0.75, adj. R2 = 0.74). The model's intercept is at
#> 37.29 (95% CI [33.45, 41.12]). Within this model:
#>
#>   - The effect of wt is statistically significant and negative (beta = -5.34,
#>   95% CI [-6.49, -4.20], t(30) = -9.56, p < .001, Std. beta = -0.87)
```

The package has the following features.

- **Supported objects.** `report()` has methods for data frames, grouped data frames, numeric, character and factor vectors, hypothesis tests (`htest`, including t-tests, correlations, chi-squared, Fisher, Wilcoxon, Kruskal-Wallis and Friedman tests), ANOVAs (`aov`, `anova`, `aovlist`, `TukeyHSD`), linear and generalized linear models (`lm`, `glm`), mixed models (`lme4`, `nlme`, `glmmTMB`, `GLMMadaptive`), Bayesian models (`brms`, `rstanarm`, `BayesFactor`), structural equation models (`lavaan`), survival and instrumental variable models, and model comparisons.
- **Components.** The text and the table are assembled from exported functions that can be used alone: `report_model()`, `report_parameters()`, `report_statistics()`, `report_effectsize()`, `report_performance()`, `report_priors()`, `report_random()`, `report_intercept()` and `report_info()`.
- **Tables.** `report_table()` and `as.data.frame()` return the table, and `summary()` returns a shorter version of the text or the table. `as.report_text()` and `as.report_table()` convert existing results.
- **Effect sizes and interpretation.** Effect sizes and standardized coefficients come from `{effectsize}` and `{parameters}`. They are labelled with published interpretation rules, and the rules are named in the text.
- **Sample description.** `report_participants()` and `report_sample()` describe the sample, for example age, gender and education.
- **Methods text.** `report_system()` and `report_packages()` describe the R version and the packages, and `cite_easystats()` returns the references of the easystats packages.
- **Output for people and for language models.** The `audience` argument and the `report_audience` option select the human-readable report or a structured report for use with language models.
- **Extensibility.** `report.default()` is a template for new classes, and the vignette "Supporting New Models" describes the steps.

# Licensing and Availability

`{report}` is licensed under the MIT license, with all source code openly developed and stored on GitHub (<https://github.com/easystats/report>), along with a corresponding issue tracker for bug reporting and feature enhancements. In the spirit of honest and open science, we encourage requests, tips for fixes, feature updates, as well as general questions and concerns via direct interaction with contributors and developers.

# Acknowledgments

`{report}` is part of the collaborative [*easystats*](https://easystats.github.io/easystats/) ecosystem. Thus, we thank the [members of easystats](https://github.com/orgs/easystats/people) as well as the users.

# References
