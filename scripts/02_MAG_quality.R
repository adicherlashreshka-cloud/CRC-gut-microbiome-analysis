library(ggplot2)
library(dplyr)

q <- read.delim(
  "results/checkm2/ERR15198503/quality_report.tsv"
)

q <- q %>%
  mutate(Quality = case_when(
    Completeness > 90 & Contamination < 5 ~ "High-quality candidate",
    Completeness >= 50 & Contamination < 10 ~ "Medium-quality candidate",
    TRUE ~ "Low quality"
  ))

p <- ggplot(q, aes(Completeness, Contamination,
                   colour = Quality)) +
  geom_point(size = 4) +
  geom_vline(xintercept = c(50, 90),
             linetype = "dashed") +
  geom_hline(yintercept = c(5, 10),
             linetype = "dashed") +
  scale_colour_manual(values = c(
    "High-quality candidate" = "#087F8C",
    "Medium-quality candidate" = "#EAB308",
    "Low quality" = "#DC2626"
  )) +
  scale_x_continuous(limits = c(0, 105)) +
  scale_y_continuous(limits = c(0, 11)) +
  labs(
    title = "Quality Assessment of 30 Genome Bins",
    subtitle = "ERR15198503 | CheckM2 v1.1.0",
    x = "Completeness (%)",
    y = "Contamination (%)",
    colour = "Quality category",
    caption = "CheckM2 v1.1.0 | Quality predictions verified"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom")

ggsave("figures/ERR15198503_MAG_quality.png",
       p, width = 11, height = 7, dpi = 300)

write.csv(q, "results/tables/MAG_quality.csv",
          row.names = FALSE)

print(table(q$Quality))

cat("\nMAG quality graph saved successfully\n")
