library(ggplot2)
library(tidyr)

qc <- data.frame(
  Metric = c("Q20", "Q30"),
  Before = c(98.7875, 96.4596),
  After = c(99.2356, 97.2896)
)

qc_long <- pivot_longer(
  qc, cols = c(Before, After),
  names_to = "Stage",
  values_to = "Percentage"
)

p <- ggplot(qc_long,
            aes(Metric, Percentage, fill = Stage)) +
  geom_col(position = "dodge", width = 0.65) +
  geom_text(
    aes(label = sprintf("%.2f%%", Percentage)),
    position = position_dodge(0.65),
    vjust = -0.5
  ) +
  scale_fill_manual(values = c(
    Before = "#94A3B8",
    After = "#087F8C"
  )) +
  scale_y_continuous(limits = c(0, 105)) +
  labs(
    title = "Sequencing Quality Before and After Trimming",
    subtitle = "ERR15198503 | fastp v1.4.0",
    x = NULL,
    y = "Percentage (%)"
  ) +
  theme_minimal(base_size = 13)

ggsave("figures/ERR15198503_QC_quality.png",
       p, width = 9, height = 6, dpi = 300)

write.csv(qc, "results/tables/QC_quality.csv",
          row.names = FALSE)

cat("QC graph and table saved successfully\n")
