#' Check that a taxon-group column exists (internal)
#'
#' @param dat A msk data list.
#' @param taxon_group Name of the grouping column in \code{dat$occurrence}.
#' @return Invisibly \code{TRUE}; stops with an informative error otherwise.
#' @noRd
.check_taxon_group <- function(dat, taxon_group) {
  if (!is.character(taxon_group) || length(taxon_group) != 1) {
    stop("'taxon_group' must be a single column name.")
  }
  if (!taxon_group %in% names(dat$occurrence)) {
    stop("Column '", taxon_group, "' not found in dat$occurrence. ",
         "Use add_taxon_group() to create it.")
  }
  invisible(TRUE)
}

#' Spread a per-event summary into one column per taxon group (internal)
#'
#' @param summary A data frame with columns \code{eventID}, the taxon-group
#'   column, and the value column.
#' @param taxon_group Name of the taxon-group column.
#' @param value_col Name of the value column.
#' @param prefix Prefix of the resulting column names
#'   (\code{"<prefix>_<group>"}).
#' @return A tibble with one row per \code{eventID} and one column per group.
#' @noRd
.spread_taxon_group <- function(summary, taxon_group, value_col, prefix) {
  summary <- summary[!is.na(summary[[taxon_group]]), ]
  summary[["..name"]] <- paste0(prefix, "_", as.character(summary[[taxon_group]]))
  wide <- tidyr::pivot_wider(
    summary[, c("eventID", "..name", value_col)],
    names_from  = "..name",
    values_from = value_col,
    values_fill = 0
  )
  tibble::as_tibble(wide)
}

#' Join per-group columns to the event table, filling missing events with 0
#' (internal)
#'
#' @param event The event table.
#' @param wide Output of \code{.spread_taxon_group()}.
#' @return The event table with the additional columns.
#' @noRd
.join_taxon_group <- function(event, wide) {
  new_cols <- setdiff(names(wide), "eventID")
  event <- dplyr::left_join(event, wide, by = "eventID")
  for (nm in new_cols) {
    event[[nm]][is.na(event[[nm]])] <- 0
  }
  event
}
