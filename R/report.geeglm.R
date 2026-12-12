#' @export
report_random.geeglm <- function(x, ...) {
  cluster <- insight::find_random(x, flatten = TRUE)
  corstr <- x$corstr
  text_full <- paste0(
    "The model accounted for clustering within ",
    datawizard::text_concatenate(cluster),
    if (!is.null(corstr)) {
      paste0(" (working correlation structure: ", corstr, ")")
    }
  )
  as.report_random(text_full, summary = text_full, ...)
}
