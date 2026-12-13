# Classifies the packages with a ggplot2 dependency (plus gallery packages not on CRAN)
# by location and category. Creates `pkgs` (package, location, category, continuum).
# Used by R/fig_mosaic.R and R/make_user_data.R.
#
# Inputs
#   data/cran_objects.RData   in_out_grammar (CRAN dependencies), in_grammar_cran (prefix search)
#   data/gal_objects.RData    gallery, in_grammar_gal_only
#   generated-data/self_identified_classified.csv   reviewed classification of the
#       self-identified packages (gallery or "gg" name) not found by the prefix search
#   generated-data/main_contribution_selfid.csv     main contribution of the self-identified
#       packages found by the prefix search (a package is counted only once)
#   generated-data/unclassified_all_classified.csv  automated classification of the
#       remaining packages (R/unclassified/)

load("data/cran_objects.RData")
load("data/gal_objects.RData")

cats <- c("in grammar", "beyond the core grammar", "complete plots",
          "documentation or similar", "not yet classified")

# ---- Population and location ------------------------------------------------
deps <- in_out_grammar$package[!is.na(in_out_grammar$dep_type)]
pkgs <- data.frame(package = unique(c(deps, gallery$package[!gallery$on_cran])))
pkgs$location <- ifelse(pkgs$package %in% gallery$package, "gallery",
                 ifelse(grepl("^[Gg][Gg]", pkgs$package), "gg", "other"))
pkgs$category <- NA_character_
pkgs$continuum <- NA_character_

# ---- Step 1: in-grammar extensions found by the prefix search ----------------
search_ig <- pkgs$package %in% c(in_grammar_cran$package, in_grammar_gal_only$package)
pkgs$category[search_ig] <- "in grammar"

# ---- Step 2: self-identified packages, reviewed ------------------------------
self <- read.csv("generated-data/self_identified_classified.csv")
i <- match(pkgs$package, self$package)
todo <- is.na(pkgs$category) & pkgs$location != "other"
pkgs$category[todo] <- self$category[i[todo]]
pkgs$continuum[todo] <- self$continuum[i[todo]]
pkgs$category[todo & is.na(i)] <- "not yet classified"

# Self-identified packages found by the prefix search: classify by main contribution
mc <- read.csv("generated-data/main_contribution_selfid.csv")
i <- match(pkgs$package, mc$package)
moved <- !is.na(i) & pkgs$category == "in grammar" & mc$main_contribution[i] != "in grammar"
pkgs$category[moved] <- mc$main_contribution[i[moved]]
pkgs$continuum[moved] <- "extend"   # general-purpose plots of users' own data

# ---- Step 3: remaining packages, classified automatically --------------------
unc <- read.csv("generated-data/unclassified_all_classified.csv")
seven <- "^(geom|stat|position|coord|facet|scale|theme)_"
step3 <- function(category, components) {
  if (category %in% c("1", "2")) return("complete plots")
  "documentation or similar"                                        # categories 3 and 4
}
unc$mosaic <- mapply(step3, unc$category, ifelse(is.na(unc$components), "", unc$components))
i <- match(pkgs$package, unc$package)
todo <- is.na(pkgs$category) & pkgs$location == "other"
pkgs$category[todo] <- unc$mosaic[i[todo]]
pkgs$category[is.na(pkgs$category)] <- "not yet classified"
