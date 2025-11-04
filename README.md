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

## DE module

#### Performs differential expression analysis using DESeq2 ([<span style="color:blue">documentation</span>](https://bioconductor.org/packages/release/bioc/vignettes/DESeq2/inst/doc/DESeq2.html),  [<span style="color:blue">code</span>](https://bioconductor.org/packages/release/bioc/html/DESeq2.html), [<span style="color:blue">paper</span>](https://doi.org/10.1186/s13059-014-0550-8)) or Limma Voom software ([<span style="color:blue">documentation</span>](https://bioconductor.org/packages/release/bioc/html/limma.html), [<span style="color:blue">paper</span>](https://genomebiology.biomedcentral.com/articles/10.1186/gb-2014-15-2-r29)) . 

<span style="color:red">**Replicates are required**</span> for differential expression analysis. At least 3 for each condition is recommended. See [<span style="color:blue">Schurch et.al.</span>](https://dx.doi.org/10.1261%2Frna.053959.115) for more information on how many replicates are necessary.
<br>
##### **Module Input:**

1) A "counts" file which contains gene or transcript counts. **Requirements:**
  *  Tab or comma separated (TSV, CSV) file with a header containing sample names.
  *  The first column must contain features (genes or transcripts).
  *  Values in the first column (features) must be unique.

2)  A "groups" file which contains sample information. **Requirements:** 
  * Tab or comma separated (TSV, CSV) with a header.
  * **sample_name** and **group** columns are required.
  * Each sample_name must appear as a column in the header of the counts file.
  * Additional columns can be included which contain metadata about each sample.
  * Values in **sample_name** column cannot contain spaces.

3) A "comparison" file which specifies which groups to compare in DE analysis. **Requirements**:  
  * Tab or comma separated (TSV, CSV) with a header.
  * column names are exactly:
  
   | controls | treats | names | 
	 
  * An optional fourth column is allowed called **design**. This will override the design that is used for individual comparisons. Multi-factor designs (such as ~ batch + group) are supported. In this example the differential expression will be compared based on the groups after accounting for batch. Interactions (such as ~batch + group + batch:group) are not currently supported.
  * The values in treats and controls columns must exist in the **group** column (or corresponding column if using optional 4th column) from the groups file.
  * The names column will control the prefix of output files.
  * The controls column will be used as the denominator in DE calculations.
  * The **names** column cannot contain characters that are forbidden in file names (spaces, %) and values must be unique.

#### **Input Mode**

The "Input Mode" parameter will control which samples are included when creating the DESeqDataSet. 'All' will include all samples in the groups file. 'Comparison-only' will include only the samples from the respective comparison. DESeq2's dispersion calculated for each gene will be affected by which samples are included in the DESeqDataSet. Briefly, DESeq2 recommends using all samples in most situations with the exception of treatments that "produce an extreme reaction". See <a href="https://www.bioconductor.org/packages/release/bioc/vignettes/DESeq2/inst/doc/DESeq2.html#if-i-have-multiple-groups-should-i-run-all-together-or-split-into-pairs-of-groups" target="_blank" style="color:blue" > DESeq2 documentation</a> for more details. <b>Default</b> is All"

For instance, if a time course experiment was completed with triplicate samples every hour for three hours after treatment (with a no treatment control). In the 1h versus control comparison - if "Input Mode" is set to "All" then the DESeqDataSet will be built using control, 1h, 2h, 3h samples. If "Input Mode" is set to "Comparison-only" then the DESeqDataSet will be built using control and 1h samples only.

#### **Example #1**

You want to compare two conditions (treatment and control) with three replicates each.

<table>
<tr><th>Groups file </th><th>Comparison file</th></tr>
<tr><td><table></table>

| sample_name | group
|---------------|-------|
| control_1         |  ctrl     |
| control_2        |  ctrl     |
| control_3        |  ctrl     |
| treat_1             | treat   |
| treat_2            | treat   |
| treat_3            | treat   |

</td><td>

 | **controls**  | **treats**   | **names**       | 
 |--------------|------------|---------------|
 | ctrl                 | treat            | treat_v_ctrl     |
<br><br><br><br><br><br><br><br>

</td></tr> </table>


#### **Example #2**

You want to compare two conditions (treatment and control) with three replicates each. Additionally, you want to see how similar libraries are when prepared on different days. Six libraries (3 control, 3 treatment) were prepared on day 1 and three control libraries were prepared on day 2.
<table>
<tr><th>Groups file </th><th>Comparison file</th></tr>
<tr><td><table></table>

| sample_name | group | batch |
|---------------|-------|-------|
| control_1         |  ctrl     |  Day1  |
| control_2        |  ctrl     |  Day1  |
| control_3        |  ctrl     |  Day1  |
| treat_1             | treat   | NA      |
| treat_2            | treat   | NA      |
| treat_3            | treat   | NA      |
| control_4        |  ctrl2   |  Day2 |
| control_5        |  ctrl2   |  Day2 |
| control_6        |  ctrl2   |  Day2 |

</td><td>

 | **controls** | **treats** | **names**         | **design**  |
 |--------------|------------|---------------|-----------------------|
 | ctrl                 | treat            | treat_v_ctrl     |                                       |
 | ctrl                 | treat            | treat_v_ctrl     | ~group                           |
 | Day1               | Day2           | Day2_v_Day1 |  ~batch                           |
**Note:** In row 1 there is an empty string under **column**
<br><br><br><br><br><br><br><br>

</td></tr> </table>


The first two rows would trigger identical results: Using the **group** column to specify grouping which will compare [treat_1, treat_2, treat_3] vs [control_1, control_2, control_3].
The third row will use the **batch** column to specifiy grouping and will compare [control_4, control_5, control_6] vs [control_1, control_2, control_3]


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
  