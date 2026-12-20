## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission (ausbudget 0.1.0).
* The URL check from this machine reports 403 for the ORCID link in the
  author list, which orcid.org returns to automated requests; the iD is
  valid.

## Notes for the reviewer

* The data are bundled in `R/sysdata.rda` (about 0.7 MB, xz-compressed),
  so examples, tests and the vignette run offline and make no network
  calls. The data are rebuilt by a script in the GitHub repository
  (`data-raw/`, excluded from the build), not at runtime.
* The bundled data are Australian Government publications under
  Creative Commons Attribution licences. The Commonwealth of Australia
  is listed as a copyright holder in Authors@R, `inst/COPYRIGHTS` sets
  out which licence covers which source, and every result carries its
  source URL and licence.
* 'httr2', 'jsonlite', 'readxl', 'xml2' and 'pdftools' are in Suggests
  because only the rebuild code needs them. Tests of that code use
  bundled fixtures; the few tests that read data.gov.au or
  budget.gov.au skip on CRAN and when the site is unreachable.
