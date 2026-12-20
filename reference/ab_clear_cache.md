# Clear the ausbudget cache

Deletes every downloaded file. The next call to a data function
downloads again. The cache lives in
`tools::R_user_dir("ausbudget", "cache")` unless the
`ausbudget.cache_dir` option points elsewhere.

## Usage

``` r
ab_clear_cache()
```

## Value

Invisibly returns `NULL`.

## See also

Other cache:
[`ab_cache_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_cache_info.md),
[`print.ab_tbl()`](https://charlescoverdale.github.io/ausbudget/reference/print.ab_tbl.md)

## Examples

``` r
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
ab_clear_cache()
#> Removed 0 cached files from /tmp/Rtmp1Dr8G1/ausbudget_193d3a3f7ea5.
options(op)
```
