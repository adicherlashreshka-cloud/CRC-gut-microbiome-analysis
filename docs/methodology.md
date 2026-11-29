# Detailed Methodology

## 1. Dataset acquisition
Paired-end sequencing run ERR15198503 was obtained
from ENA project PRJEB91658.
Both FASTQ files were downloaded and checked
for gzip integrity.

## 2. Quality assessment
FastQC v0.13.0 assessed raw sequencing quality.
The dataset contained 5,715,839 read pairs,
with a raw read length of 150 bp.

## 3. Read preprocessing
fastp v1.4.0 performed adapter trimming,
poly-G trimming and quality filtering.
The minimum read length was 50 bp and the
qualified quality threshold was Q20.
A total of 5,563,597 read pairs were retained.

## 4. Quality comparison
FastQC was repeated on trimmed reads.
MultiQC v1.35 combined raw and trimmed reports.
Q30 improved from 96.46% to 97.29%.

## 5. Host DNA removal
Bowtie2 v2.5.5 aligned trimmed reads against
the GRCh38 human reference.
SAMtools retained pairs with both mates unmapped.
A total of 5,560,284 read pairs were retained.

## 6. Metagenomic assembly
metaSPAdes v4.3.0 failed due to memory limitations.
MEGAHIT v1.2.9 was used as an alternative.
Assembly generated 118,676 contigs, with a total
length of 127,591,758 bp and N50 of 1,569 bp.

## 7. Contig mapping and coverage
Non-host reads were aligned against assembled
contigs using Bowtie2.
SAMtools sorted and indexed the BAM file.
The overall alignment rate was 86.42%.
Contig coverage was calculated using
jgi_summarize_bam_contig_depths.

## 8. Genome binning
MetaBAT2 v2.18 used contig composition and
coverage information to recover 30 genome bins.
A minimum contig length of 2500 bp was used.

## 9. MAG quality assessment
CheckM2 v1.1.0 estimated completeness and
contamination for all 30 genome bins.
A scikit-learn compatibility warning was resolved
by installing version 1.6.1.
Repeated predictions were unchanged.

Fifteen MAGs were selected using completeness
of at least 50% and contamination below 10%.
Six were high-completeness candidates and
nine were medium-quality candidates.

## 10. Functional annotation
Prokka v1.15.6 annotated the 15 selected MAGs
using metagenome mode.
A total of 30,181 coding sequences were predicted.
Following taxonomy classification, bin.22 was reannotated
using the Prokka Archaea setting.

## 11. Defence system identification
DefenseFinder v3.0.0 with models v3.1.0
analysed the 15 selected MAGs.
After removing duplicate system identifiers,
83 predicted defence systems were identified
across 12 MAGs.

## 12. Data visualisation
R v4.5.3 and ggplot2 generated four graphs:
- Sequencing quality comparison
- MAG quality assessment
- Functional annotation
- Defence system distribution

## 13. Taxonomic classification
GTDB-Tk classification completed using Galaxy Europe.

## 14. Limitations
- Both FASTQ files passed official ENA MD5 verification.
- MEGAHIT replaced the planned metaSPAdes assembler.
- Formal high-quality MAG classification requires
  additional rRNA and tRNA assessment.
- Predicted defence systems require biological
  validation.
- A single sample cannot establish associations
  specific to colorectal cancer.

## Final taxonomy findings
GTDB-Tk reference release 232.0 classified 14 bacterial MAGs and one archaeal MAG. All 15 received species-level labels. ANI ranged from 96.49 to 99.64%.
Formal MIMAG high-quality status was not established after rRNA and tRNA assessment. MAG counts do not represent microbial abundance.
