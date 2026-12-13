# Writes packages.csv and components.csv in data-for-users/ (see data-for-users/README.md).
# pre2016_components.csv is written by R/fig_pre2016.R.

library(tidyverse)

source("R/classify_packages.R")   # pkgs: package, location, category, continuum

packages <- pkgs |>
  left_join(in_out_grammar, by = "package") |>
  left_join(gallery |> filter(!on_cran) |> select(package, gallery_dep_type = dep_type),
            by = "package") |>
  mutate(on_cran = package %in% in_out_grammar$package,
         dep_type = coalesce(dep_type, gallery_dep_type)) |>
  select(package, location, on_cran, dep_type, first_release, category, continuum) |>
  arrange(package)

components <- bind_rows(
  in_grammar_cran |> select(package, fname, component, pkg_first_release = first_release) |>
    mutate(source = "CRAN"),
  in_grammar_gal_only |> select(package, fname, component) |> mutate(source = "GitHub")
) |>
  arrange(package, component, fname)

dir.create("data-for-users", showWarnings = FALSE)
write_csv(packages, "data-for-users/packages.csv", na = "")
write_csv(components, "data-for-users/components.csv", na = "")
