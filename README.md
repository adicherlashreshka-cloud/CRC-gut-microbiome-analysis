# Colorectal Cancer-Associated Gut Microbiome

## Dataset
ENA Project: PRJEB91658
Sequencing Run: ERR15198503
Sequencing Type: Paired-end

## Bioinformatics Workflow
1. FastQC - Raw read quality assessment
2. fastp - Read trimming and filtering
3. MultiQC - Quality comparison
4. Bowtie2 and SAMtools - Human DNA removal
5. MEGAHIT - Metagenomic assembly
6. Bowtie2 - Contig mapping
7. MetaBAT2 - Genome binning
8. CheckM2 - MAG quality assessment
9. Prokka - Functional annotation
10. DefenseFinder - Defence system prediction
11. R - Data visualisation

## Key Results
- Assembled contigs: 118676
- Assembly N50: 1569 bp
- Read mapping rate: 86.42%
- Recovered genome bins: 30
- Selected MAGs: 15
- Predicted coding sequences: 30181
- Predicted defence systems: 83
- Completed visualisations: 4

## Challenges and Limitations
- Limited laptop RAM prevented metaSPAdes completion.
- MEGAHIT was used as an alternative assembler.
- CheckM2 compatibility warning was resolved.
- Quality predictions remained unchanged after correction.
- GTDB-Tk classification completed using Galaxy Europe.
- Single-sample analysis cannot establish cancer-specific associations.

