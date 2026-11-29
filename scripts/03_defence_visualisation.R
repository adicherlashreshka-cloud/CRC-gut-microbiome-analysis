library(ggplot2)
library(dplyr)

files <- list.files(
  "results/defensefinder",
  pattern = "systems.tsv$",
  recursive = TRUE,
  full.names = TRUE
)

systems <- bind_rows(lapply(files, function(f) {
  x <- read.delim(f, colClasses = "character")
  x$MAG <- rep(basename(dirname(f)), nrow(x))
  x
}))

systems <- systems %>%
  distinct(MAG, sys_id, .keep_all = TRUE)

counts <- data.frame(
  MAG = basename(dirname(files))
) %>%
  left_join(count(systems, MAG, name = "Systems"),
            by = "MAG")

counts$Systems[is.na(counts$Systems)] <- 0

p <- ggplot(counts,
            aes(reorder(MAG, Systems), Systems)) +
  geom_col(fill = "#087F8C", width = 0.7) +
  geom_text(aes(label = Systems), hjust = -0.3) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Predicted Microbial Defence Systems",
    subtitle = "ERR15198503 | DefenseFinder v3.0.0",
    x = "Genome bin",
    y = "Number of predicted systems"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/ERR15198503_defence_systems.png",
       p, width = 10, height = 7, dpi = 300)

write.csv(systems,
          "results/tables/Defence_systems.csv",
          row.names = FALSE)

write.csv(counts,
          "results/tables/Defence_counts.csv",
          row.names = FALSE)

print(counts)
cat("Total predicted systems:", nrow(systems), "\n")
cat("Unique defence types:", n_distinct(systems$type), "\n")
