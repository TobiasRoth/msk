#' Calculate gamma diversity
#'
#' Calculates gamma diversity (total number of distinct taxa) across all
#' sampling events, optionally grouped by a variable in the \code{event}
#' table (e.g. year) and/or by taxon group (guild).
#'
#' @param dat A list with at least two elements:
#'   \itemize{
#'     \item \code{event}: a data frame (or tibble) with one row per sampling
#'       event and a column \code{eventID}.
#'     \item \code{occurrence}: a data frame (or tibble) with at least the
#'       columns \code{eventID} and \code{taxonID}.
#'   }
#' @param group_by_col An optional character string giving the name of a
#'   column in \code{dat$event} to group by (e.g. \code{"year"}).
#'   If \code{NULL} (the default), gamma diversity is computed across all
#'   events without grouping.
#' @param taxon_group An optional character string giving the name of a column
#'   in \code{dat$occurrence} that assigns each taxon to a group (guild), e.g.
#'   created with \code{\link{add_taxon_group}}. If given, gamma diversity is
#'   reported separately for each group (one row per group, in addition to
#'   \code{group_by_col}). Occurrences with a missing (\code{NA}) group value
#'   are ignored.
#'
#' @return
#' A tibble with one row per group and a column \code{gammadiv}. Columns for
#' \code{group_by_col} and \code{taxon_group} are included if supplied. If
#' neither is supplied, a single-row tibble with \code{gammadiv}.
#'
#' @details
#' Gamma diversity is the total number of distinct \code{taxonID} values
#' observed across all events (or within each group). Events are first
#' joined with occurrences by \code{eventID}, then distinct taxa are
#' counted per group.
#'
#' @seealso \code{\link{add_taxon_group}}
#'
#' @importFrom dplyr left_join group_by summarise n_distinct across all_of
#' @importFrom magrittr %>%
#' @export
#'
#' @examples
#' # Overall gamma diversity
#' calc_gammadiv(mzb)
#'
#' # Gamma diversity per year
#' calc_gammadiv(mzb, group_by_col = "year")
#'
#' # Gamma diversity per year and taxon group
#' dat <- add_taxon_group(mzb, groups = list(Crustacea = c("Gammaridae",
#'                                                         "Asellidae")))
#' calc_gammadiv(dat, group_by_col = "year", taxon_group = "taxonGroup")
#'
calc_gammadiv <- function(dat, group_by_col = NULL, taxon_group = NULL) {
  occ <- dat$occurrence %>%
    dplyr::left_join(dat$event, by = "eventID")

  if (!is.null(taxon_group)) {
    .check_taxon_group(dat, taxon_group)
    occ <- occ[!is.na(occ[[taxon_group]]), ]
  }

  group_cols <- c(group_by_col, taxon_group)

  if (length(group_cols) == 0) {
    res <- occ %>%
      dplyr::summarise(gammadiv = dplyr::n_distinct(taxonID))
  } else {
    res <- occ %>%
      dplyr::group_by(dplyr::across(dplyr::all_of(group_cols))) %>%
      dplyr::summarise(gammadiv = dplyr::n_distinct(taxonID),
                       .groups = "drop")
  }
  return(res)
}
