# Print an ausbudget table

Prints a short provenance header (title, source, licence, retrieval time
and size), then the data frame.

## Usage

``` r
# S3 method for class 'ab_tbl'
print(x, n = 10L, ...)
```

## Arguments

- x:

  An `ab_tbl` data frame returned by an ausbudget function.

- n:

  Maximum number of rows to print. Default 10.

- ...:

  Passed to [`print()`](https://rdrr.io/r/base/print.html).

## Value

Invisibly returns `x`.

## See also

Other cache:
[`ab_cache_info()`](https://charlescoverdale.github.io/ausbudget/reference/ab_cache_info.md),
[`ab_clear_cache()`](https://charlescoverdale.github.io/ausbudget/reference/ab_clear_cache.md)

## Examples

``` r
x <- data.frame(year = c("2024-25", "2025-26"), value = c(-1.0, -1.5))
class(x) <- c("ab_tbl", class(x))
attr(x, "ab_title") <- "Example"
print(x)
#> # ausbudget: Example
#> # Rows: 2  Columns: 2
#>      year value
#> 1 2024-25  -1.0
#> 2 2025-26  -1.5
```
