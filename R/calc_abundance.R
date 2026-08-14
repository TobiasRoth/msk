#' Calculate abundance per sampling event
#'
#' Calculates abundance for each sampling event and attaches the result
#' as a new column to the \code{event} table. Two methods are available:
#' total abundance (sum of all individuals) or mean abundance per taxon
#' (mean of per-taxon individual counts). Optionally, abundance is calculated
#' separately for each taxon group (guild).
#'
#' @param dat A list with at least two elements:
#'   \itemize{
#'     \item \code{event}: a data frame (or tibble) with one row per sampling
#'       event and a column \code{eventID}.
#'     \item \code{occurrence}: a data frame (or tibble) with at least the
#'       columns \code{eventID}, \code{taxonID}, and \code{individualCount}.
#'   }
#' @param method Character string specifying the abundance metric:
#'   \itemize{
#'     \item \code{"total"} (default): sum of \code{individualCount} per event.
#'       Result column: \code{abundance}.
#'     \item \code{"mean_per_taxon"}: mean of per-taxon individual counts per
#'       event. Counts are first summed within each taxon (to handle multiple
#'       rows per taxon), then averaged across taxa. Result column:
#'       \code{abundance_mean}. Less sensitive to dominant taxa than
#'       \code{"total"}.
#'   }
#' @param taxon_group An optional character string giving the name of a column
#'   in \code{dat$occurrence} that assigns each taxon to a group (guild), e.g.
#'   created with \code{\link{add_taxon_group}}. If \code{NULL} (the default),
#'   abundance is calculated over all taxa.
#'
#' @return
#' The input list \code{dat} with its \code{event} component modified.
#' A numeric column is added (\code{abundance} or \code{abundance_mean},
#' depending on \code{method}). Events with no occurrences receive \code{0}.
#'
#' If \code{taxon_group} is given, one column per group is added instead,
#' named \code{abundance_<group>} (or \code{abundance_mean_<group>}).
#' Events without records of a group receive \code{0}. Occurrences with a
#' missing (\code{NA}) group value are ignored.
#'
#' @seealso \code{\link{add_taxon_group}}
#'
#' @importFrom dplyr left_join group_by summarise
#' @importFrom tidyr replace_na pivot_wider
#' @importFrom magrittr %>%
#' @export
#'
#' @examples
#' dat <- calc_abundance(mzb)
#' head(dat$event)
#'
#' dat <- calc_abundance(mzb, method = "mean_per_taxon")
#' head(dat$event)
#'
#' # Separately per taxon group
#' dat <- add_taxon_group(mzb, groups = list(Crustacea = c("Gammaridae",
#'                                                         "Asellidae")))
#' dat <- calc_abundance(dat, taxon_group = "taxonGroup")
#' head(dat$event)
#'
calc_abundance <- function(dat, method = "total", taxon_group = NULL) {
  method <- match.arg(method, c("total", "mean_per_taxon"))
  value_col <- if (method == "total") "abundance" else "abundance_mean"

  if (is.null(taxon_group)) {
    if (method == "total") {
      summary <- dat$occurrence %>%
        dplyr::group_by(eventID) %>%
        dplyr::summarise(abundance = sum(individualCount, na.rm = TRUE),
                         .groups = "drop")
    } else {
      summary <- dat$occurrence %>%
        dplyr::group_by(eventID, taxonID) %>%
        dplyr::summarise(indCount = sum(individualCount, na.rm = TRUE),
                         .groups = "drop") %>%
        dplyr::group_by(eventID) %>%
        dplyr::summarise(abundance_mean = mean(indCount, na.rm = TRUE),
                         .groups = "drop")
    }
    dat$event <- dat$event %>%
      left_join(summary, by = "eventID")
    dat$event[[value_col]][is.na(dat$event[[value_col]])] <- 0
  } else {
    .check_taxon_group(dat, taxon_group)
    if (method == "total") {
      summary <- dat$occurrence %>%
        dplyr::group_by(eventID, .data[[taxon_group]]) %>%
        dplyr::summarise(abundance = sum(individualCount, na.rm = TRUE),
                         .groups = "drop")
    } else {
      summary <- dat$occurrence %>%
        dplyr::group_by(eventID, .data[[taxon_group]], taxonID) %>%
        dplyr::summarise(indCount = sum(individualCount, na.rm = TRUE),
                         .groups = "drop") %>%
        dplyr::group_by(eventID, .data[[taxon_group]]) %>%
        dplyr::summarise(abundance_mean = mean(indCount, na.rm = TRUE),
                         .groups = "drop")
    }
    wide <- .spread_taxon_group(summary, taxon_group, value_col, value_col)
    dat$event <- .join_taxon_group(dat$event, wide)
  }
  return(dat)
}
