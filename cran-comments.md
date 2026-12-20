## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

## Notes for the reviewer

* The data are bundled in `R/sysdata.rda` (about 0.7 MB, xz-compressed),
  so examples, tests and the vignette run offline and make no network
  calls. The data are rebuilt from data.gov.au by a script in the
  GitHub repository, not at runtime.
* 'httr2', 'jsonlite' and 'readxl' are in Suggests because only that
  rebuild script needs them. Tests of the rebuild code use mocked
  responses; the few tests that read data.gov.au skip on CRAN and when
  it is unreachable.
