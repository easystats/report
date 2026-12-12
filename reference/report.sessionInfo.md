# Report R environment (packages, system, etc.)

Report R environment (packages, system, etc.)

## Usage

``` r
# S3 method for class 'sessionInfo'
report(x, ...)

report_packages(session = NULL, include_R = TRUE, ...)

cite_packages(session = NULL, include_R = TRUE, ...)

report_system(session = NULL)
```

## Arguments

- x:

  The R object that you want to report (see list of of supported objects
  above).

- ...:

  Arguments passed to or from other methods.

- session:

  A [sessionInfo](https://rdrr.io/r/utils/sessionInfo.html) object.

- include_R:

  Include R in the citations.

## Value

For `report_packages`, a data frame of class with information on package
name, version and citation.

An object of class
[`report()`](https://easystats.github.io/report/reference/report.md).

## Examples

``` r

library(report)

session <- sessionInfo()

r <- report(session)
r
#> Analyses were conducted using the R Statistical language (version 4.6.2; R Core
#> Team, 2026) on Ubuntu 26.04.1 LTS, using the packages Matrix (version 1.7.6;
#> Bates D et al., 2026), lme4 (version 2.1.0; Bates D et al., 2015), brms
#> (version 2.24.1; Bürkner P, 2017), Rcpp (version 1.1.2; Eddelbuettel D et al.,
#> 2026), mvtnorm (version 1.5.0; Genz A, Bretz F, 2009), ARTool (version 0.11.2;
#> Kay M et al., 2025), performance (version 0.20.0; Lüdecke D et al., 2021),
#> bayestestR (version 0.20.0; Makowski D et al., 2019), modelbased (version
#> 0.19.0; Makowski D et al., 2025), report (version 0.6.4.25; Makowski D et al.,
#> 2023), BayesFactor (version 0.9.12.4.8; Morey R, Rouder J, 2026), coda (version
#> 0.19.4.1; Plummer M et al., 2006), MASS (version 7.3.66; Ripley BD, Venables
#> WN, 2002), lavaan (version 0.7.4; Rosseel Y et al., 2026), afex (version 1.5.1;
#> Singmann H et al., 2025), mediation (version 4.5.1; Tingley D et al., 2014),
#> dplyr (version 1.2.1; Wickham H et al., 2026) and sandwich (version 3.1.3;
#> Zeileis A et al., 2020).
#> 
#> References
#> ----------
#>   - Bates D, Maechler M, Jagan M (2026). _Matrix: Sparse and Dense Matrix Classes
#> and Methods_. doi:10.32614/CRAN.package.Matrix
#> <https://doi.org/10.32614/CRAN.package.Matrix>. R package version 1.7-6,
#> <https://CRAN.R-project.org/package=Matrix>.
#>   - Bates D, Mächler M, Bolker B, Walker S (2015). “Fitting Linear Mixed-Effects
#> Models Using lme4.” _Journal of Statistical Software_, *67*(1), 1-48.
#> doi:10.18637/jss.v067.i01 <https://doi.org/10.18637/jss.v067.i01>.
#>   - Bürkner P (2017). “brms: An R Package for Bayesian Multilevel Models Using
#> Stan.” _Journal of Statistical Software_, *80*(1), 1-28.
#> doi:10.18637/jss.v080.i01 <https://doi.org/10.18637/jss.v080.i01>. Bürkner P
#> (2018). “Advanced Bayesian Multilevel Modeling with the R Package brms.” _The R
#> Journal_, *10*(1), 395-411. doi:10.32614/RJ-2018-017
#> <https://doi.org/10.32614/RJ-2018-017>. Bürkner P (2021). “Bayesian Item
#> Response Modeling in R with brms and Stan.” _Journal of Statistical Software_,
#> *100*(5), 1-54. doi:10.18637/jss.v100.i05
#> <https://doi.org/10.18637/jss.v100.i05>.
#>   - Eddelbuettel D, Francois R, Allaire J, Ushey K, Kou Q, Russell N, Ucar I,
#> Bates D, Chambers J (2026). _Rcpp: Seamless R and C++ Integration_. R package
#> version 1.1.2, <https://www.rcpp.org>. Eddelbuettel D, François R (2011).
#> “Rcpp: Seamless R and C++ Integration.” _Journal of Statistical Software_,
#> *40*(8), 1-18. doi:10.18637/jss.v040.i08
#> <https://doi.org/10.18637/jss.v040.i08>. Eddelbuettel D (2013). _Seamless R and
#> C++ Integration with Rcpp_. Springer, New York. doi:10.1007/978-1-4614-6868-4
#> <https://doi.org/10.1007/978-1-4614-6868-4>. ISBN 978-1-4614-6867-7.
#> Eddelbuettel D, Balamuta J (2018). “Extending R with C++: A Brief Introduction
#> to Rcpp.” _The American Statistician_, *72*(1), 28-36.
#> doi:10.1080/00031305.2017.1375990
#> <https://doi.org/10.1080/00031305.2017.1375990>.
#>   - Genz A, Bretz F (2009). _Computation of Multivariate Normal and t
#> Probabilities_, Lecture Notes in Statistics. Springer-Verlag, Heidelberg. ISBN
#> 978-3-642-01688-2.
#>   - Kay M, Elkin L, Higgins J, Wobbrock J (2025). _ARTool: Aligned Rank Transform
#> for Nonparametric Factorial ANOVAs_. doi:10.5281/zenodo.594511
#> <https://doi.org/10.5281/zenodo.594511>. R package version 0.11.2,
#> <https://github.com/mjskay/ARTool>. Wobbrock J, Findlater L, Gergle D, Higgins
#> J (2011). “The Aligned Rank Transform for Nonparametric Factorial Analyses
#> Using Only ANOVA Procedures.” In _Proceedings of the ACM Conference on Human
#> Factors in Computing Systems (CHI '11)_, 143-146. doi:10.1145/1978942.1978963
#> <https://doi.org/10.1145/1978942.1978963>.
#> <https://depts.washington.edu/acelab/proj/art/>. Elkin L, Kay M, Higgins J,
#> Wobbrock J (2021). “An Aligned Rank Transform Procedure for Multifactor
#> Contrast Tests.” In _Proceedings of the ACM Symposium on User Interface
#> Software and Technology (UIST '21)_, 754-768. doi:10.1145/3472749.3474784
#> <https://doi.org/10.1145/3472749.3474784>.
#>   - Lüdecke D, Ben-Shachar M, Patil I, Waggoner P, Makowski D (2021).
#> “performance: An R Package for Assessment, Comparison and Testing of
#> Statistical Models.” _Journal of Open Source Software_, *6*(60), 3139.
#> doi:10.21105/joss.03139 <https://doi.org/10.21105/joss.03139>.
#>   - Makowski D, Ben-Shachar M, Lüdecke D (2019). “bayestestR: Describing Effects
#> and their Uncertainty, Existence and Significance within the Bayesian
#> Framework.” _Journal of Open Source Software_, *4*(40), 1541.
#> doi:10.21105/joss.01541 <https://doi.org/10.21105/joss.01541>.
#> <https://joss.theoj.org/papers/10.21105/joss.01541>.
#>   - Makowski D, Ben-Shachar M, Wiernik B, Patil I, Thériault R, Lüdecke D (2025).
#> “modelbased: An R package to make the most out of your statistical models
#> through marginal means, marginal effects, and model predictions.” _Journal of
#> Open Source Software_, *10*(109), 7969. doi:10.21105/joss.07969
#> <https://doi.org/10.21105/joss.07969>.
#> <https://joss.theoj.org/papers/10.21105/joss.07969>.
#>   - Makowski D, Lüdecke D, Patil I, Thériault R, Ben-Shachar M, Wiernik B (2023).
#> “Automated Results Reporting as a Practical Tool to Improve Reproducibility and
#> Methodological Best Practices Adoption.” _CRAN_.
#> doi:10.32614/CRAN.package.report
#> <https://doi.org/10.32614/CRAN.package.report>.
#> <https://easystats.github.io/report/>.
#>   - Morey R, Rouder J (2026). _BayesFactor: Computation of Bayes Factors for
#> Common Designs_. R package version 0.9.12-4.8,
#> <https://richarddmorey.github.io/BayesFactor/>.
#>   - Plummer M, Best N, Cowles K, Vines K (2006). “CODA: Convergence Diagnosis and
#> Output Analysis for MCMC.” _R News_, *6*(1), 7-11.
#> <https://journal.r-project.org/archive/>.
#>   - R Core Team (2026). _R: A Language and Environment for Statistical
#> Computing_. R Foundation for Statistical Computing, Vienna, Austria.
#> doi:10.32614/R.manuals <https://doi.org/10.32614/R.manuals>.
#> <https://www.R-project.org/>.
#>   - Ripley BD, Venables WN (2002). _Modern Applied Statistics with S_, Fourth
#> edition. Springer, New York. ISBN 0-387-95457-0,
#> <https://www.stats.ox.ac.uk/pub/MASS4/>.
#>   - Rosseel Y, Jorgensen T, De Wilde L (2026). _lavaan: Latent Variable
#> Analysis_. doi:10.32614/CRAN.package.lavaan
#> <https://doi.org/10.32614/CRAN.package.lavaan>. R package version 0.7-3,
#> <https://CRAN.R-project.org/package=lavaan>. Rosseel Y (2012). “lavaan: An R
#> Package for Structural Equation Modeling.” _Journal of Statistical Software_,
#> *48*(2), 1-36. doi:10.18637/jss.v048.i02
#> <https://doi.org/10.18637/jss.v048.i02>.
#>   - Singmann H, Bolker B, Westfall J, Aust F, Ben-Shachar M (2025). _afex:
#> Analysis of Factorial Experiments_. R package version 1.5-1,
#> <https://afex.singmann.science/>.
#>   - Tingley D, Yamamoto T, Hirose K, Keele L, Imai K (2014). “mediation: R
#> Package for Causal Mediation Analysis.” _Journal of Statistical Software_,
#> *59*(5), 1-38. <https://www.jstatsoft.org/v59/i05/>. Imai K, Keele L, Yamamoto
#> T (2010). “Identification, Inference, and Sensitivity Analysis for Causal
#> Mediation Effects.” _Statistical Science_, *25*(1), 51-71.
#> <https://imai.fas.harvard.edu/research/mediation.html>. Imai K, Keele L,
#> Tingley D (2010). “A General Approach to Causal Mediation Analysis.”
#> _Psychological Methods_, *15*(4), 309-334.
#> <https://imai.fas.harvard.edu/research/BaronKenny.html>. Imai K, Keele L,
#> Tingley D, Yamamoto T (2011). “Unpacking the Black Box of Causality: Learning
#> about Causal Mechanisms from Experimental and Observational Studies.” _American
#> Political Science Review_, *105*(4), 765-789.
#> <https://imai.fas.harvard.edu/research/mediationP.html>. Imai K, Yamamoto T
#> (2013). “Identification and Sensitivity Analysis for Multiple Causal
#> Mechanisms: Revisiting Evidence from Framing Experiments.” _Political
#> Analysis_, *21*(2), 141-171.
#> <https://imai.fas.harvard.edu/research/medsens.html>. Imai K, Keele L, Tingley
#> D, Yamamoto T (2010). “Causal Mediation Analysis Using R.” In Vinod HD (ed.),
#> _Advances in Social Science Research Using R_. Springer-Verlag, New York.
#>   - Wickham H, François R, Henry L, Müller K, Vaughan D (2026). _dplyr: A Grammar
#> of Data Manipulation_. R package version 1.2.1, <https://dplyr.tidyverse.org>.
#>   - Zeileis A, Köll S, Graham N (2020). “Various Versatile Variances: An
#> Object-Oriented Implementation of Clustered Covariances in R.” _Journal of
#> Statistical Software_, *95*(1), 1-36. doi:10.18637/jss.v095.i01
#> <https://doi.org/10.18637/jss.v095.i01>. Zeileis A (2004). “Econometric
#> Computing with HC and HAC Covariance Matrix Estimators.” _Journal of
#> Statistical Software_, *11*(10), 1-17. doi:10.18637/jss.v011.i10
#> <https://doi.org/10.18637/jss.v011.i10>. Zeileis A (2006). “Object-Oriented
#> Computation of Sandwich Estimators.” _Journal of Statistical Software_,
#> *16*(9), 1-16. doi:10.18637/jss.v016.i09
#> <https://doi.org/10.18637/jss.v016.i09>.
summary(r)
#> The analysis was done using the R Statistical language (v4.6.2; R Core Team,
#> 2026) on Ubuntu 26.04.1 LTS, using the packages Matrix (v1.7.6), lme4 (v2.1.0),
#> brms (v2.24.1), Rcpp (v1.1.2), mvtnorm (v1.5.0), ARTool (v0.11.2), performance
#> (v0.20.0), bayestestR (v0.20.0), modelbased (v0.19.0), report (v0.6.4.25),
#> BayesFactor (v0.9.12.4.8), coda (v0.19.4.1), MASS (v7.3.66), lavaan (v0.7.4),
#> afex (v1.5.1), mediation (v4.5.1), dplyr (v1.2.1) and sandwich (v3.1.3).
as.data.frame(r)
#> Package     |    Version |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       Reference
#> --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
#> ARTool      |     0.11.2 |                                                                                                                                                                                                                                                                                                                                                                                                                Kay M, Elkin L, Higgins J, Wobbrock J (2025). _ARTool: Aligned Rank Transform for Nonparametric Factorial ANOVAs_. doi:10.5281/zenodo.594511 <https://doi.org/10.5281/zenodo.594511>. R package version 0.11.2, <https://github.com/mjskay/ARTool>. Wobbrock J, Findlater L, Gergle D, Higgins J (2011). “The Aligned Rank Transform for Nonparametric Factorial Analyses Using Only ANOVA Procedures.” In _Proceedings of the ACM Conference on Human Factors in Computing Systems (CHI '11)_, 143-146. doi:10.1145/1978942.1978963 <https://doi.org/10.1145/1978942.1978963>. <https://depts.washington.edu/acelab/proj/art/>. Elkin L, Kay M, Higgins J, Wobbrock J (2021). “An Aligned Rank Transform Procedure for Multifactor Contrast Tests.” In _Proceedings of the ACM Symposium on User Interface Software and Technology (UIST '21)_, 754-768. doi:10.1145/3472749.3474784 <https://doi.org/10.1145/3472749.3474784>.
#> BayesFactor | 0.9.12.4.8 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         Morey R, Rouder J (2026). _BayesFactor: Computation of Bayes Factors for Common Designs_. R package version 0.9.12-4.8, <https://richarddmorey.github.io/BayesFactor/>.
#> MASS        |     7.3.66 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             Ripley BD, Venables WN (2002). _Modern Applied Statistics with S_, Fourth edition. Springer, New York. ISBN 0-387-95457-0, <https://www.stats.ox.ac.uk/pub/MASS4/>.
#> Matrix      |      1.7.6 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              Bates D, Maechler M, Jagan M (2026). _Matrix: Sparse and Dense Matrix Classes and Methods_. doi:10.32614/CRAN.package.Matrix <https://doi.org/10.32614/CRAN.package.Matrix>. R package version 1.7-6, <https://CRAN.R-project.org/package=Matrix>.
#> R           |      4.6.2 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              R Core Team (2026). _R: A Language and Environment for Statistical Computing_. R Foundation for Statistical Computing, Vienna, Austria. doi:10.32614/R.manuals <https://doi.org/10.32614/R.manuals>. <https://www.R-project.org/>.
#> Rcpp        |      1.1.2 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               Eddelbuettel D, Francois R, Allaire J, Ushey K, Kou Q, Russell N, Ucar I, Bates D, Chambers J (2026). _Rcpp: Seamless R and C++ Integration_. R package version 1.1.2, <https://www.rcpp.org>. Eddelbuettel D, François R (2011). “Rcpp: Seamless R and C++ Integration.” _Journal of Statistical Software_, *40*(8), 1-18. doi:10.18637/jss.v040.i08 <https://doi.org/10.18637/jss.v040.i08>. Eddelbuettel D (2013). _Seamless R and C++ Integration with Rcpp_. Springer, New York. doi:10.1007/978-1-4614-6868-4 <https://doi.org/10.1007/978-1-4614-6868-4>. ISBN 978-1-4614-6867-7. Eddelbuettel D, Balamuta J (2018). “Extending R with C++: A Brief Introduction to Rcpp.” _The American Statistician_, *72*(1), 28-36. doi:10.1080/00031305.2017.1375990 <https://doi.org/10.1080/00031305.2017.1375990>.
#> afex        |      1.5.1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           Singmann H, Bolker B, Westfall J, Aust F, Ben-Shachar M (2025). _afex: Analysis of Factorial Experiments_. R package version 1.5-1, <https://afex.singmann.science/>.
#> bayestestR  |     0.20.0 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            Makowski D, Ben-Shachar M, Lüdecke D (2019). “bayestestR: Describing Effects and their Uncertainty, Existence and Significance within the Bayesian Framework.” _Journal of Open Source Software_, *4*(40), 1541. doi:10.21105/joss.01541 <https://doi.org/10.21105/joss.01541>. <https://joss.theoj.org/papers/10.21105/joss.01541>.
#> brms        |     2.24.1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                Bürkner P (2017). “brms: An R Package for Bayesian Multilevel Models Using Stan.” _Journal of Statistical Software_, *80*(1), 1-28. doi:10.18637/jss.v080.i01 <https://doi.org/10.18637/jss.v080.i01>. Bürkner P (2018). “Advanced Bayesian Multilevel Modeling with the R Package brms.” _The R Journal_, *10*(1), 395-411. doi:10.32614/RJ-2018-017 <https://doi.org/10.32614/RJ-2018-017>. Bürkner P (2021). “Bayesian Item Response Modeling in R with brms and Stan.” _Journal of Statistical Software_, *100*(5), 1-54. doi:10.18637/jss.v100.i05 <https://doi.org/10.18637/jss.v100.i05>.
#> coda        |   0.19.4.1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      Plummer M, Best N, Cowles K, Vines K (2006). “CODA: Convergence Diagnosis and Output Analysis for MCMC.” _R News_, *6*(1), 7-11. <https://journal.r-project.org/archive/>.
#> dplyr       |      1.2.1 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    Wickham H, François R, Henry L, Müller K, Vaughan D (2026). _dplyr: A Grammar of Data Manipulation_. R package version 1.2.1, <https://dplyr.tidyverse.org>.
#> lavaan      |      0.7.4 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           Rosseel Y, Jorgensen T, De Wilde L (2026). _lavaan: Latent Variable Analysis_. doi:10.32614/CRAN.package.lavaan <https://doi.org/10.32614/CRAN.package.lavaan>. R package version 0.7-3, <https://CRAN.R-project.org/package=lavaan>. Rosseel Y (2012). “lavaan: An R Package for Structural Equation Modeling.” _Journal of Statistical Software_, *48*(2), 1-36. doi:10.18637/jss.v048.i02 <https://doi.org/10.18637/jss.v048.i02>.
#> lme4        |      2.1.0 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           Bates D, Mächler M, Bolker B, Walker S (2015). “Fitting Linear Mixed-Effects Models Using lme4.” _Journal of Statistical Software_, *67*(1), 1-48. doi:10.18637/jss.v067.i01 <https://doi.org/10.18637/jss.v067.i01>.
#> mediation   |      4.5.1 | Tingley D, Yamamoto T, Hirose K, Keele L, Imai K (2014). “mediation: R Package for Causal Mediation Analysis.” _Journal of Statistical Software_, *59*(5), 1-38. <https://www.jstatsoft.org/v59/i05/>. Imai K, Keele L, Yamamoto T (2010). “Identification, Inference, and Sensitivity Analysis for Causal Mediation Effects.” _Statistical Science_, *25*(1), 51-71. <https://imai.fas.harvard.edu/research/mediation.html>. Imai K, Keele L, Tingley D (2010). “A General Approach to Causal Mediation Analysis.” _Psychological Methods_, *15*(4), 309-334. <https://imai.fas.harvard.edu/research/BaronKenny.html>. Imai K, Keele L, Tingley D, Yamamoto T (2011). “Unpacking the Black Box of Causality: Learning about Causal Mechanisms from Experimental and Observational Studies.” _American Political Science Review_, *105*(4), 765-789. <https://imai.fas.harvard.edu/research/mediationP.html>. Imai K, Yamamoto T (2013). “Identification and Sensitivity Analysis for Multiple Causal Mechanisms: Revisiting Evidence from Framing Experiments.” _Political Analysis_, *21*(2), 141-171. <https://imai.fas.harvard.edu/research/medsens.html>. Imai K, Keele L, Tingley D, Yamamoto T (2010). “Causal Mediation Analysis Using R.” In Vinod HD (ed.), _Advances in Social Science Research Using R_. Springer-Verlag, New York.
#> modelbased  |     0.19.0 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               Makowski D, Ben-Shachar M, Wiernik B, Patil I, Thériault R, Lüdecke D (2025). “modelbased: An R package to make the most out of your statistical models through marginal means, marginal effects, and model predictions.” _Journal of Open Source Software_, *10*(109), 7969. doi:10.21105/joss.07969 <https://doi.org/10.21105/joss.07969>. <https://joss.theoj.org/papers/10.21105/joss.07969>.
#> mvtnorm     |      1.5.0 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             Genz A, Bretz F (2009). _Computation of Multivariate Normal and t Probabilities_, Lecture Notes in Statistics. Springer-Verlag, Heidelberg. ISBN 978-3-642-01688-2.
#> performance |     0.20.0 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    Lüdecke D, Ben-Shachar M, Patil I, Waggoner P, Makowski D (2021). “performance: An R Package for Assessment, Comparison and Testing of Statistical Models.” _Journal of Open Source Software_, *6*(60), 3139. doi:10.21105/joss.03139 <https://doi.org/10.21105/joss.03139>.
#> report      |   0.6.4.25 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          Makowski D, Lüdecke D, Patil I, Thériault R, Ben-Shachar M, Wiernik B (2023). “Automated Results Reporting as a Practical Tool to Improve Reproducibility and Methodological Best Practices Adoption.” _CRAN_. doi:10.32614/CRAN.package.report <https://doi.org/10.32614/CRAN.package.report>. <https://easystats.github.io/report/>.
#> sandwich    |      3.1.3 |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             Zeileis A, Köll S, Graham N (2020). “Various Versatile Variances: An Object-Oriented Implementation of Clustered Covariances in R.” _Journal of Statistical Software_, *95*(1), 1-36. doi:10.18637/jss.v095.i01 <https://doi.org/10.18637/jss.v095.i01>. Zeileis A (2004). “Econometric Computing with HC and HAC Covariance Matrix Estimators.” _Journal of Statistical Software_, *11*(10), 1-17. doi:10.18637/jss.v011.i10 <https://doi.org/10.18637/jss.v011.i10>. Zeileis A (2006). “Object-Oriented Computation of Sandwich Estimators.” _Journal of Statistical Software_, *16*(9), 1-16. doi:10.18637/jss.v016.i09 <https://doi.org/10.18637/jss.v016.i09>.
summary(as.data.frame(r))
#> Package     |    Version
#> ------------------------
#> ARTool      |     0.11.2
#> BayesFactor | 0.9.12.4.8
#> MASS        |     7.3.66
#> Matrix      |      1.7.6
#> R           |      4.6.2
#> Rcpp        |      1.1.2
#> afex        |      1.5.1
#> bayestestR  |     0.20.0
#> brms        |     2.24.1
#> coda        |   0.19.4.1
#> dplyr       |      1.2.1
#> lavaan      |      0.7.4
#> lme4        |      2.1.0
#> mediation   |      4.5.1
#> modelbased  |     0.19.0
#> mvtnorm     |      1.5.0
#> performance |     0.20.0
#> report      |   0.6.4.25
#> sandwich    |      3.1.3

# Convenience functions
report_packages(include_R = FALSE)
#>   - Matrix (version 1.7.6; Bates D et al., 2026)
#>   - lme4 (version 2.1.0; Bates D et al., 2015)
#>   - brms (version 2.24.1; Bürkner P, 2017)
#>   - Rcpp (version 1.1.2; Eddelbuettel D et al., 2026)
#>   - mvtnorm (version 1.5.0; Genz A, Bretz F, 2009)
#>   - ARTool (version 0.11.2; Kay M et al., 2025)
#>   - performance (version 0.20.0; Lüdecke D et al., 2021)
#>   - bayestestR (version 0.20.0; Makowski D et al., 2019)
#>   - modelbased (version 0.19.0; Makowski D et al., 2025)
#>   - report (version 0.6.4.25; Makowski D et al., 2023)
#>   - BayesFactor (version 0.9.12.4.8; Morey R, Rouder J, 2026)
#>   - coda (version 0.19.4.1; Plummer M et al., 2006)
#>   - MASS (version 7.3.66; Ripley BD, Venables WN, 2002)
#>   - lavaan (version 0.7.4; Rosseel Y et al., 2026)
#>   - afex (version 1.5.1; Singmann H et al., 2025)
#>   - mediation (version 4.5.1; Tingley D et al., 2014)
#>   - dplyr (version 1.2.1; Wickham H et al., 2026)
#>   - sandwich (version 3.1.3; Zeileis A et al., 2020)
cite_packages(prefix = "> ")
#> > Bates D, Maechler M, Jagan M (2026). _Matrix: Sparse and Dense Matrix Classes and Methods_. doi:10.32614/CRAN.package.Matrix <https://doi.org/10.32614/CRAN.package.Matrix>. R package version 1.7-6, <https://CRAN.R-project.org/package=Matrix>.
#> > Bates D, Mächler M, Bolker B, Walker S (2015). “Fitting Linear Mixed-Effects Models Using lme4.” _Journal of Statistical Software_, *67*(1), 1-48. doi:10.18637/jss.v067.i01 <https://doi.org/10.18637/jss.v067.i01>.
#> > Bürkner P (2017). “brms: An R Package for Bayesian Multilevel Models Using Stan.” _Journal of Statistical Software_, *80*(1), 1-28. doi:10.18637/jss.v080.i01 <https://doi.org/10.18637/jss.v080.i01>. Bürkner P (2018). “Advanced Bayesian Multilevel Modeling with the R Package brms.” _The R Journal_, *10*(1), 395-411. doi:10.32614/RJ-2018-017 <https://doi.org/10.32614/RJ-2018-017>. Bürkner P (2021). “Bayesian Item Response Modeling in R with brms and Stan.” _Journal of Statistical Software_, *100*(5), 1-54. doi:10.18637/jss.v100.i05 <https://doi.org/10.18637/jss.v100.i05>.
#> > Eddelbuettel D, Francois R, Allaire J, Ushey K, Kou Q, Russell N, Ucar I, Bates D, Chambers J (2026). _Rcpp: Seamless R and C++ Integration_. R package version 1.1.2, <https://www.rcpp.org>. Eddelbuettel D, François R (2011). “Rcpp: Seamless R and C++ Integration.” _Journal of Statistical Software_, *40*(8), 1-18. doi:10.18637/jss.v040.i08 <https://doi.org/10.18637/jss.v040.i08>. Eddelbuettel D (2013). _Seamless R and C++ Integration with Rcpp_. Springer, New York. doi:10.1007/978-1-4614-6868-4 <https://doi.org/10.1007/978-1-4614-6868-4>. ISBN 978-1-4614-6867-7. Eddelbuettel D, Balamuta J (2018). “Extending R with C++: A Brief Introduction to Rcpp.” _The American Statistician_, *72*(1), 28-36. doi:10.1080/00031305.2017.1375990 <https://doi.org/10.1080/00031305.2017.1375990>.
#> > Genz A, Bretz F (2009). _Computation of Multivariate Normal and t Probabilities_, Lecture Notes in Statistics. Springer-Verlag, Heidelberg. ISBN 978-3-642-01688-2.
#> > Kay M, Elkin L, Higgins J, Wobbrock J (2025). _ARTool: Aligned Rank Transform for Nonparametric Factorial ANOVAs_. doi:10.5281/zenodo.594511 <https://doi.org/10.5281/zenodo.594511>. R package version 0.11.2, <https://github.com/mjskay/ARTool>. Wobbrock J, Findlater L, Gergle D, Higgins J (2011). “The Aligned Rank Transform for Nonparametric Factorial Analyses Using Only ANOVA Procedures.” In _Proceedings of the ACM Conference on Human Factors in Computing Systems (CHI '11)_, 143-146. doi:10.1145/1978942.1978963 <https://doi.org/10.1145/1978942.1978963>. <https://depts.washington.edu/acelab/proj/art/>. Elkin L, Kay M, Higgins J, Wobbrock J (2021). “An Aligned Rank Transform Procedure for Multifactor Contrast Tests.” In _Proceedings of the ACM Symposium on User Interface Software and Technology (UIST '21)_, 754-768. doi:10.1145/3472749.3474784 <https://doi.org/10.1145/3472749.3474784>.
#> > Lüdecke D, Ben-Shachar M, Patil I, Waggoner P, Makowski D (2021). “performance: An R Package for Assessment, Comparison and Testing of Statistical Models.” _Journal of Open Source Software_, *6*(60), 3139. doi:10.21105/joss.03139 <https://doi.org/10.21105/joss.03139>.
#> > Makowski D, Ben-Shachar M, Lüdecke D (2019). “bayestestR: Describing Effects and their Uncertainty, Existence and Significance within the Bayesian Framework.” _Journal of Open Source Software_, *4*(40), 1541. doi:10.21105/joss.01541 <https://doi.org/10.21105/joss.01541>. <https://joss.theoj.org/papers/10.21105/joss.01541>.
#> > Makowski D, Ben-Shachar M, Wiernik B, Patil I, Thériault R, Lüdecke D (2025). “modelbased: An R package to make the most out of your statistical models through marginal means, marginal effects, and model predictions.” _Journal of Open Source Software_, *10*(109), 7969. doi:10.21105/joss.07969 <https://doi.org/10.21105/joss.07969>. <https://joss.theoj.org/papers/10.21105/joss.07969>.
#> > Makowski D, Lüdecke D, Patil I, Thériault R, Ben-Shachar M, Wiernik B (2023). “Automated Results Reporting as a Practical Tool to Improve Reproducibility and Methodological Best Practices Adoption.” _CRAN_. doi:10.32614/CRAN.package.report <https://doi.org/10.32614/CRAN.package.report>. <https://easystats.github.io/report/>.
#> > Morey R, Rouder J (2026). _BayesFactor: Computation of Bayes Factors for Common Designs_. R package version 0.9.12-4.8, <https://richarddmorey.github.io/BayesFactor/>.
#> > Plummer M, Best N, Cowles K, Vines K (2006). “CODA: Convergence Diagnosis and Output Analysis for MCMC.” _R News_, *6*(1), 7-11. <https://journal.r-project.org/archive/>.
#> > R Core Team (2026). _R: A Language and Environment for Statistical Computing_. R Foundation for Statistical Computing, Vienna, Austria. doi:10.32614/R.manuals <https://doi.org/10.32614/R.manuals>. <https://www.R-project.org/>.
#> > Ripley BD, Venables WN (2002). _Modern Applied Statistics with S_, Fourth edition. Springer, New York. ISBN 0-387-95457-0, <https://www.stats.ox.ac.uk/pub/MASS4/>.
#> > Rosseel Y, Jorgensen T, De Wilde L (2026). _lavaan: Latent Variable Analysis_. doi:10.32614/CRAN.package.lavaan <https://doi.org/10.32614/CRAN.package.lavaan>. R package version 0.7-3, <https://CRAN.R-project.org/package=lavaan>. Rosseel Y (2012). “lavaan: An R Package for Structural Equation Modeling.” _Journal of Statistical Software_, *48*(2), 1-36. doi:10.18637/jss.v048.i02 <https://doi.org/10.18637/jss.v048.i02>.
#> > Singmann H, Bolker B, Westfall J, Aust F, Ben-Shachar M (2025). _afex: Analysis of Factorial Experiments_. R package version 1.5-1, <https://afex.singmann.science/>.
#> > Tingley D, Yamamoto T, Hirose K, Keele L, Imai K (2014). “mediation: R Package for Causal Mediation Analysis.” _Journal of Statistical Software_, *59*(5), 1-38. <https://www.jstatsoft.org/v59/i05/>. Imai K, Keele L, Yamamoto T (2010). “Identification, Inference, and Sensitivity Analysis for Causal Mediation Effects.” _Statistical Science_, *25*(1), 51-71. <https://imai.fas.harvard.edu/research/mediation.html>. Imai K, Keele L, Tingley D (2010). “A General Approach to Causal Mediation Analysis.” _Psychological Methods_, *15*(4), 309-334. <https://imai.fas.harvard.edu/research/BaronKenny.html>. Imai K, Keele L, Tingley D, Yamamoto T (2011). “Unpacking the Black Box of Causality: Learning about Causal Mechanisms from Experimental and Observational Studies.” _American Political Science Review_, *105*(4), 765-789. <https://imai.fas.harvard.edu/research/mediationP.html>. Imai K, Yamamoto T (2013). “Identification and Sensitivity Analysis for Multiple Causal Mechanisms: Revisiting Evidence from Framing Experiments.” _Political Analysis_, *21*(2), 141-171. <https://imai.fas.harvard.edu/research/medsens.html>. Imai K, Keele L, Tingley D, Yamamoto T (2010). “Causal Mediation Analysis Using R.” In Vinod HD (ed.), _Advances in Social Science Research Using R_. Springer-Verlag, New York.
#> > Wickham H, François R, Henry L, Müller K, Vaughan D (2026). _dplyr: A Grammar of Data Manipulation_. R package version 1.2.1, <https://dplyr.tidyverse.org>.
#> > Zeileis A, Köll S, Graham N (2020). “Various Versatile Variances: An Object-Oriented Implementation of Clustered Covariances in R.” _Journal of Statistical Software_, *95*(1), 1-36. doi:10.18637/jss.v095.i01 <https://doi.org/10.18637/jss.v095.i01>. Zeileis A (2004). “Econometric Computing with HC and HAC Covariance Matrix Estimators.” _Journal of Statistical Software_, *11*(10), 1-17. doi:10.18637/jss.v011.i10 <https://doi.org/10.18637/jss.v011.i10>. Zeileis A (2006). “Object-Oriented Computation of Sandwich Estimators.” _Journal of Statistical Software_, *16*(9), 1-16. doi:10.18637/jss.v016.i09 <https://doi.org/10.18637/jss.v016.i09>.
report_system()
#> Analyses were conducted using the R Statistical language (version 4.6.2; R Core
#> Team, 2026) on Ubuntu 26.04.1 LTS
```
