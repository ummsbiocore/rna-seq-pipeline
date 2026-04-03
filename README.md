 [![DOI:10.1101/689539](https://zenodo.org/badge/DOI/10.1101/689539.svg)](https://doi.org/10.1101/689539)
RNA-seq pipeline includes Quality Control, rRNA filtering, Genome Alignment using HISAT2, and STAR, and estimating gene and isoform expression levels by RSEM, featureCounts and Salmon. 
Alternatively, Kallisto or Salmon could be used for quantifying abundances of transcripts based on pseudoalignments, without the need for alignment.

## Table of Contents
- [Features](#features)
- [DE module](#de-module)
- [DE module inputs](#de-module-inputs)
- [Adding Sequences To Reference Genome](#adding-sequences-to-reference-genome)
- [Example Inputs for UMI Extract](#example-inputs-for-umi-extract)
- [Example Datasets](#example-datasets)

## Features:
  1. For Quality Control, we use FastQC to create qc outputs. There are optional read quality filtering (trimmomatic), read quality trimming (trimmomatic), adapter removal (cutadapt) processes available.
  2. Bowtie2/Bowtie/STAR is used to count or filter out common RNAs (eg. rRNA, miRNA, tRNA, piRNA etc.). 
  3. RSEM is used to align RNA-Seq reads to a reference transcripts and estimates gene and isoform expression levels. Alternatively, Kallisto or Salmon used for quantifying abundances of transcripts based on pseudoalignments.
  4. HISAT2 and STAR are used to align RNA-Seq reads to a genome. Optionally, counting reads to genomic features such as genes, and isoforms could be done by featureCounts or Salmon.
  5. Genome-wide Bam analysis is done by RseQC, Picard.
  6. Optionally you can create Integrative Genomics Viewer (IGV)  and Genome Browser Files (TDF and Bigwig, respectively)
  7. Optionally you can enter bam files to start analysis.

## DE module: 
Performs differential expression analysis using DESeq2 software (see the [<span style="color:blue">documentation</span>](https://bioconductor.org/packages/release/bioc/vignettes/DESeq2/inst/doc/DESeq2.html),  the [<span style="color:blue">code</span>](https://bioconductor.org/packages/release/bioc/html/DESeq2.html), and the [<span style="color:blue">paper</span>](https://doi.org/10.1186/s13059-014-0550-8)) or Limma Voom software (see the [<span style="color:blue">documentation</span>](https://bioconductor.org/packages/release/bioc/html/limma.html) and the [<span style="color:blue">paper</span>](https://genomebiology.biomedcentral.com/articles/10.1186/gb-2014-15-2-r29)) . 

**Replicates are required** for differential expression analysis. At least 3 for each condition is recommended. See [<span style="color:blue">Schurch et.al.</span>](https://dx.doi.org/10.1261%2Frna.053959.115) for more information on how many replicates are necessary.
<br>


### **DE module inputs**: 
The minimum input requirements are:

1) A "counts" file which contains gene or transcript counts. **Requirements:**
  *  Tab separated (TSV) with a header containing sample names.
  *  The first column must contain features (genes or transcripts).
  *  No hyphens/dashes/spaces are allowed in column names.
  *  Values in the first column (features) must be unique.

2)  A "groups" file which contains sample information. **Requirements:** 
  * Tab separated (TSV) with a header
  * **sample_name** and **group** columns are required.
  * For the sample_name column, please use the names entered while creating a collection.
  * Each sample_name must appear as a column in the header from the counts file.
  * No hyphens/dashes/spaces are allowed in column names.
  * No hyphens/dashes/spaces are allowed in the group column.
  * Additional columns can be included which contain metadata about each sample

3) A "comparison" file which specifies which groups to compare in DE analysis. **Requirements**:  
  * Tab separated (TSV) with a header
  * column names are exactly:
  
   | **controls** | **treats** | **names** | 
	 
  * No hyphens/dashes/spaces are allowed in either the column names or the values.
  * The values in treats and controls columns must exist in the group column from the groups file.
  * The names column will control the prefix of output files.
  * An optional fourth column is allowed called **grouping_column**. This will override the column from the group file that is used for comparisons. This value will also override the design formula such that it becomes "~*grouping_column*". More complicated design formulas are not supported when using the optional fourth column.
  
4) Experimental design formula in R formula notation.
  * This is used in building the statistical model for DE analysis.
  * By default this is set to "~group" which means we are interested in comparing    
    different groups, as listed in the group file. 
  * For most users the default value would be enough and should not be changed.
  * Advanced users can change the default value to other formulae using the column names from the groups file.

Batch removal from PCA and Heatmap plots: Batches are handled internally for differential gene expression by
DESeq using an appropriate design formula (see the examples below). However, this process does not involve batch removal
 from the data. It may be desirable to remove batch effects from the data when creating PCA plots. To do so, enable
 batch correction and set the "Correction column" to a column from the groups file that should be used for batch correciton.
 The Biological variable column should be set to "group" in most cases (when the DESeq design is set to ~group)

### DE Module Input Examples
1) You want to compare two conditions with three replicates each: compound treatment and placebo control

**Groups file:**

| **sample_name** | **group**   |
|--------------------|-------------|  
| sample1                   | placebo        |
| sample2                   | placebo       |
| sample3                   | placebo       |
| sample4                   | compound  |
| sample5                   | compound  |
| sample6                   | compound  |

<br>

**Comparison file:**
 
|** controls** | **treats**   | **names**                            |
|--------------|-------------|----------------------------|
|placebo          | compound   | compound_vs_placebo  |

<br>

### DESeq2 steps
*  Create a DESeq Data Set (DDS) from input gene counts, filter using the provided minimum sample and read counts values.
*  Output normalized gene expression and z-scores from the DDS for all genes/samples making through the filter (AllDetectedGenes)
*  Create a PCA plot for the first 2 principal components using a variance stabilization transformed version of the gene counts.
*  Perform hierarchical clustering for the specified number of clusters on z-scores and normalized expression values for AllDetectedGenes
*  Create heatmap of the hierarchical clustering results.
*  Perform differential expression analysis for each comparison listed in the compare file
*  For each comparison create volcano and MA plots for DE genes.


## Adding Sequences To Reference Genome 

1. Turn on the "run_Download_Genomic_Sources" option.
2. Activate the "add_sequences_to_reference" option and configure its settings. You can input your custom sequence in FASTA format. If you prefer to provide GTF file, it is also supported. If you don't provide one, it will be automatically generated.
3. Enable the relevant aligner-specific index-building options (e.g., "build_STAR_index," "build_RSEM_index") based on your chosen aligners. This step ensures the inclusion of custom FASTA/GTF files into the genome.


## Example Inputs for UMI Extract:

* Example-1: Novogene adapter. 
```
     22bp               19bp           12bp             29bp
miRNA sequence + AACTGTAGGCACCATCAAT + UMI + AGATCGGAAGAGCACACGTCTGAACTCCA
                    3'adapter                       5'adapter
```
Pattern: ```(.{18,})(?P<discard_1>AACTGTAGGCACCATCAAT){s<=1}(?P<umi_1>.{12})(?P<discard_2>AGATCGGAAGAGCACACGTCTGAACTCCA.+){s<=1}```

Note:```(.{18,})``` sets minimum length of 18bp for miRNA sequence.
Note:```{s<=1}``` allows up to one mismatches when matching the sequence.
    
* Example-2: Single cell barcodes
  Pattern: ```(?P<cell_1>.{15,15}){s<=2}.*(?P<discard_1>AACTGTAGGCACCATCAAT){s<=2}(?P<umi_1>.{12})(?P<discard_2>.*)```
    
* Other examples: 

| Technique | regex |
| --------- | ------ |
| inDrop    | `(?P<cell_1>.{8,12})(?P<discard_1>GAGTGATTGCTTGTGACGCCTT)(?P<cell_2>.{8})(?P<umi_1>.{6})T{3}.*` |
| ddSeq/Sureccell | `(?P<discard_1>.{0,5})(?P<cell_1>.{6})(?P<discard_2>TAGCCATCGCATTGC){e<=1}(?P<cell_2>.{6})(?P<discard_3>TACCTCTGAGCTGAA){e<=1}(?P<cell_3>.{6})(?P<discard_4>ACG)(?P<umi_1>.{8})(?P<discard_5>GAC).*` |
| SPLiT-seq | `(?P<umi_1>.{10})(?<cell_1>.{8})(?P<discard_1>GTGGCCGATGTTTCGCATCGGCGTACGACT)(?P<cell_2>.{8})(?<discard_2>ATCCACGTGCTTGAGAGGCCAGAGCATTCG)(?P<cell_3>.{8})` |
| BD-Rhapsody | `(?<cell_1>.{9})(?<discard_1>.{12})(?<cell_2>.{9})(?<discard_2>.{13})(?<cell_3>.{9})(?<umi_1>.{8})T+` |

## Example Datasets
1. Small mouse dataset:
- reads: https://www.viafoundry.com/test_data/fastq_mouse/
- mate: pair
- genome build: mouse_test (smaller test genome)
- group file: https://www.viafoundry.com/test_data/mousetest_auxiliary/mousetest_metadata.tsv
- comparison file: https://www.viafoundry.com/test_data/mousetest_auxiliary/mousetest_comparisons.tsv

2. NCBI (GEO) Dataset:
- search GSE55190 in dataset section, select GSM1331297, GSM1331298, GSM1331299, GSM1331278, GSM1331277 and GSM1331276 and renamed them as follows:
	- GSM1331297_HighFatDiet_ALAB_rep1 
  - GSM1331298_HighFatDiet_ALAB_rep2
  - GSM1331299_HighFatDiet_ALAB_rep3
  - GSM1331278_Chow_WT_rep3
  - GSM1331277_Chow_WT_rep2
  - GSM1331276_Chow_WT_rep1
- mate: pair
- group file: https://www.viafoundry.com/test_data/rna_seq/GSE55190_Mouse_HFD_ALABvsChow/metadata.tsv
- comparison: https://www.viafoundry.com/test_data/rna_seq/GSE55190_Mouse_HFD_ALABvsChow/comparison.tsv


## Software Versions:
  - FastQC v0.11.8
  - Star v2.7.11a
  - Hisat2: v2.2.1
  - Salmon v1.10.1
  - Picard v2.18.27
  - Rseqc v2.6.2
  - Samtools v1.3
  - Subread v1.6.4
  - Multiqc v1.7
  - RSEM v1.3.3
  - Bowtie2 v2.3.5
  - Bowtie v1.2.2
  - Trimmomatic v0.39
  - Igvtools v2.5.3
  - Bedtools v2.27.1
  - Fastx_toolkit v0.0.14
  - Ucsc-wigToBigWig v366
  - Pdfbox-App v2.0.0
  - Kallisto v0.46.0
  - Megadepth v1.1.0
  