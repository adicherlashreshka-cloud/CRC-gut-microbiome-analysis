library(dplyr)

files <- list.files("results/gtdbtk",
                    pattern = "\\.tsv$",
                    full.names = TRUE)

taxonomy <- bind_rows(lapply(files, function(f) {
  read.delim(f, check.names = FALSE)
}))

taxonomy <- taxonomy %>%
  transmute(
    MAG = sub("\\.fa$", "", user_genome),
    Taxonomy = classification,
    Species = sub(".*;s__", "", classification),
    ANI = closest_genome_ani,
    Alignment_Fraction = closest_genome_af,
    Classification_Method = classification_method,
    Taxonomy_Warnings = warnings
  )

results <- read.csv(
  "results/tables/ERR15198503_final_results.csv"
)

stopifnot(
  nrow(results) == 15,
  nrow(taxonomy) == 15,
  !anyDuplicated(taxonomy$MAG),
  setequal(results$MAG, taxonomy$MAG)
)

final <- left_join(results, taxonomy, by = "MAG")

write.csv(final,
  "results/tables/ERR15198503_integrated_results.csv",
  row.names = FALSE
)

print(final[, c("MAG", "Species", "Completeness",
                "Contamination", "ANI", "CDS", "Systems")])

cat("\nTotal MAGs:", nrow(final))
cat("\nTotal columns:", ncol(final))
cat("\nTaxonomy integration completed successfully\n")
