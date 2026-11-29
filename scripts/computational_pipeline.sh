#!/bin/bash

# Project: ERR15198503
# Recorded workflow for reproducibility.
# Do not execute over existing results.

cd ~/CRC_ERR15198503

# 1. Raw read quality control
conda activate crc_microbiome

fastqc raw_fastq/ERR15198503_1.fastq.gz \
raw_fastq/ERR15198503_2.fastq.gz \
--outdir qc/fastqc/ --threads 2

# 2. Read trimming
fastp \
-i raw_fastq/ERR15198503_1.fastq.gz \
-I raw_fastq/ERR15198503_2.fastq.gz \
-o results/fastp/ERR15198503_1_trimmed.fastq.gz \
-O results/fastp/ERR15198503_2_trimmed.fastq.gz \
--trim_poly_g --detect_adapter_for_pe \
--qualified_quality_phred 20 \
--length_required 50 --thread 4 \
--html results/fastp/ERR15198503_fastp.html \
--json results/fastp/ERR15198503_fastp.json

# 3. Post-trimming quality control
fastqc results/fastp/ERR15198503_1_trimmed.fastq.gz \
results/fastp/ERR15198503_2_trimmed.fastq.gz \
--outdir qc/fastqc_trimmed/ --threads 2

multiqc qc/fastqc qc/fastqc_trimmed \
--dirs --dirs-depth 1 \
--outdir qc/multiqc \
--filename ERR15198503_comparison.html --force

# 4. Human DNA removal
set -o pipefail

bowtie2 -x reference/human/GRCh38_noalt_as \
-1 results/fastp/ERR15198503_1_trimmed.fastq.gz \
-2 results/fastp/ERR15198503_2_trimmed.fastq.gz \
--very-sensitive -p 2 \
2> logs/ERR15198503_bowtie2.log | \
samtools view -b -f 12 -F 2304 \
-o results/host_removal/ERR15198503_unmapped.bam -

samtools collate -u -O \
results/host_removal/ERR15198503_unmapped.bam | \
samtools fastq -@ 2 \
-1 results/host_removal/ERR15198503_1_nonhost.fastq.gz \
-2 results/host_removal/ERR15198503_2_nonhost.fastq.gz \
-0 /dev/null -s /dev/null -n -

# 5. Metagenomic assembly
# MEGAHIT replaced metaSPAdes due to RAM limitations.

conda activate crc_megahit

mkdir -p ~/CRC_ERR15198503/megahit_tmp

A=/mnt/d/Bioinformatics_Assignment/assembly/ERR15198503_megahit_v2

megahit \
-1 results/host_removal/ERR15198503_1_nonhost.fastq.gz \
-2 results/host_removal/ERR15198503_2_nonhost.fastq.gz \
-o "$A" \
--tmp-dir ~/CRC_ERR15198503/megahit_tmp \
-t 2 -m 0.6

# 6. Contig indexing and read mapping
conda activate crc_binning

bowtie2-build --threads 2 \
"$A/final.contigs.fa" "$A/contigs_index"

bowtie2 -x "$A/contigs_index" \
-1 results/host_removal/ERR15198503_1_nonhost.fastq.gz \
-2 results/host_removal/ERR15198503_2_nonhost.fastq.gz \
-p 2 \
2> logs/ERR15198503_contig_mapping.log | \
samtools sort -@ 1 -m 256M \
-o results/coverage/ERR15198503_sorted.bam -

samtools index results/coverage/ERR15198503_sorted.bam

# 7. Coverage calculation
jgi_summarize_bam_contig_depths \
--outputDepth results/coverage/ERR15198503_depth.txt \
results/coverage/ERR15198503_sorted.bam

# 8. Genome binning
metabat2 \
-i "$A/final.contigs.fa" \
-a results/coverage/ERR15198503_depth.txt \
-o results/metabat2/bin \
-t 2 --seed 42

# 9. MAG quality assessment
conda activate crc_checkm2

checkm2 predict \
--input results/metabat2 \
--output-directory results/checkm2/ERR15198503 \
--extension fa --threads 2 \
--database_path /mnt/d/Bioinformatics_Assignment/databases/checkm2/CheckM2_database/uniref100.KO.1.dmnd

# 10. MAG selection
mkdir -p results/selected_mags

awk -F '\t' 'NR>1 && $2>=50 && $3<10 {print $1}' \
results/checkm2/ERR15198503/quality_report.tsv |
while read -r bin; do
cp "results/metabat2/${bin}.fa" results/selected_mags/
done

# 11. Functional annotation
conda activate crc_prokka

for file in results/selected_mags/*.fa; do
bin=$(basename "$file" .fa)
prokka --outdir "results/annotation/$bin" \
--prefix "$bin" --cpus 2 --metagenome "$file"
done

# 12. Defence system analysis
conda activate crc_defensefinder

for file in results/selected_mags/*.fa; do
bin=$(basename "$file" .fa)
defense-finder run "$file" \
--out-dir "results/defensefinder/$bin" \
--workers 2 --db-type gembase
done

# 13. R visualisations
conda activate crc_r

Rscript scripts/01_qc_visualisation.R
Rscript scripts/02_MAG_quality.R
Rscript scripts/03_defence_visualisation.R
Rscript scripts/04_annotation_visualisation.R
Rscript scripts/05_combined_results.R

# 14. GTDB-Tk taxonomy: Completed using Galaxy Europe (reference release 232.0)


# 15. Archaeal reannotation of bin.22
# Completed using Prokka --kingdom Archaea
# Original bacterial annotation retained separately.

# 16. Final taxonomy integration
Rscript scripts/06_taxonomy_integration.R
