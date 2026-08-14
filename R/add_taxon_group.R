#' Assign taxa to groups (guilds)
#'
#' Adds a grouping column to \code{dat$occurrence} that assigns each taxon to a
#' group (guild), e.g. insects vs. the rest, cold-water vs. warm-water species,
#' or specialists vs. generalists. The resulting column can be passed to the
#' \code{taxon_group} argument of the \code{calc_*()} functions to calculate
#' indicators separately for each group.
#'
#' @param dat A list with an \code{occurrence} element containing a column
#'   \code{taxonID} (see \code{\link{as_msk}}).
#' @param groups The group definition, either
#'   \itemize{
#'     \item a \strong{named list} of taxon vectors, where the names are the
#'       group labels and the elements are the \code{taxonID} values belonging
#'       to that group, or
#'     \item a \strong{data frame} with two columns: taxon identifiers in the
#'       first, group labels in the second.
#'   }
#' @param col_name Name of the column to add to \code{dat$occurrence}.
#'   Default: \code{"taxonGroup"}.
#' @param default Label for taxa not covered by \code{groups}. Use
#'   \code{NULL} to leave them as \code{NA} (they are then ignored by the
#'   \code{calc_*()} functions). Default: \code{"other"}.
#'
#' @return
#' The input list \code{dat} with an additional character column
#' (named by \code{col_name}) in its \code{occurrence} component.
#'
#' @details
#' A taxon listed in more than one group is assigned to the first matching
#' group and a warning is issued -- groups are meant to be mutually exclusive.
#' The comparison is made on \code{as.character(taxonID)}, so numeric species
#' codes (as in \code{\link{fisch}}) can be supplied as numbers or as strings.
#'
#' @seealso \code{\link{calc_alphadiv}}, \code{\link{calc_abundance}},
#'   \code{\link{calc_gammadiv}}, \code{\link{calc_betadiv}}
#'
#' @export
#'
#' @examples
#' # Insects vs. the rest, using the macroinvertebrate dataset.
#' # All non-insect taxa of the IBCH taxa list present in `mzb`:
#' non_insects <- c(
#'   "Amphipoda", "Ancylidae", "Asellidae", "Astacidae", "Bithyniidae",
#'   "BRYOZOA", "Cambaridae", "Cnidaria", "CNIDARIA", "Corbiculidae",
#'   "Dendrocoelidae", "Dreissenidae", "Dugesiidae", "Erpobdellidae",
#'   "Gammaridae", "Glossiphoniidae", "Hirudidae (Tachet)", "Hydracarina",
#'   "Hydrobiidae", "Lymnaeidae", "Nemathelminthes", "Neritidae",
#'   "Oligochaeta", "Physidae", "Piscicolidae", "Planariidae", "Planorbidae",
#'   "PORIFERA", "Sphaeriidae", "Valvatidae", "Viviparidae"
#' )
#'
#' dat <- add_taxon_group(
#'   mzb,
#'   groups  = list(other = non_insects),
#'   default = "Insecta"
#' )
#' table(dat$occurrence$taxonGroup)
#'
#' # Indicators per group
#' calc_gammadiv(dat, group_by_col = "year", taxon_group = "taxonGroup")
#'
#' # Group definition via a lookup table
#' lookup <- data.frame(
#'   taxonID = c("Baetidae", "Gammaridae"),
#'   guild   = c("Insecta", "Crustacea")
#' )
#' dat <- add_taxon_group(mzb, groups = lookup, col_name = "guild")
#' table(dat$occurrence$guild)
#'
add_taxon_group <- function(dat,
                            groups,
                            col_name = "taxonGroup",
                            default  = "other") {

  if (is.null(dat$occurrence) || !"taxonID" %in% names(dat$occurrence)) {
    stop("dat$occurrence with a column 'taxonID' is required.")
  }

  # ---- Build lookup: taxonID -> group label ------------------------------
  if (is.data.frame(groups)) {
    if (ncol(groups) < 2) {
      stop("'groups' as a data frame needs at least two columns ",
           "(taxon identifier, group label).")
    }
    lookup <- stats::setNames(
      as.character(groups[[2]]),
      as.character(groups[[1]])
    )
  } else if (is.list(groups)) {
    nms <- names(groups)
    if (is.null(nms) || any(!nzchar(nms))) {
      stop("All elements of 'groups' must be named; the names are used as ",
           "group labels.")
    }
    lookup <- stats::setNames(
      rep(nms, lengths(groups)),
      as.character(unlist(groups, use.names = FALSE))
    )
  } else {
    stop("'groups' must be a named list of taxon vectors or a data frame.")
  }

  dupes <- unique(names(lookup)[duplicated(names(lookup))])
  if (length(dupes) > 0) {
    warning("Taxa assigned to more than one group; first assignment used: ",
            paste(dupes, collapse = ", "))
    lookup <- lookup[!duplicated(names(lookup))]
  }

  # ---- Assign ------------------------------------------------------------
  grp <- unname(lookup[as.character(dat$occurrence$taxonID)])
  if (!is.null(default)) {
    grp[is.na(grp)] <- as.character(default)
  }

  dat$occurrence[[col_name]] <- grp
  return(dat)
}
