# dwc_iri_terms.R
#
# Merge Quick Reference terms that share a term_name into a single row, moving
# the IRI variant's details into `*_iri` columns.
#
# Many terms appear twice in the Quick Reference: once as a plain-literal term
# (e.g. dwc:behavior) and once as its IRI-valued counterpart (dwciri:behavior).
# For each duplicated term_name, the plain row is kept and the IRI row's
# qualified_name, identifier, link, class, class_link and sets are copied into
# qualified_name_secondary, identifier_secondary, link_secondary, class_secondary
# , class_link_secondary and sets_secondary. The IRI row is then dropped, 
# leaving one row per term_name.
#
# A row counts as the IRI variant when its namespace ends in "iri" (dwciri,
# chronoiri, ecoiri) or its class is "UseWithIRI" (which catches
# dcterms:language vs dc:language). If neither or both rows of a pair look
# like the IRI variant (e.g. dwc:protocolReferences vs
# eco:protocolReferences), the choice is arbitrary: the row that comes first in
# `tdwg_terms` is kept and the later one fills the `*_secondary` columns.
#
# Rows whose term_name is not duplicated get NA in the `*_secondary` columns.
#
# Usage:
#   source(rprojroot::find_root_file("functions", "dwc_unique_terms.R",
#     criterion = rprojroot::is_rstudio_project))
#   tdwg_terms <- merge_dwc_unique_terms(tdwg_terms)

dwc_iri_cols <- c("qualified_name", "identifier", "link", "class",
                  "class_link", "sets")

# Return `tdwg_terms` with one row per term_name and the `*_iri` columns
# added (see above). Needs term_name, qualified_name, identifier, link,
# class, class_link and sets columns.
merge_dwc_unique_terms <- function(tdwg_terms) {
  missing_cols <- setdiff(c("term_name", dwc_iri_cols), names(tdwg_terms))
  if (length(missing_cols) > 0) {
    stop("tdwg_terms is missing column(s): ", paste(missing_cols, collapse = ", "))
  }

  n_copies <- table(tdwg_terms$term_name)
  if (any(n_copies > 2)) {
    stop("term_name(s) appearing more than twice: ",
         paste(names(n_copies)[n_copies > 2], collapse = ", "))
  }

  namespace <- sub(":.*$", "", tdwg_terms$qualified_name)
  is_iri <- grepl("iri$", namespace) |
    (!is.na(tdwg_terms$class) & tdwg_terms$class == "UseWithIRI")

  # Order so that within each term_name the non-IRI row comes first, ties
  # keeping their original order; the first row of each pair is the one kept.
  ord <- order(tdwg_terms$term_name, is_iri, seq_len(nrow(tdwg_terms)))
  secondary <- logical(nrow(tdwg_terms))
  secondary[ord] <- duplicated(tdwg_terms$term_name[ord])

  # Copy each secondary row's fields onto its primary row.
  primary_idx <- match(tdwg_terms$term_name[secondary],
                       tdwg_terms$term_name[!secondary])
  out <- tdwg_terms[!secondary, , drop = FALSE]
  for (col in dwc_iri_cols) {
    iri_col <- paste0(col, "_secondary")
    out[[iri_col]] <- NA_character_
    out[[iri_col]][primary_idx] <- as.character(tdwg_terms[[col]][secondary])
  }

  # Report pairs where the kept row was chosen arbitrarily.
  pair_names <- tdwg_terms$term_name[secondary]
  n_iri <- tapply(is_iri, tdwg_terms$term_name, sum)[pair_names]
  arbitrary <- pair_names[n_iri != 1]
  if (length(arbitrary) > 0) {
    message("No single IRI variant for ", length(arbitrary),
            " term(s); kept the first row: ", paste(arbitrary, collapse = ", "))
  }

  rownames(out) <- NULL
  out
}
