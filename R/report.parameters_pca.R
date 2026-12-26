#' Reporting Principal Component Analyses (PCA)
#'
#' Create reports for principal component analyses from
#' [parameters::principal_components()], [psych::principal()],
#' [stats::prcomp()] and [stats::princomp()].
#'
#' For `prcomp` and `princomp` objects, the loadings are the eigenvectors
#' multiplied by the standard deviations of the components. They equal the
#' correlations between the variables and the components when the analysis
#' used standardized variables (`scale. = TRUE` or `cor = TRUE`).
#' The table stores eigenvalues from before rotation. The report text shows
#' eigenvalues when the analysis uses no rotation.
#'
#' @param x Object of class `parameters_pca` (from
#'   [parameters::principal_components()] or [parameters::model_parameters()]
#'   of a [psych::principal()] object), `prcomp` or `princomp`.
#' @param table A table from `report_table()` for the same object. When
#'   supplied to `report()`, it is used for the text and stored in the report.
#' @param loading_threshold Smallest absolute loading that is named in the
#'   text. Each variable is assigned to the component on which it loads
#'   highest. Defaults to 0.3.
#' @inheritParams report
#'
#' @return `report()` returns a [report()] object. `report_table()` returns a
#'   [report_table()] object with the loadings. The explained variance of the
#'   components is stored in its `variance` attribute. `report_text()` returns
#'   a [report_text()] object.
#'
#' @examples
#' pca <- prcomp(mtcars[, 1:5], scale. = TRUE)
#' report(pca)
#'
#' \donttest{
#' if (requireNamespace("psych", quietly = TRUE)) {
#'   pca <- parameters::principal_components(
#'     mtcars[, 1:5],
#'     n = 2,
#'     rotation = "varimax"
#'   )
#'   r <- report(pca)
#'   r
#'   summary(r)
#'   as.data.frame(r)
#' }
#' }
#' @export
report.parameters_pca <- function(x, ..., table = NULL) {
  if (is.null(table)) {
    table <- report_table(x, ...)
  }
  results_text <- report_text(x, table = table, ...)
  as.report(results_text, table = table, ...)
}

#' @rdname report.parameters_pca
#' @export
report_table.parameters_pca <- function(x, ...) {
  .pca_report_table(.pca_components(x))
}

#' @rdname report.parameters_pca
#' @export
report_text.parameters_pca <- function(
  x,
  table = NULL,
  loading_threshold = 0.3,
  ...
) {
  .pca_report_text(
    .pca_components(x),
    table = table,
    loading_threshold = loading_threshold
  )
}

#' @export
report.prcomp <- report.parameters_pca

#' @export
report_table.prcomp <- report_table.parameters_pca

#' @export
report_text.prcomp <- report_text.parameters_pca

#' @export
report.princomp <- report.parameters_pca

#' @export
report_table.princomp <- report_table.parameters_pca

#' @export
report_text.princomp <- report_text.parameters_pca


# Utils -------------------------------------------------------------------

# Returns list(lds, variance, rotation, n_variables), where `lds` has
# a `Variable` column followed by one column per component and `variance` has
# the columns `Component`, `Eigenvalues` and `Variance` (proportion).
#' @keywords internal
.pca_components <- function(x) {
  if (inherits(x, c("prcomp", "princomp"))) {
    sdev <- unname(x$sdev)
    vectors <- unclass(if (inherits(x, "prcomp")) x$rotation else x$loadings)
    variable_names <- rownames(vectors)
    if (is.null(variable_names)) {
      variable_names <- paste("Var", seq_len(nrow(vectors)))
    }
    n_comp <- ncol(vectors)
    comp_names <- paste0("PC", seq_len(n_comp))
    lds <- sweep(vectors, 2L, sdev[seq_len(n_comp)], "*")
    lds <- data.frame(
      Variable = variable_names,
      lds,
      row.names = NULL,
      stringsAsFactors = FALSE
    )
    names(lds)[-1L] <- comp_names
    variance <- data.frame(
      Component = comp_names,
      Eigenvalues = sdev[seq_len(n_comp)]^2,
      Variance = sdev[seq_len(n_comp)]^2 / sum(sdev^2),
      stringsAsFactors = FALSE
    )
    return(list(
      loadings = lds,
      variance = variance,
      rotation = "none",
      n_variables = nrow(vectors)
    ))
  }

  smry <- as.data.frame(attributes(x)$summary)
  lds <- as.data.frame(x)
  comp_names <- names(lds)[attributes(x)$loadings_columns]
  lds <- lds[c("Variable", comp_names)]
  rotation <- attributes(x)$rotation
  list(
    loadings = lds,
    variance = smry[c("Component", "Eigenvalues", "Variance")],
    rotation = if (is.null(rotation)) "none" else rotation,
    n_variables = nrow(lds)
  )
}

#' @keywords internal
.pca_report_table <- function(comp) {
  variance <- comp$variance
  variance$Variance_Cumulative <- cumsum(variance$Variance)
  as.report_table(
    comp$loadings,
    summary = comp$loadings,
    variance = variance,
    rotation = comp$rotation
  )
}

#' @keywords internal
.pca_report_text <- function(comp, table = NULL, loading_threshold = 0.3) {
  if (is.null(table)) {
    table <- .pca_report_table(comp)
  }
  lds <- as.data.frame(table)
  comp_names <- setdiff(names(lds), "Variable")
  variance <- attr(table, "variance", exact = TRUE)
  variance <- variance[match(comp_names, variance$Component), , drop = FALSE]
  values <- as.matrix(lds[comp_names])
  n_comp <- length(comp_names)

  unrotated <- identical(comp$rotation, "none")
  rotation <- if (unrotated) {
    ""
  } else {
    paste0(" with ", comp$rotation, " rotation")
  }
  pct <- function(p) paste0(insight::format_value(p * 100), "%")

  intro <- paste0(
    "A principal component analysis (PCA)",
    rotation,
    " of ",
    comp$n_variables,
    " variables extracted ",
    n_comp,
    ifelse(n_comp == 1L, " component", " components"),
    " that explain",
    ifelse(n_comp == 1L, "s ", " "),
    pct(sum(variance$Variance)),
    " of the variance."
  )

  # Assign each variable to the component with the highest absolute loading
  closest <- max.col(abs(values), ties.method = "first")
  main_loading <- abs(values[cbind(seq_len(nrow(values)), closest)])
  component_texts <- vapply(
    seq_len(n_comp),
    function(i) {
      rows <- which(closest == i & main_loading >= loading_threshold)
      rows <- rows[order(main_loading[rows], decreasing = TRUE)]
      eigenvalue <- if (unrotated) {
        paste0(" (eigenvalue = ", insight::format_value(variance$Eigenvalues[i]), ")")
      } else {
        ""
      }
      txt <- paste0(comp_names[i], " explains ", pct(variance$Variance[i]), " of the variance", eigenvalue)
      if (length(rows) > 0L) {
        txt <- paste0(
          txt,
          " and is defined by ",
          datawizard::text_concatenate(paste0(
            lds$Variable[rows],
            " (",
            insight::format_value(values[cbind(rows, i)]),
            ")"
          ))
        )
      }
      paste0(txt, ".")
    },
    character(1)
  )

  below <- which(main_loading < loading_threshold)
  note <- ""
  if (length(below) > 0L) {
    note <- paste0(
      " No loading of ",
      datawizard::text_concatenate(lds$Variable[below]),
      ifelse(length(below) == 1L, " reaches ", " reach "),
      insight::format_value(loading_threshold),
      "."
    )
  }

  text_full <- paste0(
    intro,
    " ",
    paste(component_texts, collapse = " "),
    note
  )
  as.report_text(text_full, summary = intro)
}
