#' Calculate alpha diversity per sampling event
#'
#' This function calculates alpha diversity (number of distinct taxa) for
#' each sampling event based on the \code{occurrence} table, and attaches the
#' result as a new column \code{alphadiv} to the \code{event} table.
#' Optionally, alpha diversity is calculated separately for each taxon group
#' (guild).
#'
#' @param dat A list with at least two elements:
#'   \itemize{
#'     \item \code{event}: a data frame (or tibble) with one row per sampling
#'       event and a column \code{eventID}.
#'     \item \code{occurrence}: a data frame (or tibble) with at least the
#'       columns \code{eventID} and \code{taxonID}, where each row represents
#'       the occurrence of a taxon in an event.
#'   }
#' @param taxon_group An optional character string giving the name of a column
#'   in \code{dat$occurrence} that assigns each taxon to a group (guild), e.g.
#'   created with \code{\link{add_taxon_group}}. If \code{NULL} (the default),
#'   alpha diversity is calculated over all taxa.
#'
#' @return
#' The input list \code{dat} with its \code{event} component modified:
#' a numeric column \code{alphadiv} is added, giving the number of distinct
#' taxa (\code{taxonID}) recorded for each \code{eventID}. Events with no
#' occurrences receive \code{alphadiv = 0}.
#'
#' If \code{taxon_group} is given, one column per group is added instead,
#' named \code{alphadiv_<group>}. Events without records of a group receive
#' \code{0}. Occurrences with a missing (\code{NA}) group value are ignored.
#'
#' @details
#' Alpha diversity is computed as the count of distinct \code{taxonID}
#' values per \code{eventID} in \code{dat$occurrence}. The resulting
#' values are left-joined to \code{dat$event} by \code{eventID}.
#'
#' @seealso \code{\link{add_taxon_group}}
#'
#' @importFrom dplyr left_join group_by summarise n_distinct
#' @importFrom tidyr replace_na pivot_wider
#' @importFrom magrittr %>%
#' @export
#'
#' @examples
#' dat <- calc_alphadiv(mzb)
#' head(dat$event)
#'
#' # Separately per taxon group
#' dat <- add_taxon_group(mzb, groups = list(Crustacea = c("Gammaridae",
#'                                                         "Asellidae")))
#' dat <- calc_alphadiv(dat, taxon_group = "taxonGroup")
#' head(dat$event)
#'
calc_alphadiv <- function(dat, taxon_group = NULL) {
  if (is.null(taxon_group)) {
    dat$event <- dat$event %>%
      left_join(
        dat$occurrence %>%
          dplyr::group_by(eventID) %>%
          dplyr::summarise(alphadiv = n_distinct(taxonID)),
        by = "eventID"
      ) %>%
      tidyr::replace_na(list(alphadiv = 0))
  } else {
    .check_taxon_group(dat, taxon_group)
    summary <- dat$occurrence %>%
      dplyr::group_by(eventID, .data[[taxon_group]]) %>%
      dplyr::summarise(alphadiv = n_distinct(taxonID), .groups = "drop")
    wide <- .spread_taxon_group(summary, taxon_group, "alphadiv", "alphadiv")
    dat$event <- .join_taxon_group(dat$event, wide)
  }
  return(dat)
}
