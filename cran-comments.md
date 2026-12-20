## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

## Notes for the reviewer

* Examples and the vignette download from data.gov.au, so examples are
  wrapped in `\donttest{}` and the vignette code is not evaluated.
  Downloads are cached under `tools::R_user_dir("ausbudget", "cache")`;
  tests redirect the cache to a temporary directory.
* Tests that need the network skip on CRAN and when data.gov.au is
  unreachable.
