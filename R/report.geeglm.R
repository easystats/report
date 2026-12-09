#' @export
report_random.geeglm <- function(x, ...) {
  cluster <- insight::find_random(x, flatten = TRUE)
  structure <- x$corstr
  text_full <- paste0(
    "The model accounted for clustering within ",
    datawizard::text_concatenate(cluster),
    if (!is.null(structure)) {
      paste0(" (working correlation structure: ", structure, ")")
    }
  )
  as.report_random(text_full, summary = text_full, ...)
}
