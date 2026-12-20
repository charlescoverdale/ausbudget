# Inspect the ausbudget cache

Inspect the ausbudget cache

## Usage

``` r
ab_cache_info()
```

## Value

A list with `dir`, `n_files`, `size_bytes`, `size_human` and `files` (a
data frame of file names, sizes and modification times, largest first).

## See also

Other cache:
[`ab_clear_cache()`](https://charlescoverdale.github.io/ausbudget/reference/ab_clear_cache.md),
[`print.ab_tbl()`](https://charlescoverdale.github.io/ausbudget/reference/print.ab_tbl.md)

## Examples

``` r
op <- options(ausbudget.cache_dir = tempfile("ausbudget_"))
ab_cache_info()
#> $dir
#> [1] "/tmp/Rtmp1Dr8G1/ausbudget_193d164a521a"
#> 
#> $n_files
#> [1] 0
#> 
#> $size_bytes
#> [1] 0
#> 
#> $size_human
#> [1] "0.0 B"
#> 
#> $files
#> [1] name       size_bytes modified  
#> <0 rows> (or 0-length row.names)
#> 
options(op)
```
