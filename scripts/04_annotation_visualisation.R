library(ggplot2)

files <- list.files(
  "results/annotation",
  pattern = "^bin\\.[0-9]+\\.txt$",
  recursive = TRUE,
  full.names = TRUE
)

stopifnot(length(files) == 15)

annotation <- do.call(rbind, lapply(files, function(f) {
  x <- readLines(f)
  cds <- grep("^CDS:", x, value = TRUE)
  stopifnot(length(cds) == 1)
  data.frame(
    MAG = basename(dirname(f)),
    CDS = as.numeric(trimws(sub("^CDS:", "", cds)))
  )
}))

p <- ggplot(annotation, aes(reorder(MAG, CDS), CDS)) +
  geom_col(fill = "#087F8C", width = 0.7) +
  geom_text(aes(label = CDS), hjust = -0.2) +
  coord_flip() +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Functional Genome Annotation",
    subtitle = "ERR15198503 | Prokka v1.15.6",
    x = "Genome bin",
    y = "Predicted coding sequences"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/ERR15198503_annotation.png",
       p, width = 10, height = 7, dpi = 300)

write.csv(annotation,
          "results/tables/Annotation_summary.csv",
          row.names = FALSE)

print(annotation)
cat("Total CDS:", sum(annotation$CDS), "\n")
cat("Annotation graph saved successfully\n")
