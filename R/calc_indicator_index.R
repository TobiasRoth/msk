#' Normalize indicator values to a reference (base = 100)
#'
#' Takes a summary table (e.g. output of \code{\link{calc_gammadiv}}) and
#' normalizes a value column relative to a reference group, producing an
#' index where the reference equals 100.
#'
#' @param data A data frame or tibble containing the indicator values.
#' @param value_col Character string naming the column with indicator values
#'   to normalize (e.g. \code{"gammadiv"}).
#' @param group_col Character string naming the grouping column
#'   (e.g. \code{"year"}).
#' @param ref_value The value of \code{group_col} to use as the reference
#'   (e.g. \code{2012}). The indicator value for this group becomes 100.
#' @param by An optional character vector naming further columns (e.g. a
#'   taxon group created with \code{\link{add_taxon_group}}). If given, the
#'   normalization is done separately within each combination of these
#'   columns, i.e. every taxon group gets its own reference of 100.
#'
#' @return
#' The input data frame with an additional column \code{index}, where
#' each value is \code{(value / reference_value) * 100}.
#'
#' @details
#' This is a simple normalization commonly used to compare temporal changes
#' in biodiversity indicators. The reference group (e.g. the first survey
#' year) is set to 100 and all other values are expressed relative to it.
#'
#' @seealso \code{\link{add_taxon_group}}
#'
#' @export
#'
#' @examples
#' gamma <- calc_gammadiv(mzb, group_by_col = "year")
#' calc_indicator_index(gamma, "gammadiv", "year", ref_value = 2012)
#'
#' # One index per taxon group
#' dat <- add_taxon_group(mzb, groups = list(Crustacea = c("Gammaridae",
#'                                                         "Asellidae")))
#' gamma <- calc_gammadiv(dat, group_by_col = "year",
#'                        taxon_group = "taxonGroup")
#' calc_indicator_index(gamma, "gammadiv", "year", ref_value = 2012,
#'                      by = "taxonGroup")
#'
calc_indicator_index <- function(data, value_col, group_col, ref_value,
                                 by = NULL) {
  if (is.null(by)) {
    data$index <- .index_values(data[[value_col]], data[[group_col]],
                                ref_value, group_col)
    return(data)
  }

  missing_by <- setdiff(by, names(data))
  if (length(missing_by) > 0) {
    stop("Column(s) not found in data: ", paste(missing_by, collapse = ", "))
  }

  key <- do.call(paste, c(as.list(data[, by, drop = FALSE]), sep = "\r"))
  data$index <- NA_real_
  for (k in unique(key)) {
    rows <- key == k
    data$index[rows] <- .index_values(data[[value_col]][rows],
                                      data[[group_col]][rows],
                                      ref_value, group_col)
  }
  return(data)
}

#' Normalize a vector of indicator values to a reference (internal)
#'
#' @param values Numeric vector of indicator values.
#' @param groups Vector of group labels, same length as \code{values}.
#' @param ref_value The reference group label.
#' @param group_col Name of the grouping column (for error messages).
#' @return Numeric vector of index values (reference = 100).
#' @noRd
.index_values <- function(values, groups, ref_value, group_col) {
  ref_row <- groups == ref_value
  if (!any(ref_row, na.rm = TRUE)) {
    stop("ref_value '", ref_value, "' not found in column '", group_col, "'.")
  }
  ref_val <- values[which(ref_row)[1]]
  if (is.na(ref_val) || ref_val == 0) {
    stop("Reference value is NA or zero; cannot compute index.")
  }
  (values / ref_val) * 100
}
