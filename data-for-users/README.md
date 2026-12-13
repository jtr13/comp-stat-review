# Data for users

Plain CSV versions of the data used in the article, for use without R or the analysis scripts. All data reflect CRAN as of January 25, 2026 and the [ggplot2 extensions gallery](https://exts.ggplot2.tidyverse.org/gallery/) at the time of the analysis. Empty cells are missing values.

`packages.csv` and `components.csv` are made by `R/make_user_data.R`; `pre2016_components.csv` by `R/fig_pre2016.R`.

## packages.csv

One row per package: every CRAN package that depends on, imports, or suggests ggplot2, plus gallery packages not on CRAN (6,115 packages). These are the packages in the mosaic plot.

| Column | Description |
|---|---|
| `package` | Package name |
| `location` | `gallery` (listed in the extensions gallery), `gg` (name starts with "gg", not in the gallery), or `other` |
| `on_cran` | Whether the package was on CRAN |
| `dep_type` | How the package uses ggplot2: `depends`, `imports`, or `suggests` (from DESCRIPTION; from GitHub for packages not on CRAN) |
| `first_release` | Date of first release on CRAN (empty for packages not on CRAN) |
| `category` | `in grammar`, `beyond the core grammar`, `complete plots`, or `documentation or similar` (see the article for definitions). `beyond the core grammar` was assigned only to gallery and "gg" packages |
| `continuum` | For gallery and "gg" packages classified as complete plots: `extend` (general-purpose plots of users' own data), `middle` (users' data in a fixed format), or `use` (plots of the package's own results). Empty otherwise |

## components.csv

One row per exported grammatical component: functions whose names start with `geom_`, `stat_`, `position_`, `coord_`, `facet_`, `scale_`, or `theme_` and are exported in the package's NAMESPACE (5,269 functions in 571 packages, including ggplot2 itself).

| Column | Description |
|---|---|
| `package` | Package name |
| `fname` | Function name |
| `component` | Component type: `geom`, `stat`, `position`, `coord`, `facet`, `scale`, or `theme` |
| `pkg_first_release` | Date of the package's first release on CRAN (empty for packages not on CRAN) |
| `source` | Where the NAMESPACE was read: `CRAN` or `GitHub` (gallery packages not on CRAN) |

## pre2016_components.csv

One row per component that appeared before 2016, in packages first released on CRAN before 2016 and in gallery packages not on CRAN (the data behind the pre-2016 figure).

| Column | Description |
|---|---|
| `package` | Package name |
| `fname` | Function name |
| `component` | Component type, as above |
| `first_appearance` | Earliest of: first export in the package's NAMESPACE on CRAN or GitHub, first GitHub commit that defines it, and first CRAN release that mentions it in `R/` |
