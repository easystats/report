#' Reporting lists of objects
#'
#' Report each element of a list, for example the results of `lapply()` over
#' several tests or models. The method returns a list with the report of each
#' element and keeps the names of the list.
#'
#' @param x A list of objects that [report()] supports, such as `htest`
#'   objects or models.
#' @param ... Arguments passed to the `report()` method of each element.
#'
#' @examples
#' tests <- lapply(
#'   iris[2:4],
#'   function(y) t.test(y, iris$Sepal.Length, paired = TRUE)
#' )
#' report(tests)
#' @return A list of objects with class `report`, with one element per element of `x`.
#' @export
report.list <- function(x, ...) {
  if (length(x) == 0L) {
    insight::format_error("Cannot report an empty list.")
  }
  lapply(x, report, ...)
}
