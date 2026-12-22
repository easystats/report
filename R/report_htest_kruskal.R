# report_table -----------------

.report_table_kruskal <- function(table_full, effsize) {
  tab_attr <- attributes(effsize)$table
  if (is.null(tab_attr)) {
    tab_attr <- data.frame()
  }
  table_full <- cbind(table_full, tab_attr)
  list(table = NULL, table_full = table_full)
}

# report_effectsize ---------------------

.report_effectsize_kruskal <- function(x, dot_args) {
  effect_args <- c(list(x), dot_args)
  kruskal_table <- do.call(effectsize::effectsize, effect_args)
  ci <- attributes(kruskal_table)$ci

  interpret_args <- c(list(kruskal_table$rank_epsilon_squared), dot_args)
  interpretation <- do.call(
    effectsize::interpret_epsilon_squared,
    interpret_args
  )
  rules <- .text_effectsize(attr(attr(interpretation, "rules"), "rule_name"))

  main <- paste0(
    "Epsilon squared (rank) = ",
    insight::format_value(kruskal_table$rank_epsilon_squared)
  )

  # effectsize returns no CI if the 'boot' package is not installed
  statistics <- main
  if (!is.null(ci) && all(c("CI_low", "CI_high") %in% names(kruskal_table))) {
    statistics <- paste0(
      main,
      ", ",
      insight::format_ci(
        CI_low = kruskal_table$CI_low,
        CI_high = kruskal_table$CI_high,
        ci = ci
      )
    )
  }

  list(
    table = kruskal_table[setdiff(names(kruskal_table), "CI")],
    statistics = statistics,
    interpretation = interpretation,
    rules = rules,
    ci = ci,
    main = main
  )
}

# report_model ----------------------------

.report_model_kruskal <- function(x, table) {
  if ("Parameter2" %in% names(table)) {
    group_labels <- as.character(table$Parameter2)
    group <- tryCatch(str2lang(group_labels[1L]), error = function(e) NULL)
    if (
      is.call(group) &&
        length(group) == 2L &&
        (identical(group[[1L]], quote(as.factor)) ||
          identical(group[[1L]], quote(base::as.factor)))
    ) {
      group_label <- insight::safe_deparse(group[[2L]])
      if (nzchar(group_label)) {
        group_labels[1L] <- group_label
        table$Parameter2 <- group_labels
      }
    }
  } else if ("Parameter" %in% names(table)) {
    # list interface, e.g. kruskal.test(list(x, y, z)), has no location
    return(paste0(
      trimws(x$method),
      " testing the difference in ranks between the groups in ",
      table$Parameter[[1]]
    ))
  }

  .report_model_wilcox(x, table)
}

.report_parameters_kruskal <- function(table, stats, effsize, ...) {
  text_full <- paste0(
    "statistically ",
    effectsize::interpret_p(table$p, rules = "default"),
    ", and ",
    attributes(effsize)$interpretation,
    " (",
    paste0("Kruskal-Wallis ", stats),
    ")"
  )

  text_short <- paste0(
    "statistically ",
    effectsize::interpret_p(table$p, rules = "default"),
    ", and ",
    attributes(effsize)$interpretation,
    " (",
    paste0("Kruskal-Wallis ", summary(stats)),
    ")"
  )

  list(text_short = text_short, text_full = text_full)
}
