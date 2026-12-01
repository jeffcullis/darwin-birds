# gbif_dwc_terms.R
#
# Fetch the list of occurrence terms that GBIF indexes from
# https://api.gbif.org/v1/occurrence/term and turn it into a data frame.
#
# The API returns a JSON array with one object per term, with these fields:
# simpleName, qualifiedName, source and, for most terms, group. The data
# frame has one row per term, with these columns:
#   simple_name     local term name, e.g. "occurrenceID"
#   qualified_name  term IRI, e.g. http://rs.tdwg.org/dwc/terms/occurrenceID
#   source          GBIF term enum the term comes from, e.g. "DwcTerm",
#                   "DcTerm", "GbifTerm"
#   group           class/group GBIF files the term under, e.g. "Occurrence",
#                   "Taxon"; NA for terms that have no group
#
# Usage:
#   source(rprojroot::find_root_file("functions", "gbif_dwc_terms.R",
#     criterion = rprojroot::is_rstudio_project))
#   gbif_terms <- get_gbif_dwc_terms()                 # writes the CSV too
#   gbif_terms <- get_gbif_dwc_terms(out_file = NULL)  # data frame only

gbif_terms_url <- "https://api.gbif.org/v1/occurrence/term"

# Download the GBIF occurrence term list from `url` and return it as a data
# frame. If `out_file` isn't NULL, also write the data frame there as CSV
# (missing values written as empty cells).
get_gbif_dwc_terms <- function(
    out_file = rprojroot::find_root_file(
      "data", "external", "gbif_dwc_terms.csv",
      criterion = rprojroot::is_rstudio_project),
    url = gbif_terms_url) {
  raw <- jsonlite::fromJSON(url, simplifyDataFrame = TRUE)
  if (!is.data.frame(raw) || nrow(raw) == 0) {
    stop("No terms returned from ", url)
  }

  # Map API fields to column names; a field missing from every term (e.g. if
  # GBIF stops sending `group`) becomes an all-NA column.
  fields <- c(simple_name = "simpleName", qualified_name = "qualifiedName",
              source = "source", group = "group")
  terms <- as.data.frame(
    lapply(fields, function(f) {
      if (f %in% names(raw)) as.character(raw[[f]]) else NA_character_
    }),
    stringsAsFactors = FALSE
  )

  if (!is.null(out_file)) {
    dir.create(dirname(out_file), recursive = TRUE, showWarnings = FALSE)
    readr::write_csv(terms, out_file, na = "")
    message("Wrote ", nrow(terms), " GBIF terms -> ", out_file)
  }
  terms
}
