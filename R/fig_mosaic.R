# Figure: packages with a ggplot2 dependency, by category and location (figures/mosaic-1.png).
#
# Run from the repo root:  Rscript R/fig_mosaic.R
# Writes figures/mosaic-1.png and prints the counts used in the text.
#
# Package classification: R/classify_packages.R
# Also reads
#   generated-data/category2_sample_judged.csv      reviewed random sample of 200 packages
#       that call ggplot() (A = designed for users' own data, B = users' data in a
#       fixed format, C = the package's own results)

library(ggplot2)

source("R/classify_packages.R")

# ---- Counts -------------------------------------------------------------------
pkgs$location <- factor(pkgs$location, levels = c("gallery", "gg", "other"))
pkgs$category <- factor(pkgs$category, levels = cats)
n <- unclass(table(pkgs$location, pkgs$category))
print(addmargins(n))

# ---- Shares along the extend/use continuum within complete plots ---------------
# p1: share designed for users' own data; p2: cumulative share incl. fixed formats
cp <- subset(pkgs, category == "complete plots" & location != "other")
p1_self <- tapply(cp$continuum == "extend", droplevels(cp$location), mean)
p2_self <- tapply(cp$continuum %in% c("extend", "middle"), droplevels(cp$location), mean)
sample200 <- read.csv("generated-data/category2_sample_judged.csv")
calls_ggplot <- sum(unc$category == "2")              # the sample was drawn from these
share_sampled <- calls_ggplot / n["other", "complete plots"]
p1_other <- mean(sample200$judgment == "A") * share_sampled
p2_other <- mean(sample200$judgment %in% c("A", "B")) * share_sampled
p1 <- c(p1_self, other = p1_other)
p2 <- c(p2_self, other = p2_other)

# ---- Plot ---------------------------------------------------------------------
tot <- rowSums(n)
gap <- 25
xmin <- c(0, cumsum(tot + gap))[1:3]
d <- expand.grid(loc = 1:3, cat = seq_along(cats))
d <- d[order(d$loc, d$cat), ]
d$n <- n[cbind(d$loc, d$cat)]
d$xmin <- xmin[d$loc]
d$xmax <- d$xmin + tot[d$loc]
d$p <- d$n / tot[d$loc]
d$ymax <- ave(d$p, d$loc, FUN = cumsum)
d$ymin <- d$ymax - d$p
d$cat <- factor(cats[d$cat], levels = cats)
fmt <- function(x) formatC(x, big.mark = ",", format = "d")

label <- c("In-grammar extensions", "Beyond the core grammar", "Complete plots",
           "ggplot2 only mentioned in documentation or similar", "Not yet classified")
pal <- setNames(c("#FDC301", "#2a78d6", "white", "#e9e9e5", "#f5f5f2"), cats)

grad <- function(k, m = 150) {
  b <- d[d$loc == k & d$cat == "complete plots", ]
  y <- seq(b$ymin, b$ymax, length.out = m + 1)
  q <- ((head(y, -1) + tail(y, -1)) / 2 - b$ymin) / (b$ymax - b$ymin)
  data.frame(xmin = b$xmin, xmax = b$xmax, ymin = head(y, -1), ymax = tail(y, -1),
             a = approx(c(0, p1[k], p2[k], 1), c(1, 0.75, 0.45, 0.12), xout = q)$y)
}
gr <- do.call(rbind, lapply(1:3, grad))
cb <- d[d$loc == 3 & d$cat == "complete plots", ]
xa <- xmin[3] + tot[3] - 150

big <- d[d$loc == 3 & d$p > 0.03, ]
big$lab <- paste0(label[as.integer(big$cat)], "\n", fmt(big$n))
# centre the labels, but keep the top one clear of the callouts on the left
big$x <- ifelse(big$cat == "documentation or similar",
                big$xmin + 0.62 * (big$xmax - big$xmin), (big$xmin + big$xmax) / 2)
gal <- d[d$loc == 1 & d$n > 0 & d$cat %in% cats[1:3], ]
gg <- d[d$loc == 2, ]
mid <- function(k) with(gg[gg$cat == cats[k], ], (ymin + ymax) / 2)
co <- data.frame(y = c(mid(3), mid(2), mid(1)),
                 txt = c(paste("Complete plots ", n["gg", "complete plots"]),
                         paste0("Beyond the core grammar  ", n["gg", "beyond the core grammar"],
                                "\n(not searched among other CRAN packages)"),
                         paste("In-grammar extensions ", n["gg", "in grammar"])))
co$x0 <- xmin[2] + tot[2] + 4
co$x1 <- xmin[3] + 70
xl <- data.frame(x = c(xmin[1], xmin[2] + tot[2], xmin[3] + tot[3]),
                 y = c(-0.075, -0.035, -0.035), hj = c(0, 0, 1),
                 lbl = sprintf("%s (%s)", c("Gallery", "\"gg\" name, not in gallery",
                                            "Other CRAN packages"), fmt(tot)))

p <- ggplot(d[d$n > 0, ]) +
  geom_rect(aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = cat),
            colour = "white", linewidth = 0.3) +
  geom_rect(data = gr, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, alpha = a),
            fill = "#1baf7a", colour = NA) +
  scale_alpha_identity() +
  annotate("segment", x = xa, xend = xa, y = cb$ymin + 0.015, yend = cb$ymax - 0.015,
           arrow = arrow(ends = "both", length = unit(1.5, "mm"), type = "closed"),
           colour = "#1d1d1b", linewidth = 0.3) +
  annotate("text", x = xa - 120, y = c(cb$ymin + 0.03, cb$ymax - 0.03),
           label = c("extend ggplot2", "use ggplot2"), hjust = 1, size = 3, colour = "#1d1d1b") +
  geom_text(data = big, aes(x, (ymin + ymax) / 2, label = lab),
            colour = "#1d1d1b", size = 3.3, lineheight = 0.9) +
  geom_text(data = gal, aes(xmin - 20, (ymin + ymax) / 2, label = n),
            hjust = 1, colour = "#1d1d1b", size = 3) +
  geom_segment(data = co, aes(x = x0, xend = x1, y = y, yend = y),
               colour = "#1d1d1b", linewidth = 0.3) +
  geom_label(data = co, aes(x = x1, y = y, label = txt), hjust = 0, size = 3,
             lineheight = 0.9, colour = "#1d1d1b", fill = "white", label.size = 0,
             label.r = unit(2, "pt"), label.padding = unit(3, "pt")) +
  annotate("segment", x = xmin[1:2] + tot[1:2] / 2, xend = xmin[1:2] + tot[1:2] / 2,
           y = 0, yend = c(-0.06, -0.02), colour = "#888888", linewidth = 0.3) +
  geom_text(data = xl, aes(x, y, label = lbl, hjust = hj), colour = "#555555", size = 3.1) +
  scale_fill_manual(values = pal, guide = "none") +
  coord_cartesian(ylim = c(0, 1), clip = "off") +
  scale_x_continuous(breaks = NULL, expand = c(0.005, 0)) +
  scale_y_continuous(breaks = NULL, expand = c(0, 0)) +
  labs(x = NULL, y = NULL) +
  theme_minimal(base_size = 10) +
  theme(panel.grid = element_blank(), plot.margin = margin(5, 10, 35, 25))

ggsave("figures/mosaic-1.png", p, width = 6, height = 6, dpi = 300, bg = "white")

