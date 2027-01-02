#' Report exploratory factor analyses
#'
#' Create reports for exploratory factor analyses (EFA) fitted with
#' [stats::factanal()], `psych::fa()`, or [parameters::factor_analysis()]
#' (objects of class `factanal`, `fa`, and `parameters_efa`). The text
#' describes the extraction method, rotation, sample size, explained variance,
#' goodness-of-fit indices when available, and salient factor loadings.
#'
#' @param x An object of class `parameters_efa`, `fa`, or `factanal`.
#' @param table A table from [report_table()] for the same object.
#' @param threshold Cutoff for listing factor loadings in the text report.
#'   Can be a single number between `0` and `1` (loadings with
#'   `abs(loading) >= threshold` are reported), `"max"` (each variable is
#'   reported only on the factor with its largest absolute loading), or `NULL`
#'   (uses `attr(x, "threshold")` when present on `parameters_efa` objects,
#'   otherwise defaults to `0.3`).
#' @inheritParams report
#'
#' @return
#' - `report()` returns a [report()] object.
#' - `report_table()` returns a [report_table()] object with variable loadings,
#'   Hofmann complexity, and uniqueness; `summary()` returns the per-factor
#'   variance table.
#' - `report_text()` returns a [report_text()] object; `summary()` returns a
#'   compact summary without the loading list.
#' - `report_model()` returns a [report_model()] object.
#' - `report_performance()` returns a [report_performance()] object.
#' - `report_parameters()` returns a [report_parameters()] object.
#'
#' @examples
#' library(report)
#'
#' data <- mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")]
#' model <- stats::factanal(data, factors = 2)
#' r <- report(model)
#' r
#' summary(r)
#' as.data.frame(r)
#' summary(as.data.frame(r))
#'
#' @examplesIf requireNamespace("psych", quietly = TRUE)
#' model_fa <- psych::fa(
#'   mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")],
#'   nfactors = 2,
#'   rotate = "varimax"
#' )
#' report(model_fa)
#'
#' efa <- parameters::factor_analysis(
#'   mtcars[, c("mpg", "disp", "hp", "drat", "wt", "qsec")],
#'   n = 2,
#'   rotation = "varimax"
#' )
#' report(efa)
#' @export
report.parameters_efa <- function(x, threshold = NULL, ...) {
  results_table <- report_table(x, ...)
  results_text <- report_text(
    x,
    table = results_table,
    threshold = threshold,
    ...
  )
  as.report(results_text, table = results_table, ...)
}

#' @rdname report.parameters_efa
#' @export
report.fa <- report.parameters_efa

#' @rdname report.parameters_efa
#' @export
report.factanal <- report.parameters_efa


# report_table ------------------------------------------------------------

#' @rdname report.parameters_efa
#' @export
report_table.parameters_efa <- function(x, ...) {
  table_full <- as.data.frame(x, stringsAsFactors = FALSE)
  row.names(table_full) <- NULL

  fa_model <- attr(x, "model", exact = TRUE)
  if (
    "Variable" %in% names(table_full) &&
      !is.null(fa_model) &&
      is.null(rownames(fa_model$loadings))
  ) {
    table_full$Variable <- paste("Var", seq_len(nrow(table_full)))
  }

  factor_cols <- .efa_factor_columns(table_full)
  summary_df <- .efa_summary_from_parameters(
    x,
    factor_names = factor_cols,
    n_vars = nrow(table_full)
  )

  method <- if (is.null(fa_model)) NULL else fa_model$fm
  rotation <- attr(x, "rotation", exact = TRUE)
  if (is.null(rotation) && !is.null(fa_model)) {
    rotation <- fa_model$rotation
  }
  n_obs <- if (is.null(fa_model)) NA_real_ else fa_model$n.obs
  perf <- .efa_performance_df(x)

  as.report_table(
    table_full,
    summary = summary_df,
    loadings_columns = factor_cols,
    rotation = rotation,
    method = method,
    n_obs = n_obs,
    converged = TRUE,
    performance = perf,
    threshold = attr(x, "threshold", exact = TRUE),
    ...
  )
}

#' @rdname report.parameters_efa
#' @export
report_table.fa <- function(x, ...) {
  efa_params <- parameters::model_parameters(x, ...)
  report_table.parameters_efa(efa_params)
}

#' @rdname report.parameters_efa
#' @export
report_table.factanal <- function(x, ...) {
  loadings_mat <- unclass(x$loadings)
  var_names <- rownames(loadings_mat)
  if (is.null(var_names) || !any(nzchar(var_names))) {
    var_names <- paste("Var", seq_len(nrow(loadings_mat)))
  }

  factor_names <- colnames(loadings_mat)
  if (is.null(factor_names) || !any(nzchar(factor_names))) {
    factor_names <- paste0("Factor", seq_len(ncol(loadings_mat)))
  }

  loadings_df <- as.data.frame(loadings_mat, stringsAsFactors = FALSE)
  names(loadings_df) <- factor_names

  table_full <- cbind(
    data.frame(Variable = var_names, stringsAsFactors = FALSE),
    loadings_df,
    data.frame(
      Complexity = .efa_hofmann_complexity(loadings_mat),
      Uniqueness = as.numeric(x$uniquenesses),
      stringsAsFactors = FALSE
    )
  )
  row.names(table_full) <- NULL

  phi <- .efa_factanal_phi(x)
  summary_df <- .efa_summary_from_factanal(
    x,
    factor_names = factor_names,
    phi = phi
  )
  rotation <- .efa_factanal_rotation(x, phi = phi)
  perf <- .efa_performance_df(x)

  as.report_table(
    table_full,
    summary = summary_df,
    loadings_columns = factor_names,
    rotation = rotation,
    method = x$method,
    n_obs = x$n.obs,
    converged = !isFALSE(x$converged),
    performance = perf,
    ...
  )
}


# report_model ------------------------------------------------------------

#' @rdname report.parameters_efa
#' @export
report_model.parameters_efa <- function(x, table = NULL, ...) {
  meta <- .efa_metadata(x, table = table)
  text_full <- .efa_format_model_text(meta, include_details = TRUE)
  text_short <- .efa_format_model_text(meta, include_details = FALSE)
  as.report_model(text_full, summary = text_short, ...)
}

#' @rdname report.parameters_efa
#' @export
report_model.fa <- report_model.parameters_efa

#' @rdname report.parameters_efa
#' @export
report_model.factanal <- report_model.parameters_efa


# report_performance ------------------------------------------------------

#' @rdname report.parameters_efa
#' @export
report_performance.parameters_efa <- function(x, table = NULL, ...) {
  meta <- .efa_metadata(x, table = table)
  fit <- .efa_format_fit_indices(
    meta$performance,
    n_factors = meta$model_n_factors,
    n_obs = meta$n_obs
  )
  as.report_performance(fit$full, summary = fit$summary, ...)
}

#' @rdname report.parameters_efa
#' @export
report_performance.fa <- report_performance.parameters_efa

#' @rdname report.parameters_efa
#' @export
report_performance.factanal <- report_performance.parameters_efa


# report_parameters -------------------------------------------------------

#' @rdname report.parameters_efa
#' @export
report_parameters.parameters_efa <- function(
  x,
  table = NULL,
  threshold = NULL,
  ...
) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  resolved_threshold <- .efa_validate_threshold(threshold, x = x, table = table)
  factor_cols <- .efa_factor_columns(table)
  summary_df <- .efa_summary_for_table(x, table = table, factor_cols = factor_cols)
  res <- .efa_format_loadings(
    table = table,
    factor_cols = factor_cols,
    summary_df = summary_df,
    threshold = resolved_threshold
  )
  as.report_parameters(res$items, summary = res$items, ...)
}

#' @rdname report.parameters_efa
#' @export
report_parameters.fa <- report_parameters.parameters_efa

#' @rdname report.parameters_efa
#' @export
report_parameters.factanal <- report_parameters.parameters_efa


# report_text -------------------------------------------------------------

#' @rdname report.parameters_efa
#' @export
report_text.parameters_efa <- function(
  x,
  table = NULL,
  threshold = NULL,
  ...
) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  resolved_threshold <- .efa_validate_threshold(threshold, x = x, table = table)
  meta <- .efa_metadata(x, table = table)
  factor_cols <- meta$factor_cols
  summary_df <- meta$summary_df

  model_obj <- report_model(x, table = table)
  perf_obj <- report_performance(x, table = table)
  loadings_res <- .efa_format_loadings(
    table = table,
    factor_cols = factor_cols,
    summary_df = summary_df,
    threshold = resolved_threshold
  )
  params_obj <- as.report_parameters(loadings_res$items, summary = loadings_res$items)

  var_sentence <- .efa_format_variance_sentence(summary_df, factor_cols)
  conv_sentence <- if (isFALSE(meta$converged)) {
    "The estimation did not converge."
  } else {
    ""
  }

  lead_full <- paste0("We conducted an ", as.character(model_obj), ".")
  lead_short <- paste0("We conducted an ", as.character(summary(model_obj)), ".")

  perf_full <- as.character(perf_obj)
  perf_short <- as.character(summary(perf_obj))

  intro_full <- .efa_join_sentences(c(
    lead_full,
    var_sentence,
    conv_sentence,
    perf_full
  ))
  intro_short <- .efa_join_sentences(c(
    lead_short,
    var_sentence,
    conv_sentence,
    perf_short
  ))

  if (length(loadings_res$items) > 0L) {
    text_full <- paste0(
      intro_full,
      "\n\n",
      loadings_res$header,
      "\n\n",
      as.character(params_obj)
    )
  } else {
    text_full <- intro_full
  }

  as.report_text(text_full, summary = intro_short, ...)
}

#' @rdname report.parameters_efa
#' @export
report_text.fa <- report_text.parameters_efa

#' @rdname report.parameters_efa
#' @export
report_text.factanal <- report_text.parameters_efa


# Internal helpers --------------------------------------------------------

#' @keywords internal
.efa_validate_threshold <- function(threshold, x = NULL, table = NULL) {
  if (is.null(threshold)) {
    attr_thresh <- attr(table, "threshold", exact = TRUE)
    if (is.null(attr_thresh) && !is.null(x)) {
      attr_thresh <- attr(x, "threshold", exact = TRUE)
    }
    threshold <- if (is.null(attr_thresh)) 0.3 else attr_thresh
  }

  if (identical(threshold, "max")) {
    return("max")
  }

  if (
    is.numeric(threshold) &&
      length(threshold) == 1L &&
      is.finite(threshold) &&
      threshold >= 0 &&
      threshold <= 1
  ) {
    return(as.numeric(threshold))
  }

  insight::format_error(
    "`threshold` must be `NULL`, `\"max\"`, or a single number between 0 and 1."
  )
}

#' @keywords internal
.efa_method_label <- function(method) {
  if (is.null(method) || length(method) == 0L || is.na(method[1L])) {
    return(NULL)
  }
  key <- tolower(trimws(as.character(method[1L])))
  if (!nzchar(key)) {
    return(NULL)
  }
  switch(
    key,
    mle = "maximum likelihood",
    ml = "maximum likelihood",
    minres = "minimum residual",
    old.min = "minimum residual",
    pa = "principal axis",
    wls = "weighted least squares",
    gls = "generalized least squares",
    uls = "unweighted least squares",
    ols = "ordinary least squares",
    minchi = "minimum chi-square",
    minrank = "minimum rank",
    alpha = "alpha factoring",
    as.character(method[1L])
  )
}

#' @keywords internal
.efa_hofmann_complexity <- function(loadings_mat) {
  l2 <- rowSums(loadings_mat^2)
  l4 <- rowSums(loadings_mat^4)
  out <- rep(NA_real_, nrow(loadings_mat))
  ok <- is.finite(l4) & l4 > 0
  out[ok] <- (l2[ok]^2) / l4[ok]
  out
}

#' @keywords internal
.efa_factanal_phi <- function(x) {
  phi <- attr(x$loadings, "covariance")
  if (!is.null(phi)) {
    return(phi)
  }
  rotmat <- x$rotmat
  if (
    !is.null(rotmat) &&
      is.matrix(rotmat) &&
      ncol(rotmat) > 1L &&
      nrow(rotmat) == ncol(rotmat)
  ) {
    ortho_err <- max(abs(crossprod(rotmat) - diag(ncol(rotmat))))
    if (is.finite(ortho_err) && ortho_err > 1e-6) {
      return(tryCatch(solve(crossprod(rotmat)), error = function(e) NULL))
    }
  }
  NULL
}

#' @keywords internal
.efa_factanal_rotation <- function(x, phi = NULL) {
  if (x$factors <= 1L || is.null(x$rotmat)) {
    return("none")
  }
  rot_arg <- x$call$rotation
  if (is.null(rot_arg)) {
    return("varimax")
  }
  if (is.character(rot_arg) && length(rot_arg) == 1L && nzchar(rot_arg)) {
    return(rot_arg)
  }
  if (is.call(rot_arg) && length(rot_arg) == 3L) {
    op <- rot_arg[[1L]]
    if (identical(op, quote(`::`)) || identical(op, quote(`:::`))) {
      return(as.character(rot_arg[[3L]]))
    }
  }
  known_rotations <- c(
    "varimax", "promax", "oblimin", "quartimax", "equamax",
    "bentlerT", "bentlerQ", "geominT", "geominQ", "simplimax",
    "cluster", "biquartimin", "oblimax", "bifactor", "varimin",
    "TargetT", "TargetQ", "cfT", "cfQ"
  )
  if (is.symbol(rot_arg)) {
    sym <- as.character(rot_arg)
    if (sym %in% known_rotations) {
      return(sym)
    }
  }
  if (is.null(phi)) "orthogonal" else "oblique"
}

#' @keywords internal
.efa_summary_from_factanal <- function(x, factor_names, phi = NULL) {
  loadings_mat <- unclass(x$loadings)
  n_vars <- nrow(loadings_mat)
  if (is.null(phi)) {
    ss_loadings <- as.numeric(colSums(loadings_mat^2))
  } else {
    ss_loadings <- as.numeric(diag(phi %*% crossprod(loadings_mat)))
  }
  prop_var <- ss_loadings / n_vars
  cum_var <- cumsum(prop_var)
  total_ss <- sum(ss_loadings)
  prop_exp <- if (total_ss > 0) {
    ss_loadings / total_ss
  } else {
    rep(NA_real_, length(ss_loadings))
  }
  data.frame(
    Component = factor_names,
    SS_Loadings = ss_loadings,
    Variance = prop_var,
    Variance_Cumulative = cum_var,
    Variance_Proportion = prop_exp,
    row.names = NULL,
    stringsAsFactors = FALSE
  )
}

#' @keywords internal
.efa_summary_from_parameters <- function(x, factor_names, n_vars) {
  fa_model <- attr(x, "model", exact = TRUE)
  if (!is.null(fa_model) && !is.null(fa_model$Vaccounted)) {
    va <- as.matrix(unclass(fa_model$Vaccounted))
    comp_names <- colnames(va)
    if (is.null(comp_names)) {
      comp_names <- factor_names
    }
    ss_loadings <- as.numeric(va["SS loadings", ])
    prop_var <- as.numeric(va["Proportion Var", ])
    cum_var <- if ("Cumulative Var" %in% rownames(va)) {
      as.numeric(va["Cumulative Var", ])
    } else {
      cumsum(prop_var)
    }
    prop_exp <- if ("Proportion Explained" %in% rownames(va)) {
      as.numeric(va["Proportion Explained", ])
    } else if (sum(ss_loadings) > 0) {
      ss_loadings / sum(ss_loadings)
    } else {
      rep(NA_real_, length(ss_loadings))
    }
    return(data.frame(
      Component = comp_names,
      SS_Loadings = ss_loadings,
      Variance = prop_var,
      Variance_Cumulative = cum_var,
      Variance_Proportion = prop_exp,
      row.names = NULL,
      stringsAsFactors = FALSE
    ))
  }

  par_sum <- attr(x, "summary", exact = TRUE)
  if (is.data.frame(par_sum) && all(c("Component", "Variance") %in% names(par_sum))) {
    prop_var <- as.numeric(par_sum$Variance)
    cum_var <- if (
      "Variance_Cumulative" %in% names(par_sum) &&
        !anyNA(par_sum$Variance_Cumulative)
    ) {
      as.numeric(par_sum$Variance_Cumulative)
    } else {
      cumsum(prop_var)
    }
    prop_exp <- if ("Variance_Proportion" %in% names(par_sum)) {
      as.numeric(par_sum$Variance_Proportion)
    } else if (sum(prop_var) > 0) {
      prop_var / sum(prop_var)
    } else {
      rep(NA_real_, length(prop_var))
    }
    return(data.frame(
      Component = as.character(par_sum$Component),
      SS_Loadings = prop_var * n_vars,
      Variance = prop_var,
      Variance_Cumulative = cum_var,
      Variance_Proportion = prop_exp,
      row.names = NULL,
      stringsAsFactors = FALSE
    ))
  }

  loadings_mat <- as.matrix(x[, factor_names, drop = FALSE])
  ss_loadings <- as.numeric(colSums(loadings_mat^2, na.rm = TRUE))
  prop_var <- ss_loadings / n_vars
  total_ss <- sum(ss_loadings)
  prop_exp <- if (total_ss > 0) {
    ss_loadings / total_ss
  } else {
    rep(NA_real_, length(ss_loadings))
  }
  data.frame(
    Component = factor_names,
    SS_Loadings = ss_loadings,
    Variance = prop_var,
    Variance_Cumulative = cumsum(prop_var),
    Variance_Proportion = prop_exp,
    row.names = NULL,
    stringsAsFactors = FALSE
  )
}

#' @keywords internal
.efa_performance_df <- function(x) {
  if (inherits(x, "factanal")) {
    return(data.frame(
      Chi2 = if (is.null(x$STATISTIC)) NA_real_ else as.numeric(x$STATISTIC),
      Chi2_df = if (is.null(x$dof)) NA_real_ else as.numeric(x$dof),
      p_Chi2 = if (is.null(x$PVAL)) NA_real_ else as.numeric(x$PVAL),
      stringsAsFactors = FALSE
    ))
  }

  fa_model <- if (inherits(x, "parameters_efa")) {
    attr(x, "model", exact = TRUE)
  } else {
    x
  }
  if (is.null(fa_model)) {
    return(NULL)
  }
  perf <- tryCatch(
    suppressWarnings(as.data.frame(performance::model_performance(fa_model))),
    error = function(e) NULL
  )
  if (is.null(perf) && !is.null(fa_model$dof)) {
    perf <- data.frame(
      Chi2 = if (is.null(fa_model$STATISTIC)) NA_real_ else as.numeric(fa_model$STATISTIC),
      Chi2_df = as.numeric(fa_model$dof),
      p_Chi2 = if (is.null(fa_model$PVAL)) NA_real_ else as.numeric(fa_model$PVAL),
      stringsAsFactors = FALSE
    )
  }
  perf
}

#' @keywords internal
.efa_factor_columns <- function(tab) {
  non_loading <- c(
    "Variable", "Label", "Complexity", "Uniqueness", "MSA", "Communality"
  )
  is_num <- vapply(tab, is.numeric, logical(1L))
  names(tab)[is_num & !names(tab) %in% non_loading]
}

#' @keywords internal
.efa_summary_for_table <- function(x, table, factor_cols) {
  sum_df <- attr(table, "summary", exact = TRUE)
  if (is.data.frame(sum_df) && all(c("Component", "SS_Loadings", "Variance") %in% names(sum_df))) {
    idx <- match(factor_cols, sum_df$Component)
    if (!anyNA(idx)) {
      return(sum_df[idx, , drop = FALSE])
    }
  }
  if (inherits(x, "factanal")) {
    phi <- .efa_factanal_phi(x)
    base_sum <- .efa_summary_from_factanal(x, factor_names = colnames(x$loadings), phi = phi)
    idx <- match(factor_cols, base_sum$Component)
    if (!anyNA(idx)) {
      return(base_sum[idx, , drop = FALSE])
    }
  } else if (inherits(x, "parameters_efa") || inherits(x, "fa")) {
    ref_tab <- if (inherits(x, "fa")) report_table.fa(x) else report_table.parameters_efa(x)
    base_sum <- attr(ref_tab, "summary", exact = TRUE)
    if (is.data.frame(base_sum)) {
      idx <- match(factor_cols, base_sum$Component)
      if (!anyNA(idx)) {
        return(base_sum[idx, , drop = FALSE])
      }
    }
  }

  n_vars <- nrow(table)
  loadings_mat <- as.matrix(table[, factor_cols, drop = FALSE])
  ss_loadings <- as.numeric(colSums(loadings_mat^2, na.rm = TRUE))
  prop_var <- if (n_vars > 0L) ss_loadings / n_vars else rep(NA_real_, length(ss_loadings))
  total_ss <- sum(ss_loadings)
  prop_exp <- if (total_ss > 0) ss_loadings / total_ss else rep(NA_real_, length(ss_loadings))
  data.frame(
    Component = factor_cols,
    SS_Loadings = ss_loadings,
    Variance = prop_var,
    Variance_Cumulative = cumsum(prop_var),
    Variance_Proportion = prop_exp,
    row.names = NULL,
    stringsAsFactors = FALSE
  )
}

#' @keywords internal
.efa_metadata <- function(x, table = NULL) {
  if (is.null(table)) {
    table <- report_table(x)
  }
  factor_cols <- .efa_factor_columns(table)
  summary_df <- .efa_summary_for_table(x, table = table, factor_cols = factor_cols)

  method <- attr(table, "method", exact = TRUE)
  rotation <- attr(table, "rotation", exact = TRUE)
  n_obs <- attr(table, "n_obs", exact = TRUE)
  converged <- attr(table, "converged", exact = TRUE)
  perf <- attr(table, "performance", exact = TRUE)

  model_n_factors <- length(factor_cols)
  if (inherits(x, "factanal")) {
    if (!is.null(x$factors)) model_n_factors <- as.integer(x$factors)
    if (is.null(method)) method <- x$method
    if (is.null(rotation)) rotation <- .efa_factanal_rotation(x, phi = .efa_factanal_phi(x))
    if (is.null(n_obs)) n_obs <- x$n.obs
    if (is.null(converged)) converged <- !isFALSE(x$converged)
    if (is.null(perf)) perf <- .efa_performance_df(x)
  } else {
    fa_model <- if (inherits(x, "parameters_efa")) attr(x, "model", exact = TRUE) else x
    if (!is.null(fa_model) && !is.null(fa_model$factors)) {
      model_n_factors <- as.integer(fa_model$factors)
    }
    if (is.null(method) && !is.null(fa_model)) method <- fa_model$fm
    if (is.null(rotation)) {
      rotation <- attr(x, "rotation", exact = TRUE)
      if (is.null(rotation) && !is.null(fa_model)) rotation <- fa_model$rotation
    }
    if (is.null(n_obs) && !is.null(fa_model)) n_obs <- fa_model$n.obs
    if (is.null(perf)) perf <- .efa_performance_df(x)
  }

  list(
    n_vars = nrow(table),
    n_factors = length(factor_cols),
    model_n_factors = model_n_factors,
    factor_cols = factor_cols,
    summary_df = summary_df,
    method = .efa_method_label(method),
    rotation = rotation,
    n_obs = n_obs,
    converged = converged,
    performance = perf
  )
}

#' @keywords internal
.efa_format_model_text <- function(meta, include_details = TRUE) {
  rot <- meta$rotation
  has_rot <- !is.null(rot) && length(rot) == 1L && !is.na(rot) &&
    nzchar(rot) && tolower(rot) != "none"

  detail_parts <- character(0L)
  if (include_details) {
    if (!is.null(meta$method) && has_rot) {
      detail_parts <- paste0(meta$method, " extraction with ", rot, " rotation")
    } else if (!is.null(meta$method)) {
      detail_parts <- paste0(meta$method, " extraction, unrotated")
    } else if (has_rot) {
      detail_parts <- paste0(rot, " rotation")
    } else {
      detail_parts <- "unrotated"
    }
  }

  header <- "exploratory factor analysis"
  if (length(detail_parts) > 0L) {
    header <- paste0(header, " (", detail_parts, ")")
  }

  n_text <- if (
    !is.null(meta$n_obs) &&
      length(meta$n_obs) == 1L &&
      is.finite(meta$n_obs)
  ) {
    paste0(" (n = ", insight::format_value(meta$n_obs, protect_integers = TRUE), ")")
  } else {
    ""
  }

  var_word <- if (meta$n_vars == 1L) "variable" else "variables"
  fac_word <- if (meta$n_factors == 1L) "factor" else "factors"

  paste0(
    header,
    " on ",
    meta$n_vars,
    " ",
    var_word,
    n_text,
    ", extracting ",
    meta$n_factors,
    " ",
    fac_word
  )
}

#' @keywords internal
.efa_format_variance_sentence <- function(summary_df, factor_cols) {
  if (!is.data.frame(summary_df) || nrow(summary_df) == 0L) {
    return("")
  }
  prop_var <- summary_df$Variance
  if (anyNA(prop_var)) {
    return("")
  }
  total_pct <- insight::format_value(sum(prop_var) * 100)
  n_factors <- length(factor_cols)
  if (n_factors == 1L) {
    return(paste0(
      "The factor accounted for ",
      total_pct,
      "% of the total variance."
    ))
  }
  per_factor <- paste0(
    factor_cols,
    " = ",
    insight::format_value(prop_var * 100),
    "%"
  )
  paste0(
    "The ",
    n_factors,
    " factors accounted for ",
    total_pct,
    "% of the total variance (",
    toString(per_factor),
    ")."
  )
}

#' @keywords internal
.efa_extract_scalar <- function(df, col) {
  if (is.null(df) || !col %in% names(df)) {
    return(NA_real_)
  }
  val <- as.numeric(df[[col]][1L])
  if (length(val) == 1L && is.finite(val)) val else NA_real_
}

#' @keywords internal
.efa_format_fit_indices <- function(perf, n_factors, n_obs = NA_real_) {
  if (!is.data.frame(perf) || nrow(perf) == 0L) {
    return(list(full = "", summary = ""))
  }

  chi2 <- .efa_extract_scalar(perf, "Chi2")
  chi2_df <- .efa_extract_scalar(perf, "Chi2_df")
  p_chi2 <- .efa_extract_scalar(perf, "p_Chi2")

  chi2_text <- ""
  if (is.finite(chi2) && is.finite(chi2_df) && is.finite(p_chi2)) {
    verdict <- if (p_chi2 < 0.05) "rejected" else "did not reject"
    fac_clause <- if (n_factors == 1L) {
      "1 factor is sufficient"
    } else {
      paste0(n_factors, " factors are sufficient")
    }
    chi2_text <- paste0(
      "The chi-square goodness-of-fit test ",
      verdict,
      " the hypothesis that ",
      fac_clause,
      " (Chi2(",
      insight::format_value(chi2_df, protect_integers = TRUE),
      ") = ",
      insight::format_value(chi2),
      ", ",
      insight::format_p(p_chi2, stars = FALSE, digits = "apa"),
      ")."
    )
  } else if (is.finite(chi2_df) && chi2_df <= 0) {
    chi2_text <- paste0(
      "The model is saturated (df = ",
      insight::format_value(chi2_df, protect_integers = TRUE),
      "), so no goodness-of-fit test is available."
    )
  } else if (is.finite(chi2_df) && (is.null(n_obs) || !is.finite(n_obs))) {
    chi2_text <- paste0(
      "No goodness-of-fit test is available because the sample size was not supplied (df = ",
      insight::format_value(chi2_df, protect_integers = TRUE),
      ")."
    )
  }

  tli <- .efa_extract_scalar(perf, "TLI")
  rmsea <- .efa_extract_scalar(perf, "RMSEA")
  rmsea_low <- .efa_extract_scalar(perf, "RMSEA_CI_low")
  rmsea_high <- .efa_extract_scalar(perf, "RMSEA_CI_high")
  rmsr <- .efa_extract_scalar(perf, "RMSR")
  bic <- .efa_extract_scalar(perf, "BIC")

  indices_full <- character(0L)
  indices_short <- character(0L)

  if (is.finite(tli)) {
    tli_part <- paste0(
      "TLI = ",
      insight::format_value(tli),
      " (",
      as.character(effectsize::interpret_nnfi(tli)),
      ")"
    )
    indices_full <- c(indices_full, tli_part)
    indices_short <- c(indices_short, tli_part)
  }

  if (is.finite(rmsea)) {
    rmsea_interp <- as.character(effectsize::interpret_rmsea(rmsea))
    if (is.finite(rmsea_low) && is.finite(rmsea_high)) {
      rmsea_part <- paste0(
        "RMSEA = ",
        insight::format_value(rmsea),
        " (90% CI [",
        insight::format_value(rmsea_low),
        ", ",
        insight::format_value(rmsea_high),
        "]; ",
        rmsea_interp,
        ")"
      )
    } else {
      rmsea_part <- paste0(
        "RMSEA = ",
        insight::format_value(rmsea),
        " (",
        rmsea_interp,
        ")"
      )
    }
    indices_full <- c(indices_full, rmsea_part)
    indices_short <- c(indices_short, rmsea_part)
  }

  if (is.finite(rmsr)) {
    rmsr_part <- paste0("RMSR = ", insight::format_value(rmsr))
    indices_full <- c(indices_full, rmsr_part)
    indices_short <- c(indices_short, rmsr_part)
  }

  if (is.finite(bic)) {
    indices_full <- c(indices_full, paste0("BIC = ", insight::format_value(bic)))
  }

  idx_full_text <- if (length(indices_full) > 0L) {
    paste0("Model fit indices: ", toString(indices_full), ".")
  } else {
    ""
  }
  idx_short_text <- if (length(indices_short) > 0L) {
    paste0("Model fit indices: ", toString(indices_short), ".")
  } else {
    ""
  }

  list(
    full = .efa_join_sentences(c(chi2_text, idx_full_text)),
    summary = .efa_join_sentences(c(chi2_text, idx_short_text))
  )
}

#' @keywords internal
.efa_format_loadings <- function(table, factor_cols, summary_df, threshold) {
  if (length(factor_cols) == 0L || nrow(table) == 0L) {
    return(list(items = character(0L), header = ""))
  }

  var_names <- if ("Variable" %in% names(table)) {
    as.character(table$Variable)
  } else if (!is.null(rownames(table)) && any(nzchar(rownames(table)))) {
    rownames(table)
  } else {
    paste("Var", seq_len(nrow(table)))
  }

  loadings_mat <- as.matrix(table[, factor_cols, drop = FALSE])

  if (identical(threshold, "max")) {
    best_factor <- apply(abs(loadings_mat), 1L, function(row_vals) {
      if (all(is.na(row_vals))) NA_integer_ else which.max(row_vals)
    })
    header <- if (length(factor_cols) == 1L) {
      "Factor loadings were:"
    } else {
      "Strongest loadings by factor were:"
    }
  } else if (threshold == 0) {
    best_factor <- NULL
    header <- "Factor loadings were:"
  } else {
    best_factor <- NULL
    header <- paste0(
      "Loadings with an absolute value >= ",
      insight::format_value(threshold),
      " were:"
    )
  }

  items <- vapply(
    seq_along(factor_cols),
    function(j) {
      col_name <- factor_cols[j]
      vals <- loadings_mat[, j]

      if (identical(threshold, "max")) {
        keep <- which(!is.na(best_factor) & best_factor == j & is.finite(vals))
      } else {
        keep <- which(is.finite(vals) & abs(vals) >= threshold)
      }

      if (length(keep) > 0L) {
        ord <- keep[order(abs(vals[keep]), decreasing = TRUE)]
        loading_txt <- paste0(
          var_names[ord],
          " (",
          insight::format_value(vals[ord]),
          ")",
          collapse = ", "
        )
      } else if (identical(threshold, "max")) {
        loading_txt <- "no variables had their strongest loading on this factor"
      } else {
        loading_txt <- paste0("no loadings >= ", insight::format_value(threshold))
      }

      meta_part <- ""
      if (is.data.frame(summary_df) && j <= nrow(summary_df)) {
        ss_val <- summary_df$SS_Loadings[j]
        var_val <- summary_df$Variance[j]
        if (is.finite(ss_val) && is.finite(var_val)) {
          meta_part <- paste0(
            " (SS loadings = ",
            insight::format_value(ss_val),
            ", ",
            insight::format_value(var_val * 100),
            "% of total variance)"
          )
        }
      }

      paste0(col_name, meta_part, ": ", loading_txt)
    },
    character(1L)
  )

  list(items = items, header = header)
}

#' @keywords internal
.efa_join_sentences <- function(parts) {
  parts <- parts[nzchar(parts)]
  paste(parts, collapse = " ")
}
