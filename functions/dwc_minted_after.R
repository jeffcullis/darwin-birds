# dwc_minted_after.R
#
# Select Darwin Core terms minted after a given date.
#
# Works on the `minted_on` column added by add_dwc_minted_on() (dwc_minted_on.R),
# which is stored as character (YYYY-MM-DD); Date columns also work. Terms with
# no minted date (NA) are dropped.
#
# Usage:
#   source(rprojroot::find_root_file("functions", "dwc_minted_after.R",
#     criterion = rprojroot::is_rstudio_project))
#   new_terms <- dwc_minted_after(tdwg_terms, "2021-07-15")
#   new_terms <- dwc_minted_after(tdwg_terms, "2021-07-15", inclusive = TRUE)

# Return the rows of `terms_df` whose `date_col` is after `date` (strictly
# after, or on-or-after when `inclusive = TRUE`). `date` may be a Date or a
# "YYYY-MM-DD" string.
dwc_minted_after <- function(terms_df, date, date_col = "minted_on",
                             inclusive = FALSE) {
  if (!date_col %in% names(terms_df)) {
    stop("Column '", date_col, "' not found in terms_df.", call. = FALSE)
  }

  cutoff <- as.Date(date)
  if (length(cutoff) != 1 || is.na(cutoff)) {
    stop("`date` must be a single valid date (YYYY-MM-DD).", call. = FALSE)
  }

  minted <- as.Date(terms_df[[date_col]])
  keep <- if (inclusive) minted >= cutoff else minted > cutoff

  terms_df[!is.na(keep) & keep, , drop = FALSE]
}
