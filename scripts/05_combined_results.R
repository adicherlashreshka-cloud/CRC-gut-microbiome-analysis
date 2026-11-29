library(dplyr)

quality <- read.delim(
  "results/tables/CheckM2_original_quality.tsv"
)

annotation <- read.csv(
  "results/tables/Annotation_summary.csv"
)

defence <- read.csv(
  "results/tables/Defence_counts.csv"
)

final <- quality %>%
  rename(MAG = Name) %>%
  filter(Completeness >= 50, Contamination < 10) %>%
  left_join(annotation, by = "MAG") %>%
  left_join(defence, by = "MAG") %>%
  arrange(desc(Completeness))

stopifnot(nrow(final) == 15)

write.csv(
  final,
  "results/tables/ERR15198503_final_results.csv",
  row.names = FALSE
)

print(final)
cat("\nFinal results table saved successfully\n")
