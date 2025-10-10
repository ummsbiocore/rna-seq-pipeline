$HOSTNAME = ""
params.outdir = 'results'  

// enable required indexes to build them
params.use_Bowtie2_Index = (params.run_Sequential_Mapping == "yes") ? "yes" : ""
params.use_Bowtie_Index  = (params.run_Sequential_Mapping == "yes") ? "yes" : ""
params.use_STAR_Index    = (params.run_Sequential_Mapping == "yes" || params.run_STAR == "yes") ? "yes" : ""
params.use_Hisat2_Index  = (params.run_HISAT2 == "yes") ? "yes" : ""
params.use_RSEM_Index = (params.run_RSEM == "yes") ? "yes" : ""
params.use_Kallisto_Index = (params.run_Kallisto == "yes") ? "yes" : ""
params.nucleicAcidType = "rna"

def pathChecker(input, path, type){
	def cmd = "mkdir -p check && mv ${input} check/. "
	if (!input || input.empty()){
		input = file(path).getName().toString()
		cmd = "mkdir -p check && cd check && ln -s ${path} ${input} && cd .."
		if (path.indexOf('s3:') > -1 || path.indexOf('S3:') >-1){
			recursive = (type == "folder") ? "--recursive" : ""
			cmd = "mkdir -p check && cd check && aws s3 cp ${recursive} ${path} ${workDir}/${input} && ln -s ${workDir}/${input} . && cd .."
		} else if (path.indexOf('gs:') > -1 || path.indexOf('GS:') >-1){
			if (type == "folder"){
				cmd = "mkdir -p check ${workDir}/${input} && cd check && gsutil rsync -r ${path} ${workDir}/${input} && cp -R ${workDir}/${input} . && cd .."
			} else {
				cmd = "mkdir -p check && cd check && gsutil cp ${path} ${workDir}/${input} && cp -R ${workDir}/${input} . && cd .."
			}
		} else if (path.indexOf('/') == -1){
			cmd = ""
		}
}
	return [cmd,input]
}
if (!params.run_FeatureCounts_after_STAR){params.run_FeatureCounts_after_STAR = ""} 
if (!params.run_FeatureCounts_after_Hisat2){params.run_FeatureCounts_after_Hisat2 = ""} 
if (!params.reads){params.reads = ""} 
if (!params.run_Salmon_after_STAR){params.run_Salmon_after_STAR = ""} 
if (!params.run_DESeq2_after_RSEM){params.run_DESeq2_after_RSEM = ""} 
if (!params.compare_file){params.compare_file = ""} 
if (!params.groups_file){params.groups_file = ""} 
if (!params.run_DESeq2_after_HISAT2_featurecounts){params.run_DESeq2_after_HISAT2_featurecounts = ""} 
if (!params.run_DESeq2_after_STAR_featurecounts){params.run_DESeq2_after_STAR_featurecounts = ""} 
if (!params.run_DESeq2_after_STAR_Salmon){params.run_DESeq2_after_STAR_Salmon = ""} 
if (!params.run_DESeq2_after_Kallisto){params.run_DESeq2_after_Kallisto = ""} 
if (!params.run_DESeq2_after_Salmon){params.run_DESeq2_after_Salmon = ""} 
if (!params.bam_files){params.bam_files = ""} 
if (!params.mate){params.mate = ""} 
if (!params.run_limmaVoom_after_RSEM){params.run_limmaVoom_after_RSEM = ""} 
if (!params.run_limmaVoom_after_HISAT2_featurecounts){params.run_limmaVoom_after_HISAT2_featurecounts = ""} 
if (!params.run_limmaVoom_after_STAR_featurecounts){params.run_limmaVoom_after_STAR_featurecounts = ""} 
if (!params.run_limmaVoom_after_STAR_Salmon){params.run_limmaVoom_after_STAR_Salmon = ""} 
if (!params.run_limmaVoom_after_Kallisto){params.run_limmaVoom_after_Kallisto = ""} 
if (!params.run_limmaVoom_after_Salmon){params.run_limmaVoom_after_Salmon = ""} 
if (!params.custom_additional_genome){params.custom_additional_genome = ""} 
if (!params.custom_additional_gtf){params.custom_additional_gtf = ""} 
if (!params.run_gsea_DESeq2_RSEM){params.run_gsea_DESeq2_RSEM = ""} 
if (!params.run_gsea_LimmaVoom_RSEM){params.run_gsea_LimmaVoom_RSEM = ""} 
if (!params.run_gsea_DESeq2_HISAT2_featurecounts){params.run_gsea_DESeq2_HISAT2_featurecounts = ""} 
if (!params.run_gsea_LimmaVoom_HISAT2_featurecounts){params.run_gsea_LimmaVoom_HISAT2_featurecounts = ""} 
if (!params.run_gsea_DESeq2_STAR_featurecounts){params.run_gsea_DESeq2_STAR_featurecounts = ""} 
if (!params.run_gsea_LimmaVoom_STAR_featurecounts){params.run_gsea_LimmaVoom_STAR_featurecounts = ""} 
if (!params.run_gsea_DESeq2_STAR_Salmon){params.run_gsea_DESeq2_STAR_Salmon = ""} 
if (!params.run_gsea_LimmaVoom_STAR_Salmon){params.run_gsea_LimmaVoom_STAR_Salmon = ""} 
if (!params.run_gsea_DESeq2_Kallisto){params.run_gsea_DESeq2_Kallisto = ""} 
if (!params.run_gsea_LimmaVoom_Kallisto){params.run_gsea_LimmaVoom_Kallisto = ""} 
if (!params.run_gsea_DESeq2_Salmon){params.run_gsea_DESeq2_Salmon = ""} 
if (!params.run_gsea_LimmaVoom_Salmon){params.run_gsea_LimmaVoom_Salmon = ""} 
if (!params.saf){params.saf = ""} 
// Stage empty file to be used as an optional input where required
ch_empty_file_1 = file("$baseDir/.emptyfiles/NO_FILE_1", hidden:true)
ch_empty_file_2 = file("$baseDir/.emptyfiles/NO_FILE_2", hidden:true)
ch_empty_file_3 = file("$baseDir/.emptyfiles/NO_FILE_3", hidden:true)
ch_empty_file_4 = file("$baseDir/.emptyfiles/NO_FILE_4", hidden:true)
ch_empty_file_5 = file("$baseDir/.emptyfiles/NO_FILE_5", hidden:true)
ch_empty_file_6 = file("$baseDir/.emptyfiles/NO_FILE_6", hidden:true)
ch_empty_file_7 = file("$baseDir/.emptyfiles/NO_FILE_7", hidden:true)
ch_empty_file_8 = file("$baseDir/.emptyfiles/NO_FILE_8", hidden:true)
ch_empty_file_9 = file("$baseDir/.emptyfiles/NO_FILE_9", hidden:true)
ch_empty_file_10 = file("$baseDir/.emptyfiles/NO_FILE_10", hidden:true)
ch_empty_file_11 = file("$baseDir/.emptyfiles/NO_FILE_11", hidden:true)
ch_empty_file_12 = file("$baseDir/.emptyfiles/NO_FILE_12", hidden:true)

Channel.value(params.run_FeatureCounts_after_STAR).set{g_179_0_g276_0}
Channel.value(params.run_FeatureCounts_after_Hisat2).set{g_188_0_g280_0}
if (params.reads){
Channel
	.fromFilePairs( params.reads,checkExists:true , size: params.mate == "single" ? 1 : params.mate == "pair" ? 2 : params.mate == "triple" ? 3 : params.mate == "quadruple" ? 4 : -1 ) 
	.set{g_230_0_g_347}
  } else {  
	g_230_0_g_347 = Channel.empty()
 }

Channel.value(params.run_Salmon_after_STAR).set{g_277_4_g276_9}
Channel.value(params.run_DESeq2_after_RSEM).set{g_293_3_g292_24}
g_294_2_g292_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g292_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g306_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g306_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g305_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g305_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g302_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g302_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g303_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g303_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g304_42 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_294_2_g304_24 = params.compare_file && file(params.compare_file, type: 'any').exists() ? file(params.compare_file, type: 'any') : ch_empty_file_2
g_295_1_g292_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g292_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g306_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g306_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g305_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g305_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g302_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g302_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g303_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g303_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g304_42 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g304_24 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g274_145 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g255_145 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g253_145 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g252_145 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
g_295_1_g251_145 = params.groups_file && file(params.groups_file, type: 'any').exists() ? file(params.groups_file, type: 'any') : ch_empty_file_2
Channel.value(params.run_DESeq2_after_HISAT2_featurecounts).set{g_307_3_g306_24}
Channel.value(params.run_DESeq2_after_STAR_featurecounts).set{g_308_3_g305_24}
Channel.value(params.run_DESeq2_after_STAR_Salmon).set{g_309_3_g302_24}
Channel.value(params.run_DESeq2_after_Kallisto).set{g_310_3_g303_24}
Channel.value(params.run_DESeq2_after_Salmon).set{g_311_3_g304_24}
if (params.bam_files){
Channel
	.fromFilePairs( params.bam_files,checkExists:true , size: params.mate == "single" ? 1 : params.mate == "pair" ? 2 : params.mate == "triple" ? 3 : params.mate == "quadruple" ? 4 : -1 ) 
	.set{g_348_1_g_347}
  } else {  
	g_348_1_g_347 = Channel.empty()
 }

Channel.value(params.mate).set{g_349_2_g_347}
Channel.value(params.run_limmaVoom_after_RSEM).set{g_356_3_g292_42}
Channel.value(params.run_limmaVoom_after_HISAT2_featurecounts).set{g_357_3_g306_42}
Channel.value(params.run_limmaVoom_after_STAR_featurecounts).set{g_358_3_g305_42}
Channel.value(params.run_limmaVoom_after_STAR_Salmon).set{g_359_3_g302_42}
Channel.value(params.run_limmaVoom_after_Kallisto).set{g_360_3_g303_42}
Channel.value(params.run_limmaVoom_after_Salmon).set{g_361_3_g304_42}
g_367_2_g245_58 = params.custom_additional_genome && file(params.custom_additional_genome, type: 'any').exists() ? file(params.custom_additional_genome, type: 'any') : ch_empty_file_1
g_368_3_g245_58 = params.custom_additional_gtf && file(params.custom_additional_gtf, type: 'any').exists() ? file(params.custom_additional_gtf, type: 'any') : ch_empty_file_2
Channel.value(params.run_gsea_DESeq2_RSEM).set{g_375_2_g292_33}
Channel.value(params.run_gsea_LimmaVoom_RSEM).set{g_376_2_g292_41}
Channel.value(params.run_gsea_DESeq2_HISAT2_featurecounts).set{g_389_2_g306_33}
Channel.value(params.run_gsea_LimmaVoom_HISAT2_featurecounts).set{g_390_2_g306_41}
Channel.value(params.run_gsea_DESeq2_STAR_featurecounts).set{g_391_2_g305_33}
Channel.value(params.run_gsea_LimmaVoom_STAR_featurecounts).set{g_392_2_g305_41}
Channel.value(params.run_gsea_DESeq2_STAR_Salmon).set{g_393_2_g302_33}
Channel.value(params.run_gsea_LimmaVoom_STAR_Salmon).set{g_394_2_g302_41}
Channel.value(params.run_gsea_DESeq2_Kallisto).set{g_395_2_g303_33}
Channel.value(params.run_gsea_LimmaVoom_Kallisto).set{g_396_2_g303_41}
Channel.value(params.run_gsea_DESeq2_Salmon).set{g_397_2_g304_33}
Channel.value(params.run_gsea_LimmaVoom_Salmon).set{g_398_2_g304_41}
g_402_4_g280_1 = params.saf && file(params.saf, type: 'any').exists() ? file(params.saf, type: 'any') : ch_empty_file_1
g_402_4_g276_1 = params.saf && file(params.saf, type: 'any').exists() ? file(params.saf, type: 'any') : ch_empty_file_1


process bamtofastq_samtools_fastq {

input:
 tuple val(nameReads), file(reads)
 tuple val(name), file(bam)
 val mate

output:
 tuple val(name),file("reads/*")  ,emit:g_347_reads01_g257_28 
 env mateEnv  ,emit:g_347_mate10_g257_28 

when:
params.bam_files

script:
nameAll = bam.toString()
if (nameAll.contains('.gz')) {
    file =  nameAll - '.gz'
    runGzip = "ls *.gz | xargs -i echo gzip -df {} | sh"
} else {
    file =  nameAll 
    runGzip = ''
}
"""
${runGzip}
samtools sort -n $file -o ${name}_sorted.bam
rm $file
mkdir -p reads mate
count=\$(samtools view -c -f 0x001 "${name}_sorted.bam")
if ! [[ \$count =~ ^[0-9]+\$ ]]; then
    echo "Error: Bam file error. Possibly it is truncated."
    exit 1
fi

# Check if the file is paired-end or not
if [ "\$count" -eq 0 ]; then
    echo "The BAM file is not paired-end."
    mateEnv=single
    samtools fastq ${name}_sorted.bam > reads/${name}.fastq
else
    echo "The BAM file is paired-end."
    mateEnv=pair
    samtools fastq -1 reads/${name}.R1.fastq -2 reads/${name}.R2.fastq -0 /dev/null -s /dev/null -n ${name}_sorted.bam
fi
gzip reads/*.fastq
"""
}

//* params.gtf =  ""  //* @input
//* params.genome =  ""  //* @input
//* params.commondb =  ""  //* @input
//* params.genome_source =  ""  //* @input
//* params.gtf_source =  ""  //* @input
//* params.commondb_source =  ""  //* @input @optional

def downFile(path, task){
	println workDir
    if (path.take(1).indexOf("/") == 0){
      target=path
      if (task.executor == "awsbatch" || task.executor == "google-batch") {
      	a=file(path)
    	fname = a.getName().toString()
    	target = "${workDir}/${fname}"
    	if (!file(target).exists()){
    		a.copyTo(workDir)
    	}
      }
    } else {
      a=file(path)
      fname = a.getName().toString()
      target = "${workDir}/${fname}"
      if (!file(target).exists()){
    		a.copyTo(workDir)
      } 
    }
    return target
}

def getLastName (str){
	if (str.indexOf("/") > -1){
		return  str.substring(str.lastIndexOf('/')+1,str.length())
	} 
	return ""
}

process Check_and_Build_Module_Check_Genome_GTF {


output:
 path "${newNameFasta}"  ,emit:g245_21_genome00_g245_58 
 path "${newNameGtf}"  ,emit:g245_21_gtfFile10_g245_57 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"


when:
params.run_Download_Genomic_Sources == "yes"

script:
genomeSource = !file("${params.genome}").exists() ? params.genome_source : params.genome
genomeName = getLastName(genomeSource)

gtfSource = !file("${params.gtf}").exists() ? params.gtf_source : params.gtf
gtfName = getLastName(gtfSource)


newNameGtf = gtfName
newNameFasta = genomeName
if (gtfName.contains('.gz')) { newNameGtf =  newNameGtf - '.gz'  } 
if (genomeName.contains('.gz')) { newNameFasta =  newNameFasta - '.gz'  } 

runGzip = ""
if (gtfName.contains('.gz') || genomeName.contains('.gz')) {
    runGzip = "ls *.gz | xargs -i echo gzip -df {} | sh"
} 

slashCountGenome = params.genome_source.count("/")
cutDirGenome = slashCountGenome - 3;

slashCountGtf = params.gtf_source.count("/")
cutDirGtf = slashCountGtf - 3;

"""
if [ ! -e "${params.genome_source}" ] ; then
    echo "${params.genome_source} not found"
	if [[ "${params.genome_source}" =~ "s3" ]]; then
		echo "Downloading s3 path from ${params.genome_source}"
		aws s3 cp ${params.genome_source} ${workDir}/${genomeName} && ln -s ${workDir}/${genomeName} ${genomeName}
	elif [[ "${params.genome_source}" =~ "gs" ]]; then
		echo "Downloading gs path from ${params.genome_source}"
		gsutil cp  ${params.genome_source} ${genomeName}
	else
		echo "Downloading genome with wget"
		wget --no-check-certificate --secure-protocol=TLSv1 -l inf -nc -nH --cut-dirs=$cutDirGenome -R 'index.html*' -r --no-parent  ${params.genome_source}
	fi

else 
	ln -s ${params.genome_source} ${genomeName}
fi

if [ ! -e "${params.gtf_source}" ] ; then
    echo "${params.gtf_source} not found"
	if [[ "${params.gtf_source}" =~ "s3" ]]; then
		echo "Downloading s3 path from ${params.gtf_source}"
		aws s3 cp  ${params.gtf_source} ${workDir}/${gtfName} && ln -s ${workDir}/${gtfName} ${gtfName}
	elif [[ "${params.gtf_source}" =~ "gs" ]]; then
		echo "Downloading gs path from ${params.gtf_source}"
		gsutil cp  ${params.gtf_source} ${gtfName}
	else
		echo "Downloading gtf with wget"
		wget --no-check-certificate --secure-protocol=TLSv1 -l inf -nc -nH --cut-dirs=$cutDirGtf -R 'index.html*' -r --no-parent  ${params.gtf_source}
	fi

else 
	ln -s ${params.gtf_source} ${gtfName}
fi

$runGzip

"""




}


process Check_and_Build_Module_convert_gtf_attributes {

input:
 path gtf

output:
 path "out/${gtf}"  ,emit:g245_57_gtfFile01_g245_58 

when:
params.replace_geneID_with_geneName == "yes"

script:
"""
#!/usr/bin/env perl 

## Replace gene_id column with gene_name column in the gtf file
## Also check if any transcript_id defined in multiple chromosomes.
system("mkdir out");

open(my \$out_valid, ">out/${gtf}");
open(my \$out_notvalid, ">notvalid_${gtf}");
my \$fileName = "${gtf}";
# To track transcript IDs and ensure each appears on only one chromosome.
my %transcript_chrom;

# Open input file.
open(my \$in, "<", \$fileName) or die "Cannot open \$fileName: \$!";

while (my \$line = <\$in>) {
    chomp \$line;
    my @fields = split(/\\t/, \$line);
	my \$feature = \$fields[2];
	
    if (@fields < 9) {
        print \$out_notvalid "\$line\n";
        next;
    }

    # Split the attribute column by semicolons.
    my @attrs = split(/;/, \$fields[8]);
    # Remove any empty elements (if present).
    @attrs = grep { /\\S/ } @attrs;

    # Create a hash for easy lookup of attributes.
    my %attr_hash;
    foreach my \$attr (@attrs) {
        \$attr =~ s/^\\s+|\\s+\$//g;  # trim leading and trailing whitespace
        if ( \$attr =~ /^(\\S+)\\s+"([^"]+)"/ ) {
            my (\$key, \$value) = (\$1, \$2);
            \$attr_hash{\$key} = \$value;
        }
    }

    # Determine the gene_id value: use gene_name if available.
    my \$geneId = "";
    if (exists \$attr_hash{"gene_name"}) {
        \$geneId = \$attr_hash{"gene_name"};
    } elsif (exists \$attr_hash{"gene_id"}) {
        \$geneId = \$attr_hash{"gene_id"};
    }

    # Determine transcript_id from available attributes.
    my \$transcript_id = "";
    if (exists \$attr_hash{"transcript_id"} && \$attr_hash{"transcript_id"} ne "") {
        \$transcript_id = \$attr_hash{"transcript_id"};
    } elsif (exists \$attr_hash{"transcript_name"}) {
        \$transcript_id = \$attr_hash{"transcript_name"};
    } elsif (exists \$attr_hash{"gene_id"}) {
        \$transcript_id = \$attr_hash{"gene_id"};
    } 
    
    # If both geneId and transcript_id were found, continue processing.
    if (\$geneId ne "" && \$transcript_id ne "") {
        # Check that the same transcript_id is not found on multiple chromosomes.
        if (exists \$transcript_chrom{\$transcript_id}) {
            if (\$transcript_chrom{\$transcript_id} ne \$fields[0]) {
                print \$out_notvalid "\$transcript_id: \$transcript_chrom{\$transcript_id} vs \$fields[0]\\n";
                next;
            }
        } else {
            \$transcript_chrom{\$transcript_id} = \$fields[0];
        }

        # Remove any existing gene_id and transcript_id attributes from the list.
        @attrs = grep { !/^\\s*(gene_id|transcript_id)\\b/ } @attrs;

        # Prepend the updated gene_id and transcript_id attributes.
        # if \$feature = "gene" no need to add transcript_id column (which will be gene_id)
        if (\$feature ne "gene"){
        	unshift @attrs, 'transcript_id "' . \$transcript_id . '"';
        }
        unshift @attrs, 'gene_id "' . \$geneId . '"';

        # Reassemble the attribute field (adding a semicolon after each item).
        \$fields[8] = join("; ", @attrs) . ";";
        # --------------------------------------------------------------------

        # Print the updated line to the valid output file.
        print \$out_valid join("\\t", @fields) . "\\n";
    } else {
        # If either geneId or transcript_id is missing, output to the not valid file.
        print \$out_notvalid "\$line\\n";
    }
}

close \$in;
close \$out_valid;
close \$out_notvalid;
"""
}


process Check_and_Build_Module_Add_custom_seq_to_genome_gtf {

input:
 path genome
 path gtf
 path custom_fasta
 path custom_gtf

output:
 path "${genomeName}_custom.fa"  ,emit:g245_58_genome00_g245_52 
 path "${gtfName}_custom_sorted.gtf"  ,emit:g245_58_gtfFile10_g245_53 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/custom_sequence_to_genome_gtf:1.0" : "quay.io/viascientific/custom_sequence_to_genome_gtf:1.0" }"

when:
params.add_sequences_to_reference == "yes"

script:
genomeName = genome.baseName
gtfName = gtf.baseName
is_custom_genome_exists = custom_fasta.name.startsWith('NO_FILE') ? "False" : "True" 
is_custom_gtf_exists = custom_gtf.name.startsWith('NO_FILE') ? "False" : "True" 
"""
#!/usr/bin/env python 
import requests
import os
import pandas as pd
import re
import urllib
from Bio import SeqIO

def add_to_fasta(seq, sqid, out_name):
	new_line = '>' + sqid + '\\n' + seq + '\\n'
	with open(out_name + '.fa', 'a') as f:
		f.write(new_line)

def createCustomGtfFromFasta(fastaFile, outCustomGtfFile):

    fasta_sequences = SeqIO.parse(open(fastaFile),'fasta')
    with open(outCustomGtfFile, "w") as out_file:
        for fasta in fasta_sequences:
            name, sequence = fasta.id, str(fasta.seq)
            last = len(sequence)
            line1 = "{gene}\\tKNOWN\\tgene\\t{first}\\t{last}\\t.\\t+\\t.\\tgene_id \\"{gene}\\"; gene_version \\"1\\"; gene_type \\"protein_coding\\"; gene_source \\"KNOWN\\"; gene_name \\"{gene}\\"; gene_biotype \\"protein_coding\\"; gene_status \\"KNOWN\\"; level 1;".format(gene=name, first="1", last=last)
            line2 = "{gene}\\tKNOWN\\ttranscript\\t{first}\\t{last}\\t.\\t+\\t.\\tgene_id \\"{gene}\\"; gene_version \\"1\\"; transcript_id \\"{gene}_trans\\"; transcript_version \\"1\\"; gene_type \\"protein_coding\\"; gene_source \\"KNOWN\\"; transcript_source \\"KNOWN\\"; gene_status \\"KNOWN\\"; gene_name \\"{gene}\\"; gene_biotype \\"protein_coding\\"; transcript_type \\"protein_coding\\"; transcript_status \\"KNOWN\\"; transcript_name \\"{gene}_1\\"; level 1; tag \\"basic\\"; transcript_biotype \\"protein_coding\\"; transcript_support_level \\"1\\";".format(gene=name, first="1", last=last)
            line3 = "{gene}\\tKNOWN\\texon\\t{first}\\t{last}\\t.\\t+\\t.\\tgene_id \\"{gene}\\"; gene_version \\"1\\"; transcript_id \\"{gene}_trans\\"; transcript_version \\"1\\"; exon_number 1; gene_type \\"protein_coding\\"; gene_source \\"KNOWN\\"; transcript_source \\"KNOWN\\"; gene_status \\"KNOWN\\"; gene_name \\"{gene}\\"; gene_biotype \\"protein_coding\\"; transcript_type \\"protein_coding\\"; transcript_status \\"KNOWN\\"; transcript_biotype \\"protein_coding\\"; transcript_name \\"{gene}_1\\"; exon_number 1; exon_id \\"{gene}.1\\"; level 1; tag \\"basic\\"; transcript_support_level \\"1\\";".format(gene=name, first="1", last=last)
            out_file.write("{}\\n{}\\n{}\\n".format(line1, line2, line3))

	
os.system('cp ${genomeName}.fa ${genomeName}_custom.fa')  
os.system('cp ${gtfName}.gtf ${gtfName}_custom.gtf')  

if ${is_custom_genome_exists}:
	os.system("tr -d '\\r' < ${custom_fasta} > ${custom_fasta}_tmp && rm ${custom_fasta} && mv ${custom_fasta}_tmp ${custom_fasta}")
	os.system('cat ${custom_fasta} >> ${genomeName}_custom.fa')
	if ${is_custom_gtf_exists}:
		os.system("tr -d '\\r' < ${custom_gtf} > ${custom_gtf}_tmp && rm ${custom_gtf} && mv ${custom_gtf}_tmp ${custom_gtf}")
		os.system("mv ${custom_gtf} ${custom_fasta}.gtf")
	else:
		createCustomGtfFromFasta("${custom_fasta}", "${custom_fasta}.gtf")
	os.system('cat ${custom_fasta}.gtf >> ${gtfName}_custom.gtf')

	
os.system('samtools faidx ${genomeName}_custom.fa')
os.system('igvtools sort ${gtfName}_custom.gtf ${gtfName}_custom_sorted.gtf')
os.system('igvtools index ${gtfName}_custom_sorted.gtf')

"""
}

//* params.gtf2bed_path =  ""  //* @input
//* params.bed =  ""  //* @input

process Check_and_Build_Module_Check_BED12 {

input:
 path gtf

output:
 path "${gtfName}.bed"  ,emit:g245_53_bed03_g245_54 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rnaseq:4.0" : "quay.io/viascientific/rnaseq:4.0" }"

when:
params.run_Download_Genomic_Sources == "yes"

script:
gtfName  = gtf.baseName
beddir = ""
if (params.bed.indexOf('/') > -1){
	beddir  = params.bed.substring(0, params.bed.lastIndexOf('/')) 
}
"""

if [ ! -e "${params.bed}" ] ; then
    echo "${params.bed} not found"
    perl ${params.gtf2bed_path} $gtf > ${gtfName}.bed
else 
	cp -n ${params.bed} ${gtfName}.bed
fi
if [ "${beddir}" != "" ] ; then
	mkdir -p ${beddir}
	cp -n ${gtfName}.bed ${params.bed} 
fi
"""




}

//* params.gtf2bed_path =  ""  //* @input
//* params.genome_sizes =  ""  //* @input

process Check_and_Build_Module_Check_chrom_sizes_and_index {

input:
 path genome

output:
 path "${genomeName}.chrom.sizes"  ,emit:g245_52_genomeSizes02_g245_54 

when:
params.run_Download_Genomic_Sources == "yes"

script:
genomeName  = genome.baseName
genome_sizes_dir = ""
if (params.genome_sizes.indexOf('/') > -1){
	genome_sizes_dir  = params.genome_sizes.substring(0, params.genome_sizes.lastIndexOf('/')) 
}

"""
if [ ! -e "${params.genome_sizes}" ] ; then
    echo "${params.genome_sizes} not found"
    cat ${genome} | awk '\$0 ~ ">" {print c; c=0;printf substr(\$1,2,100) "\\t"; } \$0 !~ ">" {c+=length(\$0);} END { print c; }' > ${genomeName}.chrom.sizes
    ##clean first empty line
    sed -i '1{/^\$/d}' ${genomeName}.chrom.sizes
    if [ "${genome_sizes_dir}" != "" ] ; then
    	mkdir -p ${genome_sizes_dir}
		cp -n ${genomeName}.chrom.sizes ${params.genome_sizes} 
	fi
else 
	cp ${params.genome_sizes} ${genomeName}.chrom.sizes
fi

"""




}


process Check_and_Build_Module_check_files {

input:
 path gtf
 path genome
 path genomeSizes
 path bed

output:
 path "*/${gtf2}" ,optional:true  ,emit:g245_54_gtfFile01_g256_47 
 path "*/${genome2}" ,optional:true  ,emit:g245_54_genome10_g256_47 
 path "*/${genomeSizes2}" ,optional:true  ,emit:g245_54_genomeSizes24_g248_36 
 path "*/${bed2}" ,optional:true  ,emit:g245_54_bed31_g274_134 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"

stageInMode 'copy'

script:
(cmd1, gtf2) = pathChecker(gtf, params.gtf, "file")
(cmd2, genome2) = pathChecker(genome, params.genome, "file")
(cmd3, genomeSizes2) = pathChecker(genomeSizes, params.genome_sizes, "file")
(cmd4, bed2) = pathChecker(bed, params.bed, "file")
"""
$cmd1
$cmd2
$cmd3
$cmd4
"""
}

build_Kallisto_index = params.Kallisto_module_Check_Build_Kallisto_Index.build_Kallisto_index

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process Kallisto_module_Check_Build_Kallisto_Index {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /$index\/.*.idx$/) "kallisto_index/$filename"}
input:
 path genome
 path gtf

output:
 path "$index/*.idx"  ,emit:g248_32_kallisto_index00_g248_31 

when:
build_Kallisto_index == true && ((params.run_Kallisto && (params.run_Kallisto == "yes")) || !params.run_Kallisto)

script:
index_dir = ""
if (params.kallisto_index.indexOf('/') > -1 && params.kallisto_index.indexOf('s3://') < 0){
	index_dir = file(params.kallisto_index).getParent()
}
index = "KallistoIndex" 

"""
if [ ! -e "${index_dir}/transcripts.idx" ] ; then
    echo "${index_dir}/transcripts.idx Kallisto index not found"
    
    mkdir -p $index && mv $genome $gtf $index/. && cd $index
    filter_gtf_for_genes_in_genome.py --gtf ${gtf} --fasta ${genome} -o genome_filtered_genes.gtf
    gawk '( \$3 ~ /gene/ )' genome_filtered_genes.gtf > new.gtf
    gawk '( \$3 ~ /transcript/ )' genome_filtered_genes.gtf >> new.gtf
    gawk '( \$3 ~ /exon/ && \$7 ~ /+/ )' genome_filtered_genes.gtf | sort -k1,1 -k4,4n >> new.gtf
    gawk '( \$3 ~ /exon/ && \$7 ~ /-/ )' genome_filtered_genes.gtf | sort -k1,1 -k4,4nr >> new.gtf

    
    gffread -F -w transcripts_raw.fa -g ${genome} new.gtf
    cut -d ' ' -f1 transcripts_raw.fa > transcripts.fa
    gzip transcripts.fa
    kallisto index --make-unique -i transcripts.idx transcripts.fa.gz
    
else 
	ln -s ${index_dir} $index
fi
"""



}


process Kallisto_module_check_kallisto_files {

input:
 path kallisto

output:
 path "*/${kallisto2}" ,optional:true  ,emit:g248_31_kallisto_index02_g248_36 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
(params.run_Kallisto && (params.run_Kallisto == "yes")) || !params.run_Kallisto

script:
(cmd, kallisto2) = pathChecker(kallisto, params.kallisto_index, "file")
"""
$cmd
"""
}

build_Hisat2_index = params.HISAT2_Module_Check_Build_Hisat2_Index.build_Hisat2_index
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 200
}
//* platform
//* platform
//* autofill

process HISAT2_Module_Check_Build_Hisat2_Index {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /$index$/) "hisat2_index/$filename"}
input:
 path genome
 path gtf

output:
 path "$index"  ,emit:g249_16_hisat2Index00_g249_15 

when:
build_Hisat2_index == true && ((params.run_HISAT2 && (params.run_HISAT2 == "yes")) || !params.run_HISAT2)

script:
hisat2_build_parameters = params.HISAT2_Module_Check_Build_Hisat2_Index.hisat2_build_parameters
basename = genome.baseName
basenameGTF = gtf.baseName
index_dir = ""
if (params.hisat2_index.indexOf('/') > -1 && params.hisat2_index.indexOf('s3://') < 0){
	index_dir  = file(params.hisat2_index).getParent()
}
index = "Hisat2Index" 

extract_splice_sites = "hisat2_extract_splice_sites.py ${gtf} > ${basenameGTF}.hisat2_splice_sites.txt"
extract_exons = "hisat2_extract_exons.py ${gtf}> ${basenameGTF}.hisat2_exons.txt"
ss = "--ss ${basenameGTF}.hisat2_splice_sites.txt"
exon = "--exon ${basenameGTF}.hisat2_exons.txt"

"""
if [ ! -e "${index_dir}/${basename}.8.ht2" ] ; then
    echo "${index_dir}/${basename}.8.ht2 Hisat2 index not found"
    
    mkdir -p $index && mv $genome $gtf $index/. && cd $index
    $extract_splice_sites
    $extract_exons
    hisat2-build ${hisat2_build_parameters} $ss $exon ${genome} ${basename}
else 
	ln -s ${index_dir} $index
fi
"""




}


process HISAT2_Module_check_Hisat2_files {

input:
 path hisat2

output:
 path "*/${hisat2new}" ,optional:true  ,emit:g249_15_hisat2Index02_g249_14 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
(params.run_HISAT2 && (params.run_HISAT2 == "yes")) || !params.run_HISAT2

script:
(cmd, hisat2new) = pathChecker(hisat2, params.hisat2_index, "folder")
"""
$cmd
"""
}

build_RSEM_index = params.RSEM_module_Check_Build_Rsem_Index.build_RSEM_index

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 16
    $MEMORY = 100
}
//* platform
//* platform
//* autofill

process RSEM_module_Check_Build_Rsem_Index {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${index}$/) "rsem_index/$filename"}
input:
 path genome
 path gtf

output:
 path "${index}"  ,emit:g250_31_rsemIndex00_g250_32 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rsem:1.0" : "quay.io/viascientific/rsem:1.0" }"

when:
build_RSEM_index == true && ((params.run_RSEM && (params.run_RSEM == "yes")) || !params.run_RSEM)

script:
transcript_to_gene_map = params.RSEM_module_Check_Build_Rsem_Index.transcript_to_gene_map
RSEM_build_parameters = params.RSEM_module_Check_Build_Rsem_Index.RSEM_build_parameters

transcript_to_gene_mapText = ""
if (transcript_to_gene_map?.trim()){
    transcript_to_gene_mapText = "--transcript-to-gene-map " + transcript_to_gene_map
}
RSEM_reference_type = params.RSEM_module_RSEM.RSEM_reference_type
basename = genome.baseName

indexType = ""
index = ""
index_dir = ""
if (RSEM_reference_type == 'bowtie'){
	indexType = "--bowtie "
	index = "RSEM_ref_Bowtie" 
	if (params.rsem_ref_using_bowtie_index.indexOf('/') > -1 && params.rsem_ref_using_bowtie_index.indexOf('s3://') < 0){
		index_dir = params.rsem_ref_using_bowtie_index
	}
} else if (RSEM_reference_type == 'bowtie2'){
	indexType = "--bowtie2 "
	index = "RSEM_ref_Bowtie2" 
	if (params.rsem_ref_using_bowtie2_index.indexOf('/') > -1 && params.rsem_ref_using_bowtie2_index.indexOf('s3://') < 0){
		index_dir = params.rsem_ref_using_bowtie2_index
	}
} else if (RSEM_reference_type == 'star'){
	indexType = "--star "
	index = "RSEM_ref_STAR" 
	if (params.rsem_ref_using_star_index.indexOf('/') > -1 && params.rsem_ref_using_star_index.indexOf('s3://') < 0){
		index_dir = params.rsem_ref_using_star_index
	}
}

"""
if [ ! -e "${index_dir}/${basename}.ti" ] ; then
    echo "${index_dir}/${basename}.ti RSEM index not found"
    
    mkdir -p $index && mv $genome $gtf $index/. && cd $index
    rsem-prepare-reference ${RSEM_build_parameters} --gtf ${gtf} ${transcript_to_gene_mapText} ${indexType} ${genome} ${basename}
    cd ..
else 
	ln -s ${index_dir} $index
fi
"""

}


process RSEM_module_check_RSEM_files {

input:
 path rsem

output:
 path "*/${rsem2}" ,optional:true  ,emit:g250_32_rsemIndex02_g250_26 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
(params.run_RSEM && (params.run_RSEM == "yes")) || !params.run_RSEM

script:
RSEM_reference_type = ''
if (params.RSEM && params.RSEM.RSEM_reference_type){
	RSEM_reference_type = params.RSEM.RSEM_reference_type		
} else if (params.RSEM_module_RSEM && params.RSEM_module_RSEM.RSEM_reference_type){
	RSEM_reference_type = params.RSEM_module_RSEM.RSEM_reference_type
}

if (RSEM_reference_type == 'bowtie'){
	systemInput = params.rsem_ref_using_bowtie_index
} else if (RSEM_reference_type == 'bowtie2'){
	systemInput = params.rsem_ref_using_bowtie2_index
} else if (RSEM_reference_type == 'star'){
	systemInput = params.rsem_ref_using_star_index
}	

	
(cmd, rsem2) = pathChecker(rsem, systemInput, "folder")
"""
$cmd
"""
}

download_build_sequential_mapping_indexes = params.Sequential_Mapping_Module_Download_build_sequential_mapping_indexes.download_build_sequential_mapping_indexes

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 50
}
//* platform
//* platform
//* autofill

process Sequential_Mapping_Module_Download_build_sequential_mapping_indexes {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${commondbName}$/) "commondb/$filename"}
input:
 path genome
 path gtf

output:
 path "${commondbName}"  ,emit:g256_47_commondb00_g256_43 
 path "${bowtieIndex}" ,optional:true  ,emit:g256_47_bowtieIndex11_g256_43 
 path "${bowtie2Index}" ,optional:true  ,emit:g256_47_bowtie2index22_g256_43 
 path "${starIndex}" ,optional:true  ,emit:g256_47_starIndex33_g256_43 

when:
download_build_sequential_mapping_indexes == true && params.run_Sequential_Mapping == "yes"

script:
slashCount = params.commondb_source.count("/")
cutDir = slashCount - 3;
commondbSource = !file("${params.commondb}").exists() ? params.commondb_source : params.commondb
commondbName = "commondb"
inputName = file("${params.commondb}").getName().toString()

selectedSeqList = params.Sequential_Mapping_Module_Sequential_Mapping._select_sequence
alignerList = params.Sequential_Mapping_Module_Sequential_Mapping._aligner
genomeIndexes = selectedSeqList.findIndexValues { it ==~ /genome/ }
buildBowtieIndex = alignerList[genomeIndexes].contains("bowtie")
buildBowtie2Index = alignerList[genomeIndexes].contains("bowtie2")
buildSTARIndex = alignerList[genomeIndexes].contains("STAR")

basename = genome.baseName
bowtie2Index = "Bowtie2Index" 
bowtieIndex = "BowtieIndex" 
starIndex = "STARIndex"
bowtie_index_dir = ""
bowtie2_index_dir = ""
star_index_dir = ""
if (params.bowtie_index.indexOf('/') > -1 && params.bowtie_index.indexOf('s3://') < 0){
	bowtie_index_dir  = params.bowtie_index.substring(0, params.bowtie_index.lastIndexOf('/')) 
}
if (params.bowtie2_index.indexOf('/') > -1 && params.bowtie2_index.indexOf('s3://') < 0){
	bowtie2_index_dir  = params.bowtie2_index.substring(0, params.bowtie2_index.lastIndexOf('/')) 
}
if (params.star_index.indexOf('/') > -1 && params.star_index.indexOf('s3://') < 0){
	star_index_dir  = params.star_index.substring(0, params.star_index.lastIndexOf('/')) 
}

"""
if [ ! -e "${params.commondb}" ] ; then
    echo "${params.commondb} not found"
	if [[ "${params.commondb_source}" =~ "s3" ]]; then
		echo "Downloading s3 path from ${params.commondb_source}"
		aws s3 cp --recursive ${params.commondb_source} ${workDir}/${commondbName} && ln -s ${workDir}/${commondbName} ${commondbName}
	elif [[ "${params.commondb_source}" =~ "gs" ]]; then
		echo "Downloading gs path from ${params.commondb_source}"
		gsutil cp -r ${params.commondb_source} ${workDir}/. && ln -s ${workDir}/${commondbName} ${commondbName}
	else
		echo "Downloading commondb with wget"
		wget --no-check-certificate --secure-protocol=TLSv1 -l inf -nc -nH --cut-dirs=$cutDir -R 'index.html*' -r --no-parent --directory-prefix=\$PWD/${commondbName} ${params.commondb_source}
	fi

else 
	ln -s ${params.commondb} ${commondbName}
fi


if [ "${buildBowtie2Index}" == "true" ]; then
	if [ ! -e "${bowtie2_index_dir}/${basename}.rev.1.bt2" ] ; then
    	echo "${bowtie2_index_dir}/${basename}.rev.1.bt2 Bowtie2 index not found"
    	mkdir -p $bowtie2Index && cp $genome $gtf $bowtie2Index/. && cd $bowtie2Index
    	bowtie2-build ${genome} ${basename}
    	cd ..
    	if [ "${bowtie2_index_dir}" != "" ] ; then
			mkdir -p ${bowtie2_index_dir}
			cp -R -n $bowtie2Index  ${bowtie2_index_dir}
		fi
	else 
		ln -s ${bowtie2_index_dir} $bowtie2Index
	fi
fi

if [ "${buildBowtieIndex}" == "true" ]; then
	if [ ! -e "${bowtie_index_dir}/${basename}.rev.2.ebwt" ] ; then
    	echo "${bowtie_index_dir}/${basename}.rev.2.ebwt Bowtie index not found"
    	mkdir -p $bowtieIndex && cp $genome $gtf $bowtieIndex/. && cd $bowtieIndex
    	bowtie-build ${genome} ${basename}
    	cd ..
    	if [ "${bowtie_index_dir}" != "" ] ; then
			mkdir -p ${bowtie_index_dir}
			cp -R -n $bowtieIndex  ${bowtie_index_dir}
		fi
	else 
		ln -s ${bowtie_index_dir} $bowtieIndex
	fi
fi 

if [ "${buildSTARIndex}" == "true" ]; then
	if [ ! -e "${params.star_index}/SA" ] ; then
    	echo "STAR index not found"
    	mkdir -p $starIndex 
    	STAR --runMode genomeGenerate --genomeDir $starIndex --genomeFastaFiles ${genome} --sjdbGTFfile ${gtf}
		if [ "${star_index_dir}" != "" ] ; then
			mkdir -p ${star_index_dir}
			cp -R $starIndex  ${params.star_index}
		fi
	else 
		ln -s ${params.star_index} $starIndex
	fi
fi
"""




}

//* params.gtf =  ""  //* @input
//* params.genome =  ""  //* @input
//* params.commondb =  ""  //* @input

process Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes {

input:
 path commondb
 path bowtieIndex
 path bowtie2Index
 path starIndex

output:
 path "*/${commondb2}" ,optional:true  ,emit:g256_43_commondb02_g256_46 
 path "*/${bowtieIndex2}" ,optional:true  ,emit:g256_43_bowtieIndex13_g256_46 
 path "*/${bowtie2Index2}" ,optional:true  ,emit:g256_43_bowtie2index24_g256_46 
 path "*/${starIndex2}" ,optional:true  ,emit:g256_43_starIndex35_g256_46 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
params.run_Sequential_Mapping  == "yes"

script:
(cmd1, commondb2) = pathChecker(commondb, params.commondb, "folder")
(cmd2, bowtieIndex2) = pathChecker(bowtieIndex, params.bowtie_index, "folder")
(cmd3, bowtie2Index2) = pathChecker(bowtie2Index, params.bowtie2_index, "folder")
(cmd4, starIndex2) = pathChecker(starIndex, params.star_index, "folder")
"""
$cmd1
$cmd2
$cmd3
$cmd4
"""
}

//* params.run_Adapter_Removal =   "no"   //* @dropdown @options:"yes","no" @show_settings:"Adapter_Removal"
//* @style @multicolumn:{seed_mismatches, palindrome_clip_threshold, simple_clip_threshold} @condition:{Tool_for_Adapter_Removal="trimmomatic", seed_mismatches, palindrome_clip_threshold, simple_clip_threshold}, {Tool_for_Adapter_Removal="fastx_clipper", discard_non_clipped}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 8
}
//* platform
//* platform
//* autofill

process Adapter_Trimmer_Quality_Module_Adapter_Removal {

input:
 tuple val(name), file(reads)
 val mate

output:
 tuple val(name), file("reads/*.fastq.gz")  ,emit:g257_18_reads01_g257_31 
 path "*.{fastx,trimmomatic}.log"  ,emit:g257_18_log_file10_g257_11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/trimmomatic:1.0" : "quay.io/viascientific/trimmomatic:1.0" }"


when:
(params.run_Adapter_Removal && (params.run_Adapter_Removal == "yes")) || !params.run_Adapter_Removal

script:
phred = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.phred
Tool_for_Adapter_Removal = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.Tool_for_Adapter_Removal
Adapter_Sequence = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.Adapter_Sequence
//trimmomatic_inputs
min_length = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.min_length
seed_mismatches = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.seed_mismatches
palindrome_clip_threshold = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.palindrome_clip_threshold
simple_clip_threshold = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.simple_clip_threshold

//fastx_clipper_inputs
discard_non_clipped = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.discard_non_clipped
    
remove_previous_reads = params.Adapter_Trimmer_Quality_Module_Adapter_Removal.remove_previous_reads
discard_non_clipped_text = ""
if (discard_non_clipped == "yes") {discard_non_clipped_text = "-c"}
nameAll = reads.toString()
nameArray = nameAll.split(' ')
file2 = ""
if (nameAll.contains('.gz')) {
    newName =  nameArray[0] 
    file1 =  nameArray[0]
    if (mate == "pair") {file2 =  nameArray[1] }
} 
"""
#!/usr/bin/env perl
 use List::Util qw[min max];
 use strict;
 use File::Basename;
 use Getopt::Long;
 use Pod::Usage;
 use Cwd qw();
 
runCmd("mkdir reads adapter unpaired");

open(OUT, ">adapter/adapter.fa");
my @adaps=split(/\n/,"${Adapter_Sequence}");
my \$i=1;
foreach my \$adap (@adaps)
{
 print OUT ">adapter\$i\\n\$adap\\n";
 \$i++;
}
close(OUT);

my \$quality="${phred}";
print "fastq quality: \$quality\\n";
print "tool: ${Tool_for_Adapter_Removal}\\n";

if ("${mate}" eq "pair") {
    if ("${Tool_for_Adapter_Removal}" eq "trimmomatic") {
        runCmd("trimmomatic PE -threads ${task.cpus} -phred\${quality} ${file1} ${file2} reads/${name}.1.fastq.gz unpaired/${name}.1.fastq.unpaired.gz reads/${name}.2.fastq.gz unpaired/${name}.2.fastq.unpaired.gz ILLUMINACLIP:adapter/adapter.fa:${seed_mismatches}:${palindrome_clip_threshold}:${simple_clip_threshold} MINLEN:${min_length} 2> ${name}.trimmomatic.log");
    } elsif ("${Tool_for_Adapter_Removal}" eq "fastx_clipper") {
        print "Fastx_clipper is not suitable for paired reads.";
    }
} else {
    if ("${Tool_for_Adapter_Removal}" eq "trimmomatic") {
        runCmd("trimmomatic SE -threads ${task.cpus}  -phred\${quality} ${file1} reads/${name}.fastq.gz ILLUMINACLIP:adapter/adapter.fa:${seed_mismatches}:${palindrome_clip_threshold}:${simple_clip_threshold} MINLEN:${min_length} 2> ${name}.trimmomatic.log");
    } elsif ("${Tool_for_Adapter_Removal}" eq "fastx_clipper") {
        runCmd("fastx_clipper  -Q \$quality -a ${Adapter_Sequence} -l ${min_length} ${discard_non_clipped_text} -v -i ${file1} -o reads/${name}.fastq.gz > ${name}.fastx.log");
    }
}
if ("${remove_previous_reads}" eq "true") {
    my \$currpath = Cwd::cwd();
    my @paths = (split '/', \$currpath);
    splice(@paths, -2);
    my \$workdir= join '/', @paths;
    splice(@paths, -1);
    my \$inputsdir = join '/', @paths;
    \$inputsdir .= "/work";
    print "INFO: inputs reads will be removed if they are located in the \$workdir \$inputsdir\\n";
    my @listOfFiles = `readlink -e ${file1} ${file2}`;
    foreach my \$targetFile (@listOfFiles){
        if (index(\$targetFile, \$workdir) != -1 || index(\$targetFile, \$inputsdir) != -1) {
            runCmd("rm -f \$targetFile");
            print "INFO: \$targetFile deleted.\\n";
        }
    }
}


##Subroutines
sub runCmd {
    my (\$com) = @_;
    if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
    if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process Adapter_Trimmer_Quality_Module_Adapter_Removal_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /adapter_removal_detailed_summary.tsv$/) "adapter_removal_detailed_summary/$filename"}
input:
 path logfile
 val mate

output:
 path "adapter_removal_summary.tsv"  ,emit:g257_11_outputFileTSV05_g_198 
 path "adapter_removal_detailed_summary.tsv" ,optional:true  ,emit:g257_11_outputFile11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_files;
my %tsv;
my %tsvDetail;
my %headerHash;
my %headerText;
my %headerTextDetail;

my \$i = 0;
chomp( my \$contents = `ls *.log` );

my @files = split( /[\\n]+/, \$contents );
foreach my \$file (@files) {
    \$i++;
    my \$mapOrder = "1";
    if (\$file =~ /(.*)\\.fastx\\.log/){
        \$file =~ /(.*)\\.fastx\\.log/;
        my \$mapper   = "fastx";
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );

        my \$in;
        my \$out;
        my \$tooshort;
        my \$adapteronly;
        my \$noncliped;
        my \$Nreads;

        chomp( \$in =`cat \$file | grep 'Input:' | awk '{sum+=\\\$2} END {print sum}'` );
        chomp( \$out =`cat \$file | grep 'Output:' | awk '{sum+=\\\$2} END {print sum}'` );
        chomp( \$tooshort =`cat \$file | grep 'too-short reads' | awk '{sum+=\\\$2} END {print sum}'`);
        chomp( \$adapteronly =`cat \$file | grep 'adapter-only reads' | awk '{sum+=\\\$2} END {print sum}'`);
        chomp( \$noncliped =`cat \$file | grep 'non-clipped reads.' | awk '{sum+=\\\$2} END {print sum}'`);
        chomp( \$Nreads =`cat \$file | grep 'N reads.' | awk '{sum+=\\\$2} END {print sum}'` );

        \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
        \$headerHash{\$mapOrder} = \$mapper;
        \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Adapter Removal" ];
        \$tsvDetail{\$name}{\$mapper} = [ \$in, \$tooshort, \$adapteronly, \$noncliped, \$Nreads, \$out ];
        \$headerTextDetail{\$mapOrder} = ["Total Reads","Too-short reads","Adapter-only reads","Non-clipped reads","N reads","Reads After Adapter Removal"];
    } elsif (\$file =~ /(.*)\\.trimmomatic\\.log/){
        \$file =~ /(.*)\\.trimmomatic\\.log/;
        my \$mapper   = "trimmomatic";
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );
        
        my \$in;
        my \$out;

        if ( "${mate}" eq "pair"){
            chomp( \$in =`cat \$file | grep 'Input Read Pairs:' | awk '{sum+=\\\$4} END {print sum}'` );
            chomp( \$out =`cat \$file | grep 'Input Read Pairs:' | awk '{sum+=\\\$7} END {print sum}'` );
        } else {
            chomp( \$in =`cat \$file | grep 'Input Reads:' | awk '{sum+=\\\$3} END {print sum}'` );
            chomp( \$out =`cat \$file | grep 'Input Reads:' | awk '{sum+=\\\$5} END {print sum}'` );
        }
        


        \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
        \$headerHash{\$mapOrder} = \$mapper;
        \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Adapter Removal" ];
        
    }
    
}

my @mapOrderArray = ( keys %headerHash );
my @sortedOrderArray = sort { \$a <=> \$b } @mapOrderArray;

my \$summary          = "adapter_removal_summary.tsv";
my \$detailed_summary = "adapter_removal_detailed_summary.tsv";
writeFile( \$summary,          \\%headerText,       \\%tsv );
if (%headerTextDetail){
    writeFile( \$detailed_summary, \\%headerTextDetail, \\%tsvDetail );  
}

sub writeFile {
    my \$summary    = \$_[0];
    my %headerText = %{ \$_[1] };
    my %tsv        = %{ \$_[2] };
    open( OUT, ">\$summary" );
    print OUT "Sample\\t";
    my @headArr = ();
    for my \$mapOrder (@sortedOrderArray) {
        push( @headArr, @{ \$headerText{\$mapOrder} } );
    }
    my \$headArrAll = join( "\\t", @headArr );
    print OUT "\$headArrAll\\n";

    foreach my \$name ( keys %tsv ) {
        my @rowArr = ();
        for my \$mapOrder (@sortedOrderArray) {
            push( @rowArr, @{ \$tsv{\$name}{ \$headerHash{\$mapOrder} } } );
        }
        my \$rowArrAll = join( "\\t", @rowArr );
        print OUT "\$name\\t\$rowArrAll\\n";
    }
    close(OUT);
}

"""
}

//* @style @condition:{single_or_paired_end_reads="single", barcode_pattern1,remove_duplicates_based_on_UMI}, {single_or_paired_end_reads="pair", barcode_pattern1,barcode_pattern2}


process Adapter_Trimmer_Quality_Module_UMIextract {

input:
 tuple val(name), file(reads)
 val mate

output:
 tuple val(name), file("result/*.fastq.gz")  ,emit:g257_23_reads00_g257_19 
 path "${name}.*.log"  ,emit:g257_23_log_file10_g257_24 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/fastq_preprocessing:1.0" : "quay.io/viascientific/fastq_preprocessing:1.0" }"

when:
params.run_UMIextract == "yes" 

script:
readArray = reads.toString().split(' ')
file2 = ""
file1 =  readArray[0]
if (mate == "pair") {file2 =  readArray[1]}


single_or_paired_end_reads = params.Adapter_Trimmer_Quality_Module_UMIextract.single_or_paired_end_reads
barcode_pattern1 = params.Adapter_Trimmer_Quality_Module_UMIextract.barcode_pattern1
barcode_pattern2 = params.Adapter_Trimmer_Quality_Module_UMIextract.barcode_pattern2
UMIqualityFilterThreshold = params.Adapter_Trimmer_Quality_Module_UMIextract.UMIqualityFilterThreshold
phred = params.Adapter_Trimmer_Quality_Module_UMIextract.phred
remove_duplicates_based_on_UMI = params.Adapter_Trimmer_Quality_Module_UMIextract.remove_duplicates_based_on_UMI

"""
set +e
source activate umi_tools_env 2> /dev/null || true
mkdir result
if [ "${mate}" == "pair" ]; then
umi_tools extract --bc-pattern='${barcode_pattern1}' \
                  --bc-pattern2='${barcode_pattern2}' \
                  --extract-method=regex \
                  --stdin=${file1} \
                  --stdout=result/${name}_R1.fastq.gz \
                  --read2-in=${file2} \
                  --read2-out=result/${name}_R2.fastq.gz\
				  --quality-filter-threshold=${UMIqualityFilterThreshold} \
				  --quality-encoding=phred${phred} \
				  --log=${name}.umitools.log 


else
umi_tools extract --bc-pattern='${barcode_pattern1}' \
                  --log=${name}.umitools.log \
                  --extract-method=regex \
                  --stdin ${file1} \
                  --stdout result/${name}.fastq.gz \
				  --quality-filter-threshold=${UMIqualityFilterThreshold} \
				  --quality-encoding=phred${phred}
	if [ "${remove_duplicates_based_on_UMI}" == "true" ]; then		  
        mv result/${name}.fastq.gz  result/${name}_umitools.fastq.gz && gunzip result/${name}_umitools.fastq.gz
        ## only checks last part of the underscore splitted header for UMI
        awk '(NR%4==1){name=\$1;header=\$0;len=split(name,umiAr,"_");umi=umiAr[len];} (NR%4==2){total++;if(a[umi]!=1){nondup++;a[umi]=1;  print header;print;getline; print; getline; print;}} END{print FILENAME"\\t"total"\\t"nondup > "${name}.dedup.log"}' result/${name}_umitools.fastq > result/${name}.fastq
        rm result/${name}_umitools.fastq
        gzip result/${name}.fastq
	fi			  
fi
"""

}

//* params.run_Trimmer =   "no"   //* @dropdown @options:"yes","no" @show_settings:"Trimmer"
//* @style @multicolumn:{trim_length_5prime,trim_length_3prime}, {trim_length_5prime_R1,trim_length_3prime_R1}, {trim_length_5prime_R2,trim_length_3prime_R2} @condition:{single_or_paired_end_reads="single", trim_length_5prime,trim_length_3prime}, {single_or_paired_end_reads="pair", trim_length_5prime_R1,trim_length_3prime_R1,trim_length_5prime_R2,trim_length_3prime_R2}

//* autofill
//* platform
//* platform
//* autofill

process Adapter_Trimmer_Quality_Module_Trimmer {

input:
 tuple val(name), file(reads)
 val mate

output:
 tuple val(name), file("reads/*q.gz")  ,emit:g257_19_reads00_g257_20 
 path "*.log" ,optional:true  ,emit:g257_19_log_file10_g257_21 

errorStrategy 'retry'

when:
(params.run_Trimmer && (params.run_Trimmer == "yes")) || !params.run_Trimmer

script:
phred = params.Adapter_Trimmer_Quality_Module_Trimmer.phred
single_or_paired_end_reads = params.Adapter_Trimmer_Quality_Module_Trimmer.single_or_paired_end_reads
trim_length_5prime = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_5prime
trim_length_3prime = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_3prime
trim_length_5prime_R1 = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_5prime_R1
trim_length_3prime_R1 = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_3prime_R1
trim_length_5prime_R2 = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_5prime_R2
trim_length_3prime_R2 = params.Adapter_Trimmer_Quality_Module_Trimmer.trim_length_3prime_R2
remove_previous_reads = params.Adapter_Trimmer_Quality_Module_Trimmer.remove_previous_reads



file1 =  reads[0] 
file2 = ""
if (mate == "pair") {file2 =  reads[1] }
rawFile1 = "_length_check1.fastq"
rawFile2 = "_length_check2.fastq"
"""
#!/usr/bin/env perl
 use List::Util qw[min max];
 use strict;
 use File::Basename;
 use Getopt::Long;
 use Pod::Usage; 
 use Cwd qw();
 
runCmd("mkdir reads");
runCmd("zcat ${file1} | head -n 100 > ${rawFile1}");
if ("${mate}" eq "pair") {
	runCmd("zcat ${file2} | head -n 100 > ${rawFile2}");
}
my \$file1 = "";
my \$file2 = "";
if ("${mate}" eq "pair") {
    \$file1 = "${file1}";
    \$file2 = "${file2}";
    my \$trim1 = "${trim_length_5prime_R1}:${trim_length_3prime_R1}";
    my \$trim2 = "${trim_length_5prime_R2}:${trim_length_3prime_R2}";
    my \$len=getLength("${rawFile1}");
    print "length of \$file1: \$len\\n";
    trimFiles(\$file1, \$trim1, \$len);
    my \$len=getLength("${rawFile2}");
    print "INFO: length of \$file2: \$len\\n";
    trimFiles(\$file2, \$trim2, \$len);
} else {
    \$file1 = "${file1}";
    my \$trim1 = "${trim_length_5prime}:${trim_length_3prime}";
    my \$len=getLength("${rawFile1}");
    print "INFO: length of file1: \$len\\n";
    trimFiles(\$file1, \$trim1, \$len);
}
if ("${remove_previous_reads}" eq "true") {
    my \$currpath = Cwd::cwd();
    my @paths = (split '/', \$currpath);
    splice(@paths, -2);
    my \$workdir= join '/', @paths;
    splice(@paths, -1);
    my \$inputsdir= join '/', @paths;
    \$inputsdir .= "/inputs";
    print "INFO: inputs reads will be removed if they are located in the workdir inputsdir\\n";
    my @listOfFiles = `readlink -e ${file1} ${file2}`;
    foreach my \$targetFile (@listOfFiles){
        if (index(\$targetFile, \$workdir) != -1 || index(\$targetFile, \$inputsdir) != -1) {
            runCmd("rm -f \$targetFile");
            print "INFO: \$targetFile deleted.\\n";
        }
    }
}



sub trimFiles
{
  my (\$file, \$trim, \$len)=@_;
    my @nts=split(/[,:\\s\\t]+/,\$trim);
    my \$inpfile="";
    my \$com="";
    my \$i=1;
    my \$outfile="";
    my \$param="";
    my \$quality="-Q${phred}";

    if (scalar(@nts)==2)
    {
      \$param = "-f ".(\$nts[0]+1) if (exists(\$nts[0]) && \$nts[0] >= 0 );
      \$param .= " -l ".(\$len-\$nts[1]) if (exists(\$nts[0]) && \$nts[1] > 0 );
      \$outfile="reads/\$file";  
      \$com="gunzip -c \$file | fastx_trimmer \$quality -v \$param -z -o \$outfile  > ${name}.fastx_trimmer.log" if ((exists(\$nts[0]) && \$nts[0] > 0) || (exists(\$nts[0]) && \$nts[1] > 0 ));
      print "INFO: \$com\\n";
      if (\$com eq ""){
          print "INFO: Trimmer skipped for \$file \\n";
          runCmd("mv \$file reads/.");
      } else {
          runCmd("\$com");
          print "INFO: Trimmer executed for \$file \\n";
      }
    }

    
}


sub getLength
{
   my (\$filename)=@_;
   open (IN, \$filename);
   my \$j=1;
   my \$len=0;
   while(my \$line=<IN>)
   {
     chomp(\$line);
     if (\$j >50) { last;}
     if (\$j%4==0)
     {
        \$len=length(\$line);
     }
     \$j++;
   }
   close(IN);
   return \$len;
}

sub runCmd {
    my (\$com) = @_;
    if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
    if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}

"""

}


process Adapter_Trimmer_Quality_Module_Trimmer_Removal_Summary {

input:
 path logfile
 val mate

output:
 path "trimmer_summary.tsv"  ,emit:g257_21_outputFileTSV06_g_198 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_files;
my %tsv;
my %tsvDetail;
my %headerHash;
my %headerText;
my %headerTextDetail;

my \$i = 0;
chomp( my \$contents = `ls *.log` );

my @files = split( /[\\n]+/, \$contents );
foreach my \$file (@files) {
    \$i++;
    my \$mapOrder = "1";
    if (\$file =~ /(.*)\\.fastx_trimmer\\.log/){
        \$file =~ /(.*)\\.fastx_trimmer\\.log/;
        my \$mapper   = "fastx_trimmer";
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );
        my \$in;
        my \$out;
        chomp( \$in =`cat \$file | grep 'Input:' | awk '{sum+=\\\$2} END {print sum}'` );
        chomp( \$out =`cat \$file | grep 'Output:' | awk '{sum+=\\\$2} END {print sum}'` );

        \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
        \$headerHash{\$mapOrder} = \$mapper;
        \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Trimmer" ];
    }
}

my @mapOrderArray = ( keys %headerHash );
my @sortedOrderArray = sort { \$a <=> \$b } @mapOrderArray;

my \$summary          = "trimmer_summary.tsv";
writeFile( \$summary,          \\%headerText,       \\%tsv );

sub writeFile {
    my \$summary    = \$_[0];
    my %headerText = %{ \$_[1] };
    my %tsv        = %{ \$_[2] };
    open( OUT, ">\$summary" );
    print OUT "Sample\\t";
    my @headArr = ();
    for my \$mapOrder (@sortedOrderArray) {
        push( @headArr, @{ \$headerText{\$mapOrder} } );
    }
    my \$headArrAll = join( "\\t", @headArr );
    print OUT "\$headArrAll\\n";

    foreach my \$name ( keys %tsv ) {
        my @rowArr = ();
        for my \$mapOrder (@sortedOrderArray) {
            push( @rowArr, @{ \$tsv{\$name}{ \$headerHash{\$mapOrder} } } );
        }
        my \$rowArrAll = join( "\\t", @rowArr );
        print OUT "\$name\\t\$rowArrAll\\n";
    }
    close(OUT);
}

"""
}

//* params.run_Quality_Filtering =   "no"   //* @dropdown @options:"yes","no" @show_settings:"Quality_Filtering"
//* @style @multicolumn:{window_size,required_quality}, {leading,trailing,minlen}, {minQuality,minPercent} @condition:{tool="trimmomatic", minlen, trailing, leading, required_quality_for_window_trimming, window_size}, {tool="fastx", minQuality, minPercent}

//* autofill
//* platform
//* platform
//* autofill

process Adapter_Trimmer_Quality_Module_Quality_Filtering {

input:
 tuple val(name), file(reads)
 val mate

output:
 tuple val(name), file("reads/*.gz")  ,emit:g257_20_reads00_g256_46 
 path "*.{fastx,trimmomatic}_quality.log" ,optional:true  ,emit:g257_20_log_file10_g257_16 

when:
(params.run_Quality_Filtering && (params.run_Quality_Filtering == "yes")) || !params.run_Quality_Filtering    

script:
tool = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.tool
phred = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.phred
window_size = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.window_size
required_quality_for_window_trimming = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.required_quality_for_window_trimming
leading = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.leading
trailing = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.trailing
minlen = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.minlen


// fastx parameters
minQuality = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.minQuality
minPercent = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.minPercent

remove_previous_reads = params.Adapter_Trimmer_Quality_Module_Quality_Filtering.remove_previous_reads

nameAll = reads.toString()
nameArray = nameAll.split(' ')
file2 ="";
if (nameAll.contains('.gz')) {
    file1 =  nameArray[0] 
    if (mate == "pair") {file2 =  nameArray[1]}
} 
"""
#!/usr/bin/env perl
 use List::Util qw[min max];
 use strict;
 use File::Basename;
 use Getopt::Long;
 use Pod::Usage; 
 use Cwd qw();
 
runCmd("mkdir reads unpaired");
my \$param = "SLIDINGWINDOW:"."${window_size}".":"."${required_quality_for_window_trimming}";
\$param.=" LEADING:"."${leading}";
\$param.=" TRAILING:"."${trailing}";
\$param.=" MINLEN:"."${minlen}";

my \$quality="${phred}";

print "INFO: fastq quality: \$quality\\n";
     
if ("${tool}" eq "trimmomatic") {
    if ("${mate}" eq "pair") {
        runCmd("trimmomatic PE -phred\${quality} ${file1} ${file2} reads/${name}.1.fastq.gz unpaired/${name}.1.fastq.unpaired.gz reads/${name}.2.fastq.gz unpaired/${name}.2.fastq.unpaired.gz \$param 2> ${name}.trimmomatic_quality.log");
    } else {
        runCmd("trimmomatic SE -phred\${quality} ${file1} reads/${name}.fastq.gz \$param 2> ${name}.trimmomatic_quality.log");
    }
} elsif ("${tool}" eq "fastx") {
    if ("${mate}" eq "pair") {
        print("WARNING: Fastx option is not suitable for paired reads. This step will be skipped.");
        runCmd("mv ${file1} ${file2} reads/.");
    } else {
        runCmd("fastq_quality_filter  -Q \$quality -q ${minQuality} -p ${minPercent} -v -i ${file1} -o reads/${name}.fastq.gz > ${name}.fastx_quality.log");
    }
}
if ("${remove_previous_reads}" eq "true") {
    my \$currpath = Cwd::cwd();
    my @paths = (split '/', \$currpath);
    splice(@paths, -2);
    my \$workdir= join '/', @paths;
    splice(@paths, -1);
    my \$inputsdir= join '/', @paths;
    \$inputsdir .= "/inputs";
    print "INFO: inputs reads will be removed if they are located in the workdir inputsdir\\n";
    my @listOfFiles = `readlink -e ${file1} ${file2}`;
    foreach my \$targetFile (@listOfFiles){
        if (index(\$targetFile, \$workdir) != -1 || index(\$targetFile, \$inputsdir) != -1) {
            runCmd("rm -f \$targetFile");
            print "INFO: \$targetFile deleted.\\n";
        }
    }
}

##Subroutines
sub runCmd {
    my (\$com) = @_;
    if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
    if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}


"""

}

//* params.bowtie_index =  ""  //* @input
//* params.bowtie2_index =  ""  //* @input
//* params.star_index =  ""  //* @input

//both bowtie and bowtie2 indexes located in same path
bowtieIndexes = [rRNA:  "commondb/rRNA/rRNA", ercc:  "commondb/ercc/ercc", miRNA: "commondb/miRNA/miRNA", tRNA:  "commondb/tRNA/tRNA", piRNA: "commondb/piRNA/piRNA", snRNA: "commondb/snRNA/snRNA", rmsk:  "commondb/rmsk/rmsk"]
genomeIndexes = [bowtie: "BowtieIndex", bowtie2: "Bowtie2Index", STAR: "STARIndex"]


//_nucleicAcidType="dna" should be defined in the autofill section of pipeline header in case dna is used.
_select_sequence = params.Sequential_Mapping_Module_Sequential_Mapping._select_sequence
index_directory = params.Sequential_Mapping_Module_Sequential_Mapping.index_directory
name_of_the_index_file = params.Sequential_Mapping_Module_Sequential_Mapping.name_of_the_index_file
_aligner = params.Sequential_Mapping_Module_Sequential_Mapping._aligner
aligner_Parameters = params.Sequential_Mapping_Module_Sequential_Mapping.aligner_Parameters
description = params.Sequential_Mapping_Module_Sequential_Mapping.description
filter_Out = params.Sequential_Mapping_Module_Sequential_Mapping.filter_Out
sense_antisense = params.Sequential_Mapping_Module_Sequential_Mapping.sense_antisense

desc_all=[]
description.eachWithIndex() {param,i -> 
    if (param.isEmpty()){
        desc_all[i] = name_of_the_index_file[i]
    }  else {
        desc_all[i] = param.replaceAll("[ |.|;]", "_")
    }
}
custom_index=[]
index_directory.eachWithIndex() {param,i -> 
    if (_select_sequence[i] == "genome"){
        custom_index[i] = genomeIndexes[_aligner[i]]
    }else if (_select_sequence[i] == "custom"){
        custom_index[i] = param+"/"+name_of_the_index_file[i]
    }else {
        custom_index[i] = bowtieIndexes[_select_sequence[i]]
    }
}

selectSequenceList = []
mapList = []
paramList = []
alignerList = []
filterList = []
indexList = []
senseList = []

//concat default mapping and custom mapping
mapList = (desc_all) 
paramList = (aligner_Parameters)
alignerList = (_aligner)
filterList = (filter_Out)
indexList = (custom_index)
senseList = (sense_antisense)
selectSequenceList = (_select_sequence)

mappingList = mapList.join(" ") // convert into space separated format in order to use in bash for loop
paramsList = paramList.join(",") // convert into comma separated format in order to use in as array in bash
alignersList = alignerList.join(",") 
filtersList = filterList.join(",") 
indexesList = indexList.join(",") 
senseList = senseList.join(",")
selectSequencesList = selectSequenceList.join(",")

//* @style @condition:{remove_duplicates="yes",remove_duplicates_based_on_UMI_after_mapping},{remove_duplicates="no"},{_select_sequence="custom", index_directory,name_of_the_index_file,description,_aligner,aligner_Parameters,filter_Out,sense_antisense},{_select_sequence=("rRNA","ercc","miRNA","tRNA","piRNA","snRNA","rmsk","genome"),_aligner,aligner_Parameters,filter_Out,sense_antisense}  @array:{_select_sequence,_select_sequence, index_directory,name_of_the_index_file,_aligner,aligner_Parameters,filter_Out,sense_antisense,description} @multicolumn:{_select_sequence,_select_sequence,index_directory,name_of_the_index_file,_aligner,aligner_Parameters,filter_Out, sense_antisense, description},{remove_duplicates,remove_duplicates_based_on_UMI_after_mapping}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 20
}
//* platform
//* platform
//* autofill

process Sequential_Mapping_Module_Sequential_Mapping {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /bowfiles\/.?.*$/) "sequential_mapping/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*\/.*_sorted.bam$/) "sequential_mapping/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*\/.*_sorted.bam.bai$/) "sequential_mapping/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*\/.*_duplicates_stats.log$/) "sequential_mapping/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*\/.*.bw$/) "sequential_mapping/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*\/.*.(out|tab)$/) "sequential_mapping/$filename"}
input:
 tuple val(name), file(reads)
 val mate
 path commondb
 path bowtie_index
 path bowtie2_index
 path star_index

output:
 tuple val(name), file("final_reads/*.gz")  ,emit:g256_46_reads01_g250_26 
 tuple val(name), file("bowfiles/?*") ,optional:true  ,emit:g256_46_bowfiles10_g256_26 
 path "*/*_sorted.bam" ,optional:true  ,emit:g256_46_bam_file20_g256_44 
 path "*/*_sorted.bam.bai" ,optional:true  ,emit:g256_46_bam_index31_g256_44 
 val filtersList  ,emit:g256_46_filter42_g256_26 
 path "*/*_sorted.dedup.bam" ,optional:true  ,emit:g256_46_bam_file50_g256_45 
 path "*/*_sorted.dedup.bam.bai" ,optional:true  ,emit:g256_46_bam_index61_g256_45 
 path "*/*_duplicates_stats.log" ,optional:true  ,emit:g256_46_log_file70_g256_30 
 path "*/*.bw" ,optional:true  ,emit:g256_46_bigWig_file88 
 path "*/*.{out,tab}" ,optional:true  ,emit:g256_46_outputFile99 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/sequential_mapping:1.0" : "quay.io/viascientific/sequential_mapping:1.0" }"

when:
params.run_Sequential_Mapping == "yes"

script:
nameAll = reads.toString()
nameArray = nameAll.split(' ')
file2 = ""
file1 =  nameArray[0] 
if (mate == "pair") {file2 =  nameArray[1]}


remove_duplicates = params.Sequential_Mapping_Module_Sequential_Mapping.remove_duplicates
remove_duplicates_based_on_UMI_after_mapping = params.Sequential_Mapping_Module_Sequential_Mapping.remove_duplicates_based_on_UMI_after_mapping
create_bigWig = params.Sequential_Mapping_Module_Sequential_Mapping.create_bigWig
remove_previous_reads = params.Sequential_Mapping_Module_Sequential_Mapping.remove_previous_reads

"""
mkdir reads final_reads bowfiles
workflowWorkDir=\$(cd ../../ && pwd)
if [ -n "${mappingList}" ]; then
    #rename files to standart format
    if [ "${mate}" == "pair" ]; then
    	filename="$file1" && [ ! "\${filename##*.}" = "gz" ] && gzip "$file1" && mv ${file1}.gz ${name}.1.fastq.gz 2>/dev/null || true
    	filename="$file2" && [ ! "\${filename##*.}" = "gz" ] && gzip "$file2" && mv ${file2}.gz ${name}.2.fastq.gz 2>/dev/null || true
        mv $file1 ${name}.1.fastq.gz 2>/dev/null || true
        mv $file2 ${name}.2.fastq.gz 2>/dev/null || true
        mv ${name}.1.fastq.gz ${name}.2.fastq.gz reads/.
    else
    	filename="$file1" && [ ! "\${filename##*.}" = "gz" ] && gzip "$file1" && mv ${file1}.gz ${name}.fastq.gz 2>/dev/null || true
        mv $file1 ${name}.fastq.gz 2>/dev/null || true
        mv ${name}.fastq.gz reads/.
    fi
    #sequential mapping
    k=0
    prev="reads"
    IFS=',' read -r -a selectSeqListAr <<< "${selectSequencesList}"
    IFS=',' read -r -a paramsListAr <<< "${paramsList}" #create comma separated array 
    IFS=',' read -r -a filtersListAr <<< "${filtersList}"
    IFS=',' read -r -a indexesListAr <<< "${indexesList}"
    IFS=',' read -r -a alignersListAr <<< "${alignersList}"
    IFS=',' read -r -a senseListAr <<< "${senseList}"
    wrkDir=\$(pwd)
    startDir=\$(pwd)
    for rna_set in ${mappingList}
    do
        k=\$((k + 1))
        printf -v k2 "%02d" "\$k" #turn into two digit format
        mkdir -p \${rna_set}/unmapped
        cd \$rna_set
        ## create link of the target file to prevent "too many symlinks error"
        for r in \${startDir}/\${prev}/*; do
            targetRead=\$(readlink -e \$r)
            rname=\$(basename \$r)
            echo "INFO: ln -s \$targetRead \$rname"
            ln -s \$targetRead \$rname
        done
        basename=""
        genomeDir="\${startDir}/\${indexesListAr[\$k-1]}"
        
        if [[ \${indexesListAr[\$k-1]} == s3* ]]; then
        	s3dir=\$(echo \${indexesListAr[\$k-1]} | sed 's|\\(.*\\)/.*|\\1|' | sed 's![^/]\$!&/!')
        	s3file=\$(echo \${indexesListAr[\$k-1]} | sed 's|.*\\/||')
        	# Remove fa/fasta suffix if it exists
        	s3file="\${s3file%.fa}"
        	s3file="\${s3file%.fasta}"
        	echo "INFO: s3dir: \$s3dir" 
        	echo "INFO: s3file: \$s3file" 
        	echo "INFO: rna_set: \$rna_set" 
        	aws s3 cp --recursive \${s3dir} \${startDir}/custom_seqs/\${rna_set}
        	genomeDir="\${startDir}/custom_seqs/\${rna_set}"
        	indexesListAr[\$k-1]="\${startDir}/custom_seqs/\${rna_set}/\${s3file}"
        fi
        
        if [ "\${selectSeqListAr[\$k-1]}" == "genome" ]; then
        	wrkDir="\${startDir}"
        	if [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
        		basename="/\$(basename \${startDir}/\${indexesListAr[\$k-1]}/*.rev.1.ebwt | cut -d. -f1)"
        	elif [ "\${alignersListAr[\$k-1]}" == "bowtie2" ]; then
        		basename="/\$(basename \${startDir}/\${indexesListAr[\$k-1]}/*.rev.1.bt2 | cut -d. -f1)"
        	elif [ "\${alignersListAr[\$k-1]}" == "STAR" ]; then
        		basename="/\$(basename \${startDir}/\${indexesListAr[\$k-1]}/*.gtf | cut -d. -f1)"
        	fi
        elif [ "\${selectSeqListAr[\$k-1]}" == "custom" ] ; then
        	wrkDir=""
        else
        	wrkDir="\${startDir}"
        fi
        echo "INFO: basename: \$basename"
        echo "INFO: genomeDir: \$genomeDir"
        echo "INFO: check bowtie index: \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.rev.1.ebwt"
        echo "INFO: check bowtie2 index: \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.bt2"
        echo "INFO: check star index: \${genomeDir}/SAindex"
        if [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.rev.1.ebwt" -o -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.bt2" -o  -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fa"  -o  -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fasta"  -o  -e "\${genomeDir}/SAindex" ]; then
            if [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fa" ] ; then
                fasta=\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fa
            elif [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fasta" ] ; then
                fasta=\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fasta
            fi
            echo "INFO: fasta: \$fasta"
            if [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.bt2" -a "\${alignersListAr[\$k-1]}" == "bowtie2" ] ; then
                echo "INFO: \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.bt2 Bowtie2 index found."
            elif [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.ebwt" -a "\${alignersListAr[\$k-1]}" == "bowtie" ] ; then
                echo "INFO: \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.1.ebwt Bowtie index found."
            elif [ -e "\$genomeDir/SAindex" -a "\${alignersListAr[\$k-1]}" == "STAR" ] ; then
                echo "INFO: \$genomeDir/SAindex STAR index found."
            elif [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fa" -o  -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.fasta" ] ; then
                if [ "\${alignersListAr[\$k-1]}" == "bowtie2" ]; then
                    bowtie2-build \$fasta \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}
                elif [ "\${alignersListAr[\$k-1]}" == "STAR" ]; then
                    if [ -e "\${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.gtf" ]; then
                        STAR --runMode genomeGenerate --genomeDir \$genomeDir --genomeFastaFiles \$fasta --sjdbGTFfile \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.gtf --genomeSAindexNbases 5
                    else
                        echo "WARNING: \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}.gtf not found. STAR index is not generated."
                    fi
                elif [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
                    bowtie-build \$fasta \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}
                fi
            fi
                
            if [ "${mate}" == "pair" ]; then
                if [ "\${alignersListAr[\$k-1]}" == "bowtie2" ]; then
                    bowtie2 \${paramsListAr[\$k-1]} -x \${wrkDir}/\${indexesListAr[\$k-1]}\${basename} --no-unal --un-conc-gz unmapped/${name}.unmapped.fastq.gz -1 ${name}.1.fastq.gz -2 ${name}.2.fastq.gz --al-conc-gz ${name}.fq.mapped.gz -S \${rna_set}_${name}_alignment.sam 2>&1 | tee \${k2}_${name}.bow_\${rna_set}
                    mv unmapped/${name}.unmapped.fastq.1.gz unmapped/${name}.unmapped.1.fastq.gz
                    mv unmapped/${name}.unmapped.fastq.2.gz unmapped/${name}.unmapped.2.fastq.gz
                    samtools view -bT \${fasta} \${rna_set}_${name}_alignment.sam > \${rna_set}_${name}_alignment.bam && rm -f \${rna_set}_${name}_alignment.sam
                elif [ "\${alignersListAr[\$k-1]}" == "STAR" ]; then
                    STAR \${paramsListAr[\$k-1]}  --genomeDir \$genomeDir --readFilesCommand zcat --readFilesIn ${name}.1.fastq.gz ${name}.2.fastq.gz --outSAMtype BAM SortedByCoordinate  --outFileNamePrefix ${name}.star --outReadsUnmapped Fastx
                    mv ${name}.starAligned.sortedByCoord.out.bam \${rna_set}_${name}_alignment.bam
                    mv ${name}.starUnmapped.out.mate1 unmapped/${name}.unmapped.1.fastq
                    mv ${name}.starUnmapped.out.mate2 unmapped/${name}.unmapped.2.fastq
                    mv ${name}.starLog.final.out \${k2}_${name}.star_\${rna_set}
                    gzip unmapped/${name}.unmapped.1.fastq unmapped/${name}.unmapped.2.fastq
                elif [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
                	gunzip -c ${name}.1.fastq.gz > ${name}.1.fastq
                	gunzip -c ${name}.2.fastq.gz > ${name}.2.fastq
                    bowtie \${paramsListAr[\$k-1]}   \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}  --un  unmapped/${name}.unmapped.fastq -1 ${name}.1.fastq -2 ${name}.2.fastq -S  \${rna_set}_${name}_alignment.sam 2>&1 | tee \${k2}_${name}.bow1_\${rna_set}  
                    rm ${name}.1.fastq ${name}.2.fastq
                    mv unmapped/${name}.unmapped_1.fastq unmapped/${name}.unmapped.1.fastq
                    mv unmapped/${name}.unmapped_2.fastq unmapped/${name}.unmapped.2.fastq
                    gzip unmapped/${name}.unmapped.1.fastq unmapped/${name}.unmapped.2.fastq
                    samtools view -bT \${fasta} \${rna_set}_${name}_alignment.sam > \${rna_set}_${name}_alignment.bam && rm -f \${rna_set}_${name}_alignment.sam
                fi
            else
                if [ "\${alignersListAr[\$k-1]}" == "bowtie2" ]; then
                    bowtie2 \${paramsListAr[\$k-1]} -x \${wrkDir}/\${indexesListAr[\$k-1]}\${basename} --no-unal --un-gz unmapped/${name}.unmapped.fastq.gz -U ${name}.fastq.gz --al-gz ${name}.fq.mapped.gz -S \${rna_set}_${name}_alignment.sam 2>&1 | tee \${k2}_${name}.bow_\${rna_set}  
                	samtools view -bT \${fasta} \${rna_set}_${name}_alignment.sam > \${rna_set}_${name}_alignment.bam && rm -f \${rna_set}_${name}_alignment.sam
                elif [ "\${alignersListAr[\$k-1]}" == "STAR" ]; then
                    STAR \${paramsListAr[\$k-1]}  --genomeDir \$genomeDir --readFilesCommand zcat --readFilesIn ${name}.fastq.gz --outSAMtype BAM SortedByCoordinate  --outFileNamePrefix ${name}.star --outReadsUnmapped Fastx
                    mv ${name}.starAligned.sortedByCoord.out.bam \${rna_set}_${name}_alignment.bam
                    mv ${name}.starUnmapped.out.mate1 unmapped/${name}.unmapped.fastq
                    mv ${name}.starLog.final.out \${k2}_${name}.star_\${rna_set}
                    gzip unmapped/${name}.unmapped.fastq
                elif [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
                	gunzip -c ${name}.fastq.gz > ${name}.fastq
                    bowtie \${paramsListAr[\$k-1]}  \${wrkDir}/\${indexesListAr[\$k-1]}\${basename}  --un  unmapped/${name}.unmapped.fastq  ${name}.fastq  -S \${rna_set}_${name}_alignment.sam 2>&1 | tee \${k2}_${name}.bow1_\${rna_set}  
                    gzip unmapped/${name}.unmapped.fastq
                    rm  ${name}.fastq
                    samtools view -bT \${fasta} \${rna_set}_${name}_alignment.sam > \${rna_set}_${name}_alignment.bam && rm -f \${rna_set}_${name}_alignment.sam
                fi
            fi
            
            
            if [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
                mv \${rna_set}_${name}_alignment.bam \${rna_set}_${name}_tmp0.bam
                echo "INFO: samtools view -F 0x04 -b \${rna_set}_${name}_tmp0.bam > \${rna_set}_${name}_alignment.bam"
                samtools view -F 0x04 -b \${rna_set}_${name}_tmp0.bam > \${rna_set}_${name}_alignment.bam  # Remove unmapped reads
                if [ "${mate}" == "pair" ]; then
                    echo "# unique mapped reads: \$(samtools view -f 0x40 -F 0x4 -q 255 \${rna_set}_${name}_alignment.bam | cut -f 1 | sort -T '.' | uniq | wc -l)" >> \${k2}_${name}.bow1_\${rna_set}
                else
                    echo "# unique mapped reads: \$(samtools view -F 0x40 -q 255 \${rna_set}_${name}_alignment.bam | cut -f 1 | sort -T '.' | uniq | wc -l)" >> \${k2}_${name}.bow1_\${rna_set}
                fi
            fi
            if [ "${mate}" == "pair" ]; then
                mv \${rna_set}_${name}_alignment.bam \${rna_set}_${name}_alignment.tmp1.bam
                echo "INFO: samtools sort -n -o \${rna_set}_${name}_alignment.tmp2 \${rna_set}_${name}_alignment.tmp1.bam"
                samtools sort -n -o \${rna_set}_${name}_alignment.tmp2.bam \${rna_set}_${name}_alignment.tmp1.bam 
                echo "INFO: samtools view -bf 0x02 \${rna_set}_${name}_alignment.tmp2.bam >\${rna_set}_${name}_alignment.bam"
                samtools view -bf 0x02 \${rna_set}_${name}_alignment.tmp2.bam >\${rna_set}_${name}_alignment.bam
                rm \${rna_set}_${name}_alignment.tmp1.bam \${rna_set}_${name}_alignment.tmp2.bam
            fi
            echo "INFO: samtools sort -o \${rna_set}@${name}_sorted.bam \${rna_set}_${name}_alignment.bam"
            samtools sort -o \${rna_set}@${name}_sorted.bam \${rna_set}_${name}_alignment.bam 
            echo "INFO: samtools index \${rna_set}@${name}_sorted.bam"
            samtools index \${rna_set}@${name}_sorted.bam
            
            if [ "${create_bigWig}" == "yes" ]; then
				echo "INFO: creating genome.sizes file"
				cat \$fasta | awk '\$0 ~ ">" {print c; c=0;printf substr(\$0,2,100) "\\t"; } \$0 !~ ">" {c+=length(\$0);} END { print c; }' > \${rna_set}.chrom.sizes && sed -i '1{/^\$/d}' \${rna_set}.chrom.sizes
				echo "INFO: creating bigWig file"
				bedtools genomecov -split -bg -ibam \${rna_set}@${name}_sorted.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}.bg && [ -s "\${rna_set}@${name}.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}.bg \${rna_set}.chrom.sizes \${rna_set}@${name}.bw 
			fi
			
             # split sense and antisense bam files. 
            if [ "\${senseListAr[\$k-1]}" == "Yes" ]; then
                if [ "${mate}" == "pair" ]; then
                    echo "INFO: paired end sense antisense separation"
                	samtools view -f 65 -b \${rna_set}@${name}_sorted.bam >\${rna_set}@${name}_forward_sorted.bam
	                samtools index \${rna_set}@${name}_forward_sorted.bam
	                samtools view -F 16 -b \${rna_set}@${name}_forward_sorted.bam >\${rna_set}@${name}_sense_sorted.bam
	                samtools index \${rna_set}@${name}_sense_sorted.bam
	                samtools view -f 16 -b \${rna_set}@${name}_forward_sorted.bam >\${rna_set}@${name}_antisense_sorted.bam
	                samtools index \${rna_set}@${name}_antisense_sorted.bam
                else
	                echo "INFO: single end sense antisense separation"
	                samtools view -F 16 -b \${rna_set}@${name}_sorted.bam >\${rna_set}@${name}_sense_sorted.bam
	                samtools index \${rna_set}@${name}_sense_sorted.bam
	                samtools view -f 16 -b \${rna_set}@${name}_sorted.bam >\${rna_set}@${name}_antisense_sorted.bam
	                samtools index \${rna_set}@${name}_antisense_sorted.bam
                fi
                if [ "${create_bigWig}" == "yes" ]; then
					echo "INFO: creating bigWig file for sense antisense bam"
					bedtools genomecov -split -bg -ibam \${rna_set}@${name}_sense_sorted.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}_sense.bg && [ -s "\${rna_set}@${name}_sense.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}_sense.bg \${rna_set}.chrom.sizes \${rna_set}@${name}_sense.bw 
					bedtools genomecov -split -bg -ibam \${rna_set}@${name}_antisense_sorted.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}_antisense.bg && [ -s "\${rna_set}@${name}_antisense.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}_antisense.bg \${rna_set}.chrom.sizes \${rna_set}@${name}_antisense.bw 
				fi
            fi
            
            
            
            if [ "${remove_duplicates}" == "yes" ]; then
                ## check read header whether they have UMI tags which are separated with underscore.(eg. NS5HGY:2:11_GTATAACCTT)
                umiCheck=\$(samtools view \${rna_set}@${name}_sorted.bam |head -n 1 | awk 'BEGIN {FS="\\t"}; {print \$1}' | awk 'BEGIN {FS=":"}; \$NF ~ /_/ {print \$NF}')
                
                # based on remove_duplicates_based_on_UMI_after_mapping
                if [ "${remove_duplicates_based_on_UMI_after_mapping}" == "yes" -a ! -z "\$umiCheck" ]; then
                    echo "INFO: umi_mark_duplicates.py will be executed for removing duplicates from bam file"
                    echo "python umi_mark_duplicates.py -f \${rna_set}@${name}_sorted.bam -p 4"
                    python umi_mark_duplicates.py -f \${rna_set}@${name}_sorted.bam -p 4
                else
                    echo "INFO: Picard MarkDuplicates will be executed for removing duplicates from bam file"
                    if [ "${remove_duplicates_based_on_UMI_after_mapping}" == "yes"  ]; then
                        echo "WARNING: Read header have no UMI tags which are separated with underscore. Picard MarkDuplicates will be executed to remove duplicates from alignment file (bam) instead of remove_duplicates_based_on_UMI_after_mapping."
                    fi
                    echo "INFO: picard MarkDuplicates OUTPUT=\${rna_set}@${name}_sorted.deumi.sorted.bam METRICS_FILE=${name}_picard_PCR_duplicates.log  VALIDATION_STRINGENCY=LENIENT REMOVE_DUPLICATES=false INPUT=\${rna_set}@${name}_sorted.bam"
                    picard MarkDuplicates OUTPUT=\${rna_set}@${name}_sorted.deumi.sorted.bam METRICS_FILE=${name}_picard_PCR_duplicates.log  VALIDATION_STRINGENCY=LENIENT REMOVE_DUPLICATES=false INPUT=\${rna_set}@${name}_sorted.bam 
                fi
                #get duplicates stats (read the sam flags)
                samtools flagstat \${rna_set}@${name}_sorted.deumi.sorted.bam > \${k2}@\${rna_set}@${name}_duplicates_stats.log
                #remove alignments marked as duplicates
                samtools view -b -F 0x400 \${rna_set}@${name}_sorted.deumi.sorted.bam > \${rna_set}@${name}_sorted.deumi.sorted.bam.x_dup
                #sort deduplicated files by chrom pos
                echo "INFO: samtools sort -o \${rna_set}@${name}_sorted.dedup.bam \${rna_set}@${name}_sorted.deumi.sorted.bam.x_dup"
                samtools sort -o \${rna_set}@${name}_sorted.dedup.bam \${rna_set}@${name}_sorted.deumi.sorted.bam.x_dup 
                samtools index \${rna_set}@${name}_sorted.dedup.bam
                #get flagstat after dedup
                echo "##After Deduplication##" >> \${k2}@\${rna_set}@${name}_duplicates_stats.log
                samtools flagstat \${rna_set}@${name}_sorted.dedup.bam >> \${k2}@\${rna_set}@${name}_duplicates_stats.log
                if [ "${create_bigWig}" == "yes" ]; then
					echo "INFO: creating bigWig file for dedup bam"
					bedtools genomecov -split -bg -ibam \${rna_set}@${name}_sorted.dedup.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}_dedup.bg && [ -s "\${rna_set}@${name}_dedup.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}_dedup.bg \${rna_set}.chrom.sizes \${rna_set}@${name}_dedup.bw 
				fi
                
                # split sense and antisense bam files. 
	            if [ "\${senseListAr[\$k-1]}" == "Yes" ]; then
	                if [ "${mate}" == "pair" ]; then
	                    echo "INFO: paired end sense antisense separation"
	                	samtools view -f 65 -b \${rna_set}@${name}_sorted.dedup.bam >\${rna_set}@${name}_forward_sorted.dedup.bam
		                samtools index \${rna_set}@${name}_forward_sorted.dedup.bam
		                samtools view -F 16 -b \${rna_set}@${name}_forward_sorted.dedup.bam>\${rna_set}@${name}_sense_sorted.dedup.bam
		                samtools index \${rna_set}@${name}_sense_sorted.dedup.bam
		                samtools view -f 16 -b \${rna_set}@${name}_forward_sorted.dedup.bam >\${rna_set}@${name}_antisense_sorted.dedup.bam
		                samtools index \${rna_set}@${name}_antisense_sorted.dedup.bam
	                else
		                echo "INFO: single end sense antisense separation"
		                samtools view -F 16 -b \${rna_set}@${name}_sorted.dedup.bam >\${rna_set}@${name}_sense_sorted.dedup.bam
		                samtools index \${rna_set}@${name}_sense_sorted.dedup.bam
		                samtools view -f 16 -b \${rna_set}@${name}_sorted.dedup.bam >\${rna_set}@${name}_antisense_sorted.dedup.bam
		                samtools index \${rna_set}@${name}_antisense_sorted.dedup.bam
	                fi
	                if [ "${create_bigWig}" == "yes" ]; then
						echo "INFO: creating bigWig file for sense antisense bam"
						bedtools genomecov -split -bg -ibam \${rna_set}@${name}_sense_sorted.dedup.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}_sense_sorted.dedup.bg && [ -s "\${rna_set}@${name}_sense_sorted.dedup.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}_sense_sorted.dedup.bg \${rna_set}.chrom.sizes \${rna_set}@${name}_sense_sorted.dedup.bw
						bedtools genomecov -split -bg -ibam \${rna_set}@${name}_antisense_sorted.dedup.bam -g \${rna_set}.chrom.sizes > \${rna_set}@${name}_antisense_sorted.dedup.bg && [ -s "\${rna_set}@${name}_antisense_sorted.dedup.bg" ] && wigToBigWig -clip -itemsPerSlot=1 \${rna_set}@${name}_antisense_sorted.dedup.bg \${rna_set}.chrom.sizes \${rna_set}@${name}_antisense_sorted.dedup.bw
					fi
	            fi
            fi
            
        
            for file in unmapped/*; do mv \$file \${file/.unmapped/}; done ##remove .unmapped from filename
            if [ "\${alignersListAr[\$k-1]}" == "bowtie2" ]; then
                grep -v Warning \${k2}_${name}.bow_\${rna_set} > ${name}.tmp
                mv ${name}.tmp \${k2}_${name}.bow_\${rna_set}
                cp \${k2}_${name}.bow_\${rna_set} ./../bowfiles/.
            elif [ "\${alignersListAr[\$k-1]}" == "bowtie" ]; then
                cp \${k2}_${name}.bow1_\${rna_set} ./../bowfiles/.
            elif [ "\${alignersListAr[\$k-1]}" == "STAR" ]; then
                cp \${k2}_${name}.star_\${rna_set} ./../bowfiles/.
            fi
            cd ..
            # if filter is on, remove previously created unmapped fastq. 
            if [ "\${filtersListAr[\$k-1]}" == "Yes" ]; then
                if [ "\${prev}" != "reads" ]; then
                    echo "INFO: remove prev: \${prev}/*"
                    rm -rf \${prev}/*
                elif  [ "${remove_previous_reads}" == "true" ]; then
                    echo "INFO: inputs reads will be removed if they are located in the workdir"
                    for f in \${prev}/*; do
                        targetFile=\$(readlink -e \$f)
                        echo "INFO: targetFile: \$targetFile"
                        if [[ \$targetFile == *"\${workflowWorkDir}"* ]]; then
                            rm -f \$targetFile
                            echo "INFO: \$targetFile located in workdir and deleted."
                        fi
                    done
                fi
            # if filter is off remove current unmapped fastq
            else
                echo "INFO: remove \${rna_set}/unmapped/*"
                rm -rf \${rna_set}/unmapped/*
            fi
        else
            echo "WARNING: \${startDir}/\${indexesListAr[\$k-1]}\${basename} Mapping skipped. File not found."
            cd unmapped 
            ln -s \${startDir}/\${rna_set}/*fastq.gz .
            cd ..
            cd ..
        fi
        
        if [ "\${filtersListAr[\$k-1]}" == "Yes" ]; then
            prev=\${rna_set}/unmapped
        fi
    done
    cd final_reads && ln -s \${startDir}/\${prev}/* .
else 
    mv ${reads} final_reads/.
fi
## fix for google cloud, it cannot publish symlinks which has reference to outside of the workdir
for file in "\${startDir}/final_reads"/*; do
	echo "INFO: file in final_reads folder: \$file" 
    if [ -h "\$file" ]; then
        # Check if it's a symlink
        link_target=\$(readlink "\$file")
        if [ -e "\$link_target" ]; then
            # If the target of the symlink exists, replace the symlink with the target
            rm "\$file"
            cp -a "\$link_target" "\$file"
            echo "INFO: Replaced symlink '\$file' with the original file."
        else
            # If the target doesn't exist, the symlink is broken
            echo "INFO: Broken symlink: '\$file'"
        fi
    fi
done
"""

}


process Sequential_Mapping_Module_Deduplication_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /deduplication_summary.tsv$/) "sequential_mapping_summary/$filename"}
input:
 path flagstat
 val mate

output:
 path "deduplication_summary.tsv"  ,emit:g256_30_outputFileTSV00 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_files;
my %tsv;
my %headerHash;
my %headerText;

my \$i=0;
chomp(my \$contents = `ls *_duplicates_stats.log`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
    \$i++;
    \$file=~/(.*)@(.*)@(.*)_duplicates_stats\\.log/;
    my \$mapOrder = int(\$1); 
    my \$mapper = \$2; #mapped element 
    my \$name = \$3; ##sample name
    push(@header, \$mapper) unless grep{\$_ eq \$mapper} @header; 
        
    # my \$duplicates;
    my \$aligned;
    my \$dedup; #aligned reads after dedup
    my \$percent=0;
    if ("${mate}" eq "pair" ){
        #first flagstat belongs to first bam file
        chomp(\$aligned = `cat \$file | grep 'properly paired (' | sed -n 1p | awk '{sum+=\\\$1+\\\$3} END {print sum}'`);
        #second flagstat belongs to dedup bam file
        chomp(\$dedup = `cat \$file | grep 'properly paired (' | sed -n 2p | awk '{sum+=\\\$1+\\\$3} END {print sum}'`);
    } else {
        chomp(\$aligned = `cat \$file | grep 'mapped (' | sed -n 1p | awk '{sum+=\\\$1+\\\$3} END {print sum}'`);
        chomp(\$dedup = `cat \$file | grep 'mapped (' | sed -n 2p | awk '{sum+=\\\$1+\\\$3} END {print sum}'`);
    }
    # chomp(\$duplicates = `cat \$file | grep 'duplicates' | awk '{sum+=\\\$1+\\\$3} END {print sum}'`);
    # \$dedup = int(\$aligned) - int(\$duplicates);
    if ("${mate}" eq "pair" ){
       \$dedup = int(\$dedup/2);
       \$aligned = int(\$aligned/2);
    } 
    \$percent = "0.00";
    if (int(\$aligned)  > 0 ){
       \$percent = sprintf("%.2f", (\$aligned-\$dedup)/\$aligned*100); 
    } 
    \$tsv{\$name}{\$mapper}=[\$aligned,\$dedup,"\$percent%"];
    \$headerHash{\$mapOrder}=\$mapper;
    \$headerText{\$mapOrder}=["\$mapper (Before Dedup)", "\$mapper (After Dedup)", "\$mapper (Duplication Ratio %)"];
}

my @mapOrderArray = ( keys %headerHash );
my @sortedOrderArray = sort { \$a <=> \$b } @mapOrderArray;

my \$summary = "deduplication_summary.tsv";
open(OUT, ">\$summary");
print OUT "Sample\\t";
my @headArr = ();
for my \$mapOrder (@sortedOrderArray) {
    push (@headArr, @{\$headerText{\$mapOrder}});
}
my \$headArrAll = join("\\t", @headArr);
print OUT "\$headArrAll\\n";

foreach my \$name (keys %tsv){
    my @rowArr = ();
    for my \$mapOrder (@sortedOrderArray) {
        push (@rowArr, @{\$tsv{\$name}{\$headerHash{\$mapOrder}}});
    }
    my \$rowArrAll = join("\\t", @rowArr);
    print OUT "\$name\\t\$rowArrAll\\n";
}
close(OUT);
"""
}


process Sequential_Mapping_Module_Sequential_Mapping_Bam_Dedup_count {

input:
 path bam
 path index
 path bowtie_index
 path bowtie2_index
 path star_index
 path commondb

output:
 path "*.counts.tsv"  ,emit:g256_45_outputFileTSV00 

script:
mappingListQuoteSep = mapList.collect{ '"' + it + '"'}.join(",")
rawIndexList = indexList.collect{ '"' + it + '"'}.join(",")
selectSeqListQuote = selectSequenceList.collect{ '"' + it + '"'}.join(",")
alignerListQuote = alignerList.collect{ '"' + it + '"'}.join(",")
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my @header_antisense;
my @header_sense;
my %all_files;
my %sense_files;
my %antisense_files;

my @mappingList = (${mappingListQuoteSep});
my @rawIndexList = (${rawIndexList});
my @selectSeqList = (${selectSeqListQuote});
my @alignerList = (${alignerListQuote});

my %indexHash;
my %selectSeqHash;
my %alignerHash;
my \$dedup = "";
@indexHash{@mappingList} = @rawIndexList;
@selectSeqHash{@mappingList} = @selectSeqList;
@alignerHash{@mappingList} = @alignerList;

chomp(my \$contents = `ls *.bam`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
        \$file=~/(.*)@(.*)_sorted(.*)\\.bam/;
        my \$mapper = \$1; 
        my \$name = \$2; ##header
        #print \$3;
        if (\$3 eq ".dedup"){
            \$dedup = ".dedup";
        }
        if (\$name=~/_antisense\$/){
        	push(@header_antisense, \$name) unless grep{\$_ eq \$name} @header_antisense; #mapped element header
        	\$antisense_files{\$mapper} .= \$file." ";
        }
        elsif (\$name=~/_sense\$/){
        	push(@header_sense, \$name) unless grep{\$_ eq \$name} @header_sense; #mapped element header
        	\$sense_files{\$mapper} .= \$file." ";
        }
        else{
			push(@header, \$name) unless grep{\$_ eq \$name} @header; #mapped element header
	        \$all_files{\$mapper} .= \$file." ";
        }
}

runCov(\\%all_files, \\@header, \\@indexHash, "", \$dedup);
runCov(\\%sense_files, \\@header_sense, \\@indexHash, "sense", \$dedup);
runCov(\\%antisense_files, \\@header_antisense, \\@indexHash, "antisense", \$dedup);

sub runCov {
	my ( \$files, \$header, \$indexHash, \$sense_antisense, \$dedup) = @_;
	open OUT, ">header".\$sense_antisense.".tsv";
	print OUT join ("\\t", "id","len",@{\$header}),"\\n";
	close OUT;
	my \$par = "";
	if (\$sense_antisense=~/^sense\$/){
      \$par = "-s";
    }elsif(\$sense_antisense=~/^antisense\$/){
      \$par = "-S";
    }
	
	foreach my \$key (sort keys %{\$files}) {  
	   my \$bamFiles = \${\$files}{\$key};
	   
	   my \$prefix = \${indexHash}{\$key};
	   my \$selectedSeq = \${selectSeqHash}{\$key};
	   my \$aligner = \${alignerHash}{\$key};
	   if (\$selectedSeq eq "genome"){
	   	  if (\$aligner eq "bowtie"){
	   		\$basename = `basename \$prefix/*.rev.1.ebwt | cut -d. -f1`;
	   	  } elsif (\$aligner eq "bowtie2"){
	   		\$basename = `basename \$prefix/*.rev.1.bt2 | cut -d. -f1`;
	   	  } elsif (\$aligner eq "STAR"){
	   	    \$basename = `basename \$prefix/*.gtf | cut -d. -f1`;
	   	  }
	   	  \$basename =~ s|\\s*\$||;
	   	  \$prefix = \$prefix."/".\$basename;
	   }  elsif(\$selectedSeq eq "custom"){
	   	  if (substr(\$prefix, 0, length("s3")) eq "s3"){
	   	  	 my \$filename = (split '/', \$prefix)[-1];
	   	  	 \$filename =~ s/\\.fa//;
	   	  	 \$prefix = "custom_seqs/\${key}/\${filename}";
	   	  	 print "new prefix \$prefix\\n";
	   	  }
       }
	   
		unless (-e \$prefix.".bed") {
            print "2: bed not found run makeBed\\n";
                if (-e \$prefix.".fa") {
                    makeBed(\$prefix.".fa", \$key, \$prefix.".bed");
                } elsif(-e \$prefix.".fasta"){
                    makeBed(\$prefix.".fasta", \$key, \$prefix.".bed");
                }
        }
	    
		my \$com =  "bedtools multicov \$par -bams \$bamFiles -bed ".\$prefix.".bed > \$key\${dedup}\${sense_antisense}.counts.tmp\\n";
        print \$com;
        `\$com`;
        my \$iniResColumn = int(countColumn(\$prefix.".bed")) + 1;
	    `awk -F \\"\\\\t\\" \\'{a=\\"\\";for (i=\$iniResColumn;i<=NF;i++){a=a\\"\\\\t\\"\\\$i;} print \\\$4\\"\\\\t\\"(\\\$3-\\\$2)\\"\\"a}\\' \$key\${dedup}\${sense_antisense}.counts.tmp> \$key\${dedup}\${sense_antisense}.counts.tsv`;
	    `sort -k3,3nr \$key\${dedup}\${sense_antisense}.counts.tsv>\$key\${dedup}\${sense_antisense}.sorted.tsv`;
        `cat header\${sense_antisense}.tsv \$key\${dedup}\${sense_antisense}.sorted.tsv> \$key\${dedup}\${sense_antisense}.counts.tsv`;
	}
}

sub countColumn {
    my ( \$file) = @_;
    open(IN, \$file);
    my \$line=<IN>;
    chomp(\$line);
    my @cols = split('\\t', \$line);
    my \$n = @cols;
    close OUT;
    return \$n;
}

sub makeBed {
    my ( \$fasta, \$type, \$bed) = @_;
    print "makeBed \$fasta\\n";
    print "makeBed \$bed\\n";
    open OUT, ">\$bed";
    open(IN, \$fasta);
    my \$name="";
    my \$seq="";
    my \$i=0;
    while(my \$line=<IN>){
        chomp(\$line);
        if(\$line=~/^>(.*)/){
            \$i++ if (length(\$seq)>0);
            print OUT "\$name\\t1\\t".length(\$seq)."\\t\$name\\t0\\t+\\n" if (length(\$seq)>0); 
            \$name="\$1";
            \$seq="";
        } elsif(\$line=~/[ACGTNacgtn]+/){
            \$seq.=\$line;
        }
    }
    \$name=~s/\\r//g;
    print OUT "\$name\\t1\\t".length(\$seq)."\\t\$name\\t0\\t+\\n" if (length(\$seq)>0); 
    close OUT;
}

"""
}


process Sequential_Mapping_Module_Sequential_Mapping_Bam_count {

input:
 path bam
 path index
 path bowtie_index
 path bowtie2_index
 path star_index
 path commondb

output:
 path "*.counts.tsv"  ,emit:g256_44_outputFileTSV00 

script:
mappingListQuoteSep = mapList.collect{ '"' + it + '"'}.join(",")
rawIndexList = indexList.collect{ '"' + it + '"'}.join(",")
selectSeqListQuote = selectSequenceList.collect{ '"' + it + '"'}.join(",")
alignerListQuote = alignerList.collect{ '"' + it + '"'}.join(",")
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my @header_antisense;
my @header_sense;
my %all_files;
my %sense_files;
my %antisense_files;

my @mappingList = (${mappingListQuoteSep});
my @rawIndexList = (${rawIndexList});
my @selectSeqList = (${selectSeqListQuote});
my @alignerList = (${alignerListQuote});

my %indexHash;
my %selectSeqHash;
my %alignerHash;
my \$dedup = "";
@indexHash{@mappingList} = @rawIndexList;
@selectSeqHash{@mappingList} = @selectSeqList;
@alignerHash{@mappingList} = @alignerList;

chomp(my \$contents = `ls *.bam`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
        \$file=~/(.*)@(.*)_sorted(.*)\\.bam/;
        my \$mapper = \$1; 
        my \$name = \$2; ##header
        #print \$3;
        if (\$3 eq ".dedup"){
            \$dedup = ".dedup";
        }
        if (\$name=~/_antisense\$/){
        	push(@header_antisense, \$name) unless grep{\$_ eq \$name} @header_antisense; #mapped element header
        	\$antisense_files{\$mapper} .= \$file." ";
        }
        elsif (\$name=~/_sense\$/){
        	push(@header_sense, \$name) unless grep{\$_ eq \$name} @header_sense; #mapped element header
        	\$sense_files{\$mapper} .= \$file." ";
        }
        else{
			push(@header, \$name) unless grep{\$_ eq \$name} @header; #mapped element header
	        \$all_files{\$mapper} .= \$file." ";
        }
}

runCov(\\%all_files, \\@header, \\@indexHash, "", \$dedup);
runCov(\\%sense_files, \\@header_sense, \\@indexHash, "sense", \$dedup);
runCov(\\%antisense_files, \\@header_antisense, \\@indexHash, "antisense", \$dedup);

sub runCov {
	my ( \$files, \$header, \$indexHash, \$sense_antisense, \$dedup) = @_;
	open OUT, ">header".\$sense_antisense.".tsv";
	print OUT join ("\\t", "id","len",@{\$header}),"\\n";
	close OUT;
	my \$par = "";
	if (\$sense_antisense=~/^sense\$/){
      \$par = "-s";
    }elsif(\$sense_antisense=~/^antisense\$/){
      \$par = "-S";
    }
	
	foreach my \$key (sort keys %{\$files}) {  
	   my \$bamFiles = \${\$files}{\$key};
	   
	   my \$prefix = \${indexHash}{\$key};
	   my \$selectedSeq = \${selectSeqHash}{\$key};
	   my \$aligner = \${alignerHash}{\$key};
	   if (\$selectedSeq eq "genome"){
	   	  if (\$aligner eq "bowtie"){
	   		\$basename = `basename \$prefix/*.rev.1.ebwt | cut -d. -f1`;
	   	  } elsif (\$aligner eq "bowtie2"){
	   		\$basename = `basename \$prefix/*.rev.1.bt2 | cut -d. -f1`;
	   	  } elsif (\$aligner eq "STAR"){
	   	    \$basename = `basename \$prefix/*.gtf | cut -d. -f1`;
	   	  }
	   	  \$basename =~ s|\\s*\$||;
	   	  \$prefix = \$prefix."/".\$basename;
	   }  elsif(\$selectedSeq eq "custom"){
	   	  if (substr(\$prefix, 0, length("s3")) eq "s3"){
	   	  	 my \$filename = (split '/', \$prefix)[-1];
	   	  	 \$filename =~ s/\\.fa//;
	   	  	 \$prefix = "custom_seqs/\${key}/\${filename}";
	   	  	 print "new prefix \$prefix\\n";
	   	  }
       }
	   
		unless (-e \$prefix.".bed") {
            print "2: bed not found run makeBed\\n";
                if (-e \$prefix.".fa") {
                    makeBed(\$prefix.".fa", \$key, \$prefix.".bed");
                } elsif(-e \$prefix.".fasta"){
                    makeBed(\$prefix.".fasta", \$key, \$prefix.".bed");
                }
        }
	    
		my \$com =  "bedtools multicov \$par -bams \$bamFiles -bed ".\$prefix.".bed > \$key\${dedup}\${sense_antisense}.counts.tmp\\n";
        print \$com;
        `\$com`;
        my \$iniResColumn = int(countColumn(\$prefix.".bed")) + 1;
	    `awk -F \\"\\\\t\\" \\'{a=\\"\\";for (i=\$iniResColumn;i<=NF;i++){a=a\\"\\\\t\\"\\\$i;} print \\\$4\\"\\\\t\\"(\\\$3-\\\$2)\\"\\"a}\\' \$key\${dedup}\${sense_antisense}.counts.tmp> \$key\${dedup}\${sense_antisense}.counts.tsv`;
	    `sort -k3,3nr \$key\${dedup}\${sense_antisense}.counts.tsv>\$key\${dedup}\${sense_antisense}.sorted.tsv`;
        `cat header\${sense_antisense}.tsv \$key\${dedup}\${sense_antisense}.sorted.tsv> \$key\${dedup}\${sense_antisense}.counts.tsv`;
	}
}

sub countColumn {
    my ( \$file) = @_;
    open(IN, \$file);
    my \$line=<IN>;
    chomp(\$line);
    my @cols = split('\\t', \$line);
    my \$n = @cols;
    close OUT;
    return \$n;
}

sub makeBed {
    my ( \$fasta, \$type, \$bed) = @_;
    print "makeBed \$fasta\\n";
    print "makeBed \$bed\\n";
    open OUT, ">\$bed";
    open(IN, \$fasta);
    my \$name="";
    my \$seq="";
    my \$i=0;
    while(my \$line=<IN>){
        chomp(\$line);
        if(\$line=~/^>(.*)/){
            \$i++ if (length(\$seq)>0);
            print OUT "\$name\\t1\\t".length(\$seq)."\\t\$name\\t0\\t+\\n" if (length(\$seq)>0); 
            \$name="\$1";
            \$seq="";
        } elsif(\$line=~/[ACGTNacgtn]+/){
            \$seq.=\$line;
        }
    }
    \$name=~s/\\r//g;
    print OUT "\$name\\t1\\t".length(\$seq)."\\t\$name\\t0\\t+\\n" if (length(\$seq)>0); 
    close OUT;
}

"""
}

//* autofill
//* platform
//* platform
//* autofill

process Sequential_Mapping_Module_Sequential_Mapping_Summary {

input:
 tuple val(name), file(bowfile)
 val mate
 val filtersList

output:
 path '*.tsv'  ,emit:g256_26_outputFileTSV00_g256_13 
 val "sequential_mapping_sum"  ,emit:g256_26_name11_g256_13 

script:
"""
#!/usr/bin/env perl
open(my \$fh, '>', '${name}.tsv');
print \$fh "Sample\\tGroup\\tTotal Reads\\tReads After Sequential Mapping\\tUniquely Mapped\\tMultimapped\\tMapped\\n";
my @bowArray = split(' ', "${bowfile}");
my \$group= "\\t";
my @filterArray = (${filtersList});
foreach my \$bowitem(@bowArray) {
    # get mapping id
    my @bowAr = \$bowitem.split("_");
    \$bowCount = \$bowAr[0] + -1;
    # if bowfiles ends with underscore (eg. bow_rRNA), parse rRNA as a group.
    my (\$RDS_In, \$RDS_After, \$RDS_Uniq, \$RDS_Multi, \$ALGN_T, \$a, \$b, \$aPer, \$bPer)=(0, 0, 0, 0, 0, 0, 0, 0, 0);
    if (\$bowitem =~ m/bow_([^\\.]+)\$/){
        \$group = "\$1\\t";
        open(IN, \$bowitem);
        my \$i = 0;
        while(my \$line=<IN>){
            chomp(\$line);
            \$line=~s/^ +//;
            my @arr=split(/ /, \$line);
            \$RDS_In=\$arr[0] if (\$i=~/^1\$/);
            # Reads After Filtering column depends on filtering type
            if (\$i == 2){
                if (\$filterArray[\$bowCount] eq "Yes"){
                    \$RDS_After=\$arr[0];
                } else {
                    \$RDS_After=\$RDS_In;
                }
            }
            if (\$i == 3){
                \$a=\$arr[0];
                \$aPer=\$arr[1];
                \$aPer=~ s/([()])//g;
                \$RDS_Uniq=\$arr[0];
            }
            if (\$i == 4){
                \$b=\$arr[0];
                \$bPer=\$arr[1];
                \$bPer=~ s/([()])//g;
                \$RDS_Multi=\$arr[0];
            }
            \$ALGN_T=(\$a+\$b);
            \$i++;
        }
        close(IN);
    } elsif (\$bowitem =~ m/star_([^\\.]+)\$/){
        \$group = "\$1\\t";
        open(IN2, \$bowitem);
        my \$multimapped;
		my \$aligned;
		my \$inputCount;
		chomp(\$inputCount = `cat \$bowitem | grep 'Number of input reads' | awk '{sum+=\\\$6} END {print sum}'`);
		chomp(\$uniqAligned = `cat \$bowitem | grep 'Uniquely mapped reads number' | awk '{sum+=\\\$6} END {print sum}'`);
		chomp(\$multimapped = `cat \$bowitem | grep 'Number of reads mapped to multiple loci' | awk '{sum+=\\\$9} END {print sum}'`);
		## Here we exclude "Number of reads mapped to too many loci" from multimapped reads since in bam file it called as unmapped.
		## Besides, these "too many loci" reads exported as unmapped reads from STAR.
		\$RDS_In = int(\$inputCount);
		\$RDS_Multi = int(\$multimapped);
        \$RDS_Uniq = int(\$uniqAligned);
        \$ALGN_T = \$RDS_Uniq+\$RDS_Multi;
		if (\$filterArray[\$bowCount] eq "Yes"){
            \$RDS_After=\$RDS_In-\$ALGN_T;
        } else {
            \$RDS_After=\$RDS_In;
        }
    } elsif (\$bowitem =~ m/bow1_([^\\.]+)\$/){
        \$group = "\$1\\t";
        open(IN2, \$bowitem);
        my \$multimapped;
		my \$aligned;
		my \$inputCount;
		my \$uniqAligned;
		chomp(\$inputCount = `cat \$bowitem | grep '# reads processed:' | awk '{sum+=\\\$4} END {print sum}'`);
		chomp(\$aligned = `cat \$bowitem | grep '# reads with at least one reported alignment:' | awk '{sum+=\\\$9} END {print sum}'`);
		chomp(\$uniqAligned = `cat \$bowitem | grep '# unique mapped reads:' | awk '{sum+=\\\$5} END {print sum}'`);
		## Here we exclude "Number of reads mapped to too many loci" from multimapped reads since in bam file it called as unmapped.
		## Besides, these "too many loci" reads exported as unmapped reads from STAR.
		\$RDS_In = int(\$inputCount);
		\$RDS_Multi = int(\$aligned) -int(\$uniqAligned);
		if (\$RDS_Multi < 0 ){
		    \$RDS_Multi = 0;
		}
        \$RDS_Uniq = int(\$uniqAligned);
        \$ALGN_T = int(\$aligned);
		if (\$filterArray[\$bowCount] eq "Yes"){
            \$RDS_After=\$RDS_In-\$ALGN_T;
        } else {
            \$RDS_After=\$RDS_In;
        }
    }
    
    print \$fh "${name}\\t\$group\$RDS_In\\t\$RDS_After\\t\$RDS_Uniq\\t\$RDS_Multi\\t\$ALGN_T\\n";
}
close(\$fh);

"""

}


process Sequential_Mapping_Module_Merge_TSV_Files {

input:
 path tsv
 val outputFileName

output:
 path "${name}.tsv"  ,emit:g256_13_outputFileTSV00_g256_14 

errorStrategy 'retry'
maxRetries 3

script:
name = outputFileName[0]
"""    
awk 'FNR==1 && NR!=1 {  getline; } 1 {print} ' *.tsv > ${name}.tsv
"""
}


process Sequential_Mapping_Module_Sequential_Mapping_Short_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /sequential_mapping_short_sum.tsv$/) "sequential_mapping_summary/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /sequential_mapping_detailed_sum.tsv$/) "sequential_mapping_summary/$filename"}
input:
 path mainSum

output:
 path "sequential_mapping_short_sum.tsv"  ,emit:g256_14_outputFileTSV01_g_198 
 path "sequential_mapping_detailed_sum.tsv"  ,emit:g256_14_outputFile11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_rows;
my @seen_cols_short;
my @seen_cols_detailed;
my \$ID_header;

chomp(my \$contents = `ls *.tsv`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
        open IN,"\$file";
        my \$line1 = <IN>;
        chomp(\$line1);
        ( \$ID_header, my @h) = ( split("\\t", \$line1) );
        my \$totalHeader = \$h[1];
        my \$afterFilteringHeader = \$h[2];
        my \$uniqueHeader = \$h[3];
        my \$multiHeader = \$h[4];
        my \$mappedHeader = \$h[5];
        push(@seen_cols_short, \$totalHeader) unless grep{\$_ eq \$totalHeader} @seen_cols_short; #Total reads Header
        push(@seen_cols_detailed, \$totalHeader) unless grep{\$_ eq \$totalHeader} @seen_cols_detailed; #Total reads Header

        my \$n=0;
        while (my \$line=<IN>) {
                
                chomp(\$line);
                my ( \$ID, @fields ) = ( split("\\t", \$line) ); 
                #SHORT
                push(@seen_cols_short, \$fields[0]) unless grep{\$_ eq \$fields[0]} @seen_cols_short; #mapped element header
                \$all_rows{\$ID}{\$fields[0]} = \$fields[5];#Mapped Reads
                #Grep first line \$fields[1] as total reads.
                if (!exists \$all_rows{\$ID}{\$totalHeader}){    
                        \$all_rows{\$ID}{\$totalHeader} = \$fields[1];
                } 
                \$all_rows{\$ID}{\$afterFilteringHeader} = \$fields[2]; #only use last entry
                #DETAILED
                \$uniqueHeadEach = "\$fields[0] (\${uniqueHeader})";
                \$multiHeadEach = "\$fields[0] (\${multiHeader})";
                \$mappedHeadEach = "\$fields[0] (\${mappedHeader})";
                push(@seen_cols_detailed, \$mappedHeadEach) unless grep{\$_ eq \$mappedHeadEach} @seen_cols_detailed;
                push(@seen_cols_detailed, \$uniqueHeadEach) unless grep{\$_ eq \$uniqueHeadEach} @seen_cols_detailed;
                push(@seen_cols_detailed, \$multiHeadEach) unless grep{\$_ eq \$multiHeadEach} @seen_cols_detailed;
                \$all_rows{\$ID}{\$mappedHeadEach} = \$fields[5];
                \$all_rows{\$ID}{\$uniqueHeadEach} = \$fields[3];
                \$all_rows{\$ID}{\$multiHeadEach} = \$fields[4];
    }
    close IN;
    push(@seen_cols_short, \$afterFilteringHeader) unless grep{\$_ eq \$afterFilteringHeader} @seen_cols_short; #After filtering Header
}


#print Dumper \\%all_rows;
#print Dumper \\%seen_cols_short;

printFiles("sequential_mapping_short_sum.tsv",@seen_cols_short,);
printFiles("sequential_mapping_detailed_sum.tsv",@seen_cols_detailed);


sub printFiles {
    my(\$summary, @cols_to_print) = @_;
    
    open OUT, ">\$summary";
    print OUT join ("\\t", \$ID_header,@cols_to_print),"\\n";
    foreach my \$key ( keys %all_rows ) { 
        print OUT join ("\\t", \$key, (map { \$all_rows{\$key}{\$_} // '' } @cols_to_print)),"\\n";
        }
        close OUT;
}

"""


}

//* params.kallisto_index =  ""  //* @input
//* params.genome_sizes =  ""  //* @input
//* params.gtf =  ""  //* @input
//* @style @multicolumn:{fragment_length,standard_deviation} @condition:{single_or_paired_end_reads="single", fragment_length,standard_deviation}, {single_or_paired_end_reads="pair"}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 20 
}
//* platform
//* platform
//* autofill


process Kallisto_module_kallisto_quant {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /kallisto_${name}$/) "kallisto/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bam$/) "kallisto/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bam.bai$/) "kallisto/$filename"}
input:
 val mate
 tuple val(name), file(reads)
 path kallisto_index
 path gtf
 path genome_sizes
 path genome

output:
 path "kallisto_${name}"  ,emit:g248_36_outputDir00_g248_22 
 tuple val(name), file("*.bam") ,optional:true  ,emit:g248_36_bam_file11_g255_131 
 path "*.bam.bai" ,optional:true  ,emit:g248_36_bam_bai22 

when:
(params.run_Kallisto && (params.run_Kallisto == "yes")) || !params.run_Kallisto

script:

single_or_paired_end_reads = params.Kallisto_module_kallisto_quant.single_or_paired_end_reads
fragment_length = params.Kallisto_module_kallisto_quant.fragment_length
standard_deviation = params.Kallisto_module_kallisto_quant.standard_deviation

kallisto_parameters = params.Kallisto_module_kallisto_quant.kallisto_parameters
genomebam = params.Kallisto_module_kallisto_quant.genomebam

genomebamText = (genomebam.toString() != "false") ? "--genomebam --gtf _${gtf} --chromosomes ${genome_sizes}" : ""
fragment_lengthText = (fragment_length.toString() != "" && mate == "single") ? "-l ${fragment_length}" : ""
standard_deviationText = (standard_deviation.toString() != "" && mate == "single") ? "-s ${standard_deviation}" : ""
"""
filter_gtf_for_genes_in_genome.py --gtf ${gtf} --fasta ${genome} -o genome_filtered_genes.gtf	
gawk '( \$3 ~ /gene/ )' genome_filtered_genes.gtf > new.gtf	
gawk '( \$3 ~ /transcript/ )' genome_filtered_genes.gtf >> new.gtf	
gawk '( \$3 ~ /exon/ && \$7 ~ /+/ )' genome_filtered_genes.gtf | sort -k1,1 -k4,4n >> new.gtf	
gawk '( \$3 ~ /exon/ && \$7 ~ /-/ )' genome_filtered_genes.gtf | sort -k1,1 -k4,4nr >> new.gtf

if [[ \$(awk '{print \$3}' new.gtf | grep -c transcript) -le 1 ]]; then
    echo "transcript entries are not found in gtf file. gffread will add transcript entries."
    gffread -E --keep-genes new.gtf -T -o- >_${gtf} 2>gffread.log
else
    ln -s new.gtf _${gtf}
fi


mkdir -p kallisto_${name}
if [ "${mate}" == "pair" ]; then
    kallisto quant ${kallisto_parameters} -i ${kallisto_index} ${genomebamText} -o kallisto_${name} ${reads}  > kallisto_${name}/kallisto.log 2>&1
else
    kallisto quant --single ${kallisto_parameters} ${fragment_lengthText} ${standard_deviationText}  -i ${kallisto_index} ${genomebamText} -o kallisto_${name} ${reads} > kallisto_${name}/kallisto.log 2>&1
fi


if ls kallisto_${name}/*.bam 1> /dev/null 2>&1; then
    mv kallisto_${name}/*.bam  ${name}.bam
    samtools view -b -F 4  ${name}.bam -o  ${name}_clean.bam	
    samtools sort -o ${name}_sorted.bam ${name}_clean.bam && samtools index ${name}_sorted.bam
    rm ${name}_clean.bam ${name}.bam
fi
if ls kallisto_${name}/*.bam.bai 1> /dev/null 2>&1; then
    rm -r kallisto_${name}/*.bam.bai 
fi

if [ -f kallisto_${name}/abundance.tsv ]; then
   mv kallisto_${name}/abundance.tsv  kallisto_${name}/abundance_isoforms.tsv
fi



"""

}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Kallisto_module_Kallisto_transcript_to_gene_count {

input:
 path outDir
 path gtf

output:
 path newoutDir  ,emit:g248_38_outputDir00_g248_39 

script:
newoutDir = "genes_" + outDir
"""
#!/usr/bin/env perl
use strict;
use Getopt::Long;
use IO::File;
use Data::Dumper;

my \$gtf_file = "${gtf}";
my \$kallisto_transcript_matrix_in = "${outDir}/abundance_isoforms.tsv";
my \$kallisto_transcript_matrix_out = "${outDir}/abundance_genes.tsv";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
  } 
}


# print Dumper \\%all_genes;

#Parse the kallisto input file, determine gene IDs for each transcript, and calculate sum TPM values
my %gene_exp;
my %gene_length;
my %samples;
my \$ki_fh = IO::File->new(\$kallisto_transcript_matrix_in, 'r');
my \$header = '';
my \$h = 0;
while (my \$ki_line = \$ki_fh->getline) {
  \$h++;
  chomp(\$ki_line);
  my @ki_entry = split("\\t", \$ki_line);
  my \$s = 0;
  if (\$h == 1){
    \$header = \$ki_line;
    my \$first_col = shift @ki_entry;
    my \$second_col = shift @ki_entry;
    foreach my \$sample (@ki_entry){
      \$s++;
      \$samples{\$s}{name} = \$sample;
    }
    next;
  }
  my \$trans_id = shift @ki_entry;
  my \$length = shift @ki_entry;
  my \$gene_id;
  if (\$all_genes{\$trans_id}){
    \$gene_id = \$all_genes{\$trans_id};
  }elsif(\$trans_id =~ /ERCC/){
    \$gene_id = \$trans_id;
  }else{
    print "\\n\\nCould not identify gene id from trans id: \$trans_id\\n\\n";
  }

  \$s = 0;
  foreach my \$value (@ki_entry){
    \$s++;
    \$gene_exp{\$gene_id}{\$s} += \$value;
  }
  if (\$gene_length{\$gene_id}){
    \$gene_length{\$gene_id} = \$length if (\$length > \$gene_length{\$gene_id});
  }else{
    \$gene_length{\$gene_id} = \$length;
  }

}
\$ki_fh->close;

my \$ko_fh = IO::File->new(\$kallisto_transcript_matrix_out, 'w');
unless (\$ko_fh) { die('Failed to open file: '. \$kallisto_transcript_matrix_out); }

print \$ko_fh "\$header\\n";
foreach my \$gene_id (sort {\$a cmp \$b} keys %gene_exp){
  print \$ko_fh "\$gene_id\\t\$gene_length{\$gene_id}\\t";
  my @vals;
  foreach my \$s (sort {\$a <=> \$b} keys %samples){
     push(@vals, \$gene_exp{\$gene_id}{\$s});
  }
  my \$val_string = join("\\t", @vals);
  print \$ko_fh "\$val_string\\n";
}


\$ko_fh->close;
if (checkFile("${outDir}")){
	rename ("${outDir}", "${newoutDir}");
}

sub checkFile {
    my (\$file) = @_;
    print "\$file\\n";
    return 1 if ( -e \$file );
    return 0;
}

"""
}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Kallisto_module_Kallisto_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "kallisto_count/$filename"}
input:
 path kallistoOut
 path gtf

output:
 path "*.tsv"  ,emit:g248_39_outputFile00_g303_42 

script:
"""
#!/usr/bin/env perl
use Data::Dumper;
use strict;

### Parse gtf file
my \$gtf_file = "${gtf}";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
my %all_trans; # map transcript_id of genes
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
    if(!exists(\$all_trans{\$attribs{'gene_id'}->[0]})){
        \$all_trans{\$attribs{'gene_id'}->[0]} = \$attribs{'transcript_id'}->[0];
    } else {
    	if (index(\$all_trans{\$attribs{'gene_id'}->[0]}, \$attribs{'transcript_id'}->[0]) == -1) {
			\$all_trans{\$attribs{'gene_id'}->[0]} = \$all_trans{\$attribs{'gene_id'}->[0]} . "," .\$attribs{'transcript_id'}->[0];
		}
    	
    }
  } 
}


print Dumper \\%all_trans;



#### Create summary table

my %tf = (
        expected_count => 3,
        tpm => 4
    );

my \$indir = \$ENV{'PWD'};
my \$outdir = \$ENV{'PWD'};

my @gene_iso_ar = ("genes","isoforms");
my @tpm_fpkm_expectedCount_ar = ("expected_count", "tpm");
for(my \$l = 0; \$l <= \$#gene_iso_ar; \$l++) {
    my \$gene_iso = \$gene_iso_ar[\$l];
    for(my \$ll = 0; \$ll <= \$#tpm_fpkm_expectedCount_ar; \$ll++) {
        my \$tpm_fpkm_expectedCount = \$tpm_fpkm_expectedCount_ar[\$ll];

        opendir D, \$indir or die "Could not open \$indir\\n";
        my @alndirs = sort { \$a cmp \$b } grep /^genes_kallisto_/, readdir(D);
        closedir D;
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        foreach my \$d (@alndirs){ 
            my \$dir = "\${indir}/\$d";
            print \$d."\\n";
            my \$libname=\$d;
            \$libname=~s/genes_kallisto_//;
            \$i++;
            \$a[\$i]=\$libname;
            open IN,"\${dir}/abundance_\${gene_iso}.tsv";
            \$_=<IN>;
            while(<IN>)
            {
                my @v=split; 
                # \$v[0] -> transcript_id
                # \$all_genes{\$v[0]} -> \$gene_id
                if (\$gene_iso eq "isoforms"){
                	\$c{\$v[0]}=\$all_genes{\$v[0]};
                } elsif (\$gene_iso eq "genes"){
                	\$c{\$v[0]}=\$all_trans{\$v[0]};
                } 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$tpm_fpkm_expectedCount}];
                 
            }
            close IN;
        }
        my \$outfile="\${indir}/"."\$gene_iso"."_expression_"."\$tpm_fpkm_expectedCount".".tsv";
        open OUT, ">\$outfile";
        if (\$gene_iso ne "isoforms") {
            print OUT "gene\\ttranscript";
        } else {
            print OUT "transcript\\tgene";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\\t\$a[\$j]";
        }
        print OUT "\\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\\t\$b{\$key}{\$j}";
            }
            print OUT "\\n";
        }
        close OUT;
    }
}
"""
}

//* autofill
//* platform
//* platform
//* autofill

process Kallisto_module_Kallisto_Alignment_Summary {

input:
 path kallistoDir

output:
 path "kallisto_alignment_sum.tsv"  ,emit:g248_22_outFileTSV09_g_198 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;
my \$indir = \$ENV{'PWD'};

opendir D, \$indir or die "Could not open \$indir";
my @alndirs = sort { \$a cmp \$b } grep /^kallisto_/, readdir(D);
closedir D;

my @a=();
my %b=();
my %c=();
my \$i=0;
my @headers = ();
my %tsv;
foreach my \$d (@alndirs){
    my \$dir = "\${indir}/\$d";
    my \$libname=\$d;
    \$libname=~s/kallisto_//;
    my \$multimapped;
    my \$aligned;
    my \$total;
    my \$unique;
    
    # eg. [quant] processed 24,788 reads, 19,238 reads pseudoaligned
	chomp(\$total   = `cat \${dir}/kallisto.log | grep 'pseudoaligned' | sed 's/,//g' | awk '{sum+=\\\$3} END {print sum}'`);
	chomp(\$aligned = `cat \${dir}/kallisto.log | grep 'pseudoaligned' | sed 's/,//g' | awk '{sum+=\\\$5} END {print sum}'`);
	chomp(\$unique = `cat \${dir}/run_info.json | grep 'n_unique' | sed 's/,//g' | sed 's/"//g' | sed 's/://g' | awk '{sum+=\\\$2} END {print sum}'`);
    \$tsv{\$libname}=[\$libname, \$total];
    push(@{\$tsv{\$libname}}, \$aligned);
    push(@{\$tsv{\$libname}}, \$unique);
}

push(@headers, "Sample");
push(@headers, "Total Reads");
push(@headers, "Pseudoaligned Reads (Kallisto)");
push(@headers, "Uniquely Mapped Reads (Kallisto)");

my @keys = keys %tsv;
my \$summary = "kallisto_alignment_sum.tsv";
my \$header_string = join("\\t", @headers);
`echo "\$header_string" > \$summary`;
foreach my \$key (@keys){
    my \$values = join("\\t", @{ \$tsv{\$key} });
        `echo "\$values" >> \$summary`;
}
"""
}

//* params.pdfbox_path =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Kallisto_Picard {

input:
 tuple val(name), file(bam)

output:
 path "*_metrics"  ,emit:g255_121_outputFileOut00_g255_82 
 path "results/*.pdf"  ,emit:g255_121_outputFilePdf12_g255_82 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/picard:1.0" : "quay.io/viascientific/picard:1.0" }"

when:
(params.run_Picard_CollectMultipleMetrics && (params.run_Picard_CollectMultipleMetrics == "yes")) || !params.run_Picard_CollectMultipleMetrics

script:
"""
picard CollectMultipleMetrics OUTPUT=${name}_multiple.out VALIDATION_STRINGENCY=LENIENT INPUT=${bam}
mkdir results && java -jar ${params.pdfbox_path} PDFMerger *.pdf results/${name}_multi_metrics.pdf
"""
}


process BAM_Analysis_Module_Kallisto_Picard_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "picard_summary_kallisto/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rseqc_summary_kallisto/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /results\/.*.pdf$/) "picard_summary_pdf_kallisto/$filename"}
input:
 path picardOut
 val mate
 path picardPdf

output:
 path "*.tsv"  ,emit:g255_82_outputFileTSV00 
 path "results/*.pdf"  ,emit:g255_82_outputFilePdf11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

runCommand("mkdir results && mv *.pdf results/. ");

my \$indir = \$ENV{'PWD'};
my \$outd = \$ENV{'PWD'};
my @files = ();
my @outtypes = ("CollectRnaSeqMetrics", "alignment_summary_metrics", "base_distribution_by_cycle_metrics", "insert_size_metrics", "quality_by_cycle_metrics", "quality_distribution_metrics" );

foreach my \$outtype (@outtypes)
{
my \$ext="_multiple.out";
\$ext.=".\$outtype" if (\$outtype ne "CollectRnaSeqMetrics");
@files = <\$indir/*\$ext>;

my @rowheaders=();
my @libs=();
my %metricvals=();
my %histvals=();

my \$pdffile="";
my \$libname="";
foreach my \$d (@files){
  my \$libname=basename(\$d, \$ext);
  print \$libname."\\n";
  push(@libs, \$libname); 
  getMetricVals(\$d, \$libname, \\%metricvals, \\%histvals, \\@rowheaders);
}

my \$sizemetrics = keys %metricvals;
write_results("\$outd/\$outtype.stats.tsv", \\@libs,\\%metricvals, \\@rowheaders, "metric") if (\$sizemetrics>0);
my \$sizehist = keys %histvals;
write_results("\$outd/\$outtype.hist.tsv", \\@libs,\\%histvals, "none", "nt") if (\$sizehist>0);

}

sub write_results
{
  my (\$outfile, \$libs, \$vals, \$rowheaders, \$name )=@_;
  open(OUT, ">\$outfile");
  print OUT "\$name\\t".join("\\t", @{\$libs})."\\n";
  my \$size=0;
  \$size=scalar(@{\${\$vals}{\${\$libs}[0]}}) if(exists \${\$libs}[0] and exists \${\$vals}{\${\$libs}[0]} );
  
  for (my \$i=0; \$i<\$size;\$i++)
  { 
    my \$rowname=\$i;
    \$rowname = \${\$rowheaders}[\$i] if (\$name=~/metric/);
    print OUT \$rowname;
    foreach my \$lib (@{\$libs})
    {
      print OUT "\\t".\${\${\$vals}{\$lib}}[\$i];
    } 
    print OUT "\\n";
  }
  close(OUT);
}

sub getMetricVals{
  my (\$filename, \$libname, \$metricvals, \$histvals,\$rowheaders)=@_;
  if (-e \$filename){
     my \$nextisheader=0;
     my \$nextisvals=0;
     my \$nexthist=0;
     open(IN, \$filename);
     while(my \$line=<IN>)
     {
       chomp(\$line);
       @{\$rowheaders}=split(/\\t/, \$line) if (\$nextisheader && !scalar(@{\$rowheaders})); 
       if (\$nextisvals) {
         @{\${\$metricvals}{\$libname}}=split(/\\t/, \$line);
         \$nextisvals=0;
       }
       if(\$nexthist){
          my @vals=split(/[\\s\\t]+/,\$line); 
          push(@{\${\$histvals}{\$libname}}, \$vals[1]) if (exists \$vals[1]);
       }
       \$nextisvals=1 if (\$nextisheader); \$nextisheader=0;
       \$nextisheader=1 if (\$line=~/METRICS CLASS/);
       \$nexthist=1 if (\$line=~/normalized_position/);
     } 
  }
  
}


sub runCommand {
	my (\$com) = @_;
	if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
	if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process BAM_Analysis_Module_Kallisto_bam_sort_index {

input:
 tuple val(name), file(bam)

output:
 tuple val(name), file("bam/*.bam"), file("bam/*.bam.bai")  ,emit:g255_143_bam_bai00_g255_134 

when:
params.run_BigWig_Conversion == "yes" || params.run_RSeQC == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}

"""
$runSamtools
mkdir -p bam
mv ${name}_sorted.bam ${name}_sorted.bam.bai bam/.
"""
}



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bw$/) "bigwig_kallisto/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path genomeSizes

output:
 path "*.bw" ,optional:true  ,emit:g255_142_outputFileBw00 
 path "publish/*.bw" ,optional:true  ,emit:g255_142_publishBw10_g255_145 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/deeptools:3.5.4--pyhdfd78af_1" : "quay.io/viascientific/deeptools:3.5.4--pyhdfd78af_1" }"

when:
params.run_BigWig_Conversion == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = ""
    nameFinal = nameAll
} else {
    runSamtools = "mv $bam ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
deeptools_parameters = params.BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter.deeptools_parameters
visualize_bigwig_in_reports = params.BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter.visualize_bigwig_in_reports

"""
$runSamtools
bamCoverage ${deeptools_parameters}  -b ${nameFinal} -o ${name}.bw 

if [ "${visualize_bigwig_in_reports}" == "yes" ]; then
	mkdir -p publish
	mv ${name}.bw publish/.
fi
"""

}


process BAM_Analysis_Module_Kallisto_Genome_Browser {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "genome_browser_kallisto/$filename"}
input:
 path bigwigs
 path "group.txt"

output:
 path "*"  ,emit:g255_145_bigWig_file00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/python-basics:3.0" : "quay.io/viascientific/python-basics:3.0" }"

when:
(bams && bams.size() > 0 && bams.every { !it.startsWith("NO_FILE") }) || (beds && beds.size() > 0 && beds.every { !it.startsWith("NO_FILE") } ) || (bigwigs && bigwigs.size() > 0 && bigwigs.every { !it.startsWith("NO_FILE") } )

script:
genome_build = ""
group_file = "group.txt"
try { bam_files = bams } catch (MissingPropertyException e) { bam_files = [] }
try { bed_files = beds } catch (MissingPropertyException e) { bed_files = [] }
try { bigwig_files = bigwigs } catch (MissingPropertyException e) { bigwig_files = [] }
try { genome_build = params.genome_build ? params.genome_build : "genome" } catch (MissingPropertyException e) { genome_build = "genome" }
try { gtf_source = params.gtf_source ? params.gtf_source : gtf_source } catch (MissingPropertyException e) { gtf_source = "" }

if (params.genome_source){
	genome_source_url = params.genome_source
	genome_source_file = ""
} else if (genome_src) {
	genome_source_url ='{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_kallisto' + "/src/genome.fa"
	genome_source_file = genome_src
}


sourceFiles=[]
sourceFiles = bam_files + bed_files + bigwig_files
sourceFiles = sourceFiles.findAll { !it.startsWith("NO_FILE") }
sourceFiles = sourceFiles.join(" ")

genome_build_map = [
    "mm10": "mm10",
    "hg19": "hg19",
    "hg38": "hg38",
    "rn6": "rn6",
    "GRCz11": "GRCz11",
    "ce11": "ce11",
    "dm6": "dm6",
    "sacCer3": "sacCer3",
    "ASM294v2": "ASM294v2",
    "ASM584v2": "ASM584v2",
    "canFam3": "canFam3"
]

genome_build_short = ""
genome_build_map.each { key, value ->
    if (genome_build.contains(key)) {
        genome_build_short = value
    }
}

"""
#!/usr/bin/env python3

import glob,json,os,sys,csv,random,shutil,requests,subprocess
from pathlib import Path
from typing import Dict, List
import xml.etree.ElementTree as ET
from urllib.parse import urlparse

def is_valid_url_string(url):
    try:
        result = urlparse(url)
        # A URL is considered valid if it has a scheme and netloc
        return all([result.scheme, result.netloc])
    except ValueError:
        return False

def check_url_existence(url):
    if not is_valid_url_string(url):
        print(f"Invalid URL: {url}")
        return False
    try:
        response = requests.head(url, allow_redirects=True)
        # Check if the status code is in the success range (200-399)
        return 200 <= response.status_code < 400
    except requests.RequestException as e:
        print(f"Request failed: {e}")
        return False

def get_lib_val(str, libname):
    locusLib = {}
    # MYC locations
    locusLib["hg19"] = "chr8:128,746,315-128,755,680"
    locusLib["hg38"] = "chr8:127,733,434-127,744,951"
    locusLib["mm10"] = "chr15:61,983,341-61,992,361"
    locusLib["rn6"] = "chr7:102,584,313-102,593,240"
    locusLib["dm6"] = "chrX:3,371,159-3,393,697"
    locusLib["canFam3"] = "chr13:25,198,772-25,207,309"

    cytobandLib = {}
    cytobandLib["hg19"] = "https://igv-genepattern-org.s3.amazonaws.com/genomes/seq/hg19/cytoBand.txt"
    cytobandLib["hg38"] = "https://s3.amazonaws.com/igv.org.genomes/hg38/annotations/cytoBandIdeo.txt.gz"
    cytobandLib["mm10"] = "https://s3.amazonaws.com/igv.broadinstitute.org/annotations/mm10/cytoBandIdeo.txt.gz"
    cytobandLib["rn6"] = "https://s3.amazonaws.com/igv.org.genomes/rn6/cytoBand.txt.gz"
    cytobandLib["dm6"] = "https://s3.amazonaws.com/igv.org.genomes/dm6/cytoBandIdeo.txt.gz"
    cytobandLib["ce11"] = "https://s3.amazonaws.com/igv.org.genomes/ce11/cytoBandIdeo.txt.gz"
    cytobandLib["canFam3"] = "https://s3.amazonaws.com/igv.org.genomes/canFam3/cytoBandIdeo.txt.gz"
    
    lib = {}
    if libname == "cytoband":
        lib = cytobandLib
    elif libname == "locus":
        lib = locusLib
    
    for key, value in lib.items():
        if key.lower() in str.lower():
            return value
    return None

def find_and_move_folders_with_bw_files(start_dir):
    source_dir = "src"
    if os.path.exists(source_dir)!=True:
        os.makedirs(source_dir)
    subprocess.getoutput(f"cp ${sourceFiles} {source_dir}/. ")
    if os.path.exists("${genome_source_file}")==True:
        subprocess.getoutput(f"cp ${genome_source_file} {source_dir}/genome.fa")
        cmd = ["samtools", "faidx", f"{source_dir}/genome.fa"]
        p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        stdout, stderr = p.communicate()
        print(stdout.decode())
        print(stderr.decode())
        if p.returncode != 0:
            sys.exit(p.returncode)

def Generate_HubFile(groupfile):
    # hub.txt
    Hub = open("hub.txt", "w")
    Hub.write("hub UCSCHub \\n")
    Hub.write("shortLabel UCSCHub \\n")
    Hub.write("longLabel UCSCHub \\n")
    Hub.write("genomesFile genomes.txt \\n")
    Hub.write("email support@viascientific.com \\n")
    Hub.write("\\n")
    Hub.close()

    # genomes.txt
    genomes = open("genomes.txt", "w")
    genomes.write("genome ${genome_build_short} \\n")
    genomes.write("trackDb src/trackDb.txt \\n")
    genomes.write("\\n")
    genomes.close()
    #trackDb = open("src/trackDb.txt", "w")
    path = r'src/*.bw'
    files = glob.glob(path)
    files.sort()
    sample={}
    for i in files:
        temp=i.split('.')[0]
        temp=temp.replace('src/','')
        if temp in sample.keys():
            sample[temp].append(i.replace('src/',''))
        else:
            sample[temp]=[]
            sample[temp].append(i.replace('src/',''))
    second_layer_indent=" "*2
    third_layer_indent = " " * 14
    if not groupfile or not os.path.isfile(groupfile) or os.stat(groupfile).st_size == 0:
        #No GroupFile
        trackDb = open("src/trackDb.txt", "w")
        for i in sample.keys():
            trackDb.write('track %s\\n' %i)
            trackDb.write('shortLabel %s\\n' %i)
            trackDb.write('longLabel %s\\n' %i)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for j in sample[i]:
                trackDb.write(second_layer_indent+'track %s\\n' % j)
                trackDb.write(second_layer_indent+'bigDataUrl %s\\n' % j)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %i)
                trackDb.write('\\n')
        trackDb.close()
    else:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_to_sample={}
        for cond in condition:
            if cond not in condition_to_sample.keys():
                condition_to_sample[cond]=[]
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
            else:
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
        trackDb = open("src/trackDb.txt", "w")
        for cond in condition:
            trackDb.write('track %s\\n' %cond)
            trackDb.write('shortLabel %s\\n' %cond)
            trackDb.write('longLabel %s\\n' %cond)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for samp in condition_to_sample[cond]:
                trackDb.write(second_layer_indent+'track %s\\n' % samp)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'view Signal \\n')
                trackDb.write(second_layer_indent+'visibility full \\n')
                trackDb.write(second_layer_indent+'viewLimits 0:20 \\n')
                trackDb.write(second_layer_indent+'autoScale on \\n')
                trackDb.write(second_layer_indent+'maxHeightPixels 128:20:8 \\n')
                trackDb.write(second_layer_indent+'configurable on \\n')
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %cond)
                trackDb.write('\\n')
                for file in sample[samp]:
                    trackDb.write(third_layer_indent + 'track %s\\n' % file)
                    trackDb.write(third_layer_indent + 'bigDataUrl %s\\n' % file)
                    trackDb.write(third_layer_indent + 'shortLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'longLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'type bigWig\\n')
                    trackDb.write(third_layer_indent+'parent %s\\n' %samp)

                    trackDb.write('\\n')

        trackDb.close()



def getFileFormat(file, type):
    format = ""
    parts = file.rsplit('.', 1)
    if type == "igv_json":
        if parts[-1] == "bw":
            format =  "bigwig"
        elif parts[-1] == "bam":
            format = "bam"
        elif parts[-1] == "bed":
            format = "bed"
        elif parts[-1] == "bedgraph":
            format = "bedgraph"
        elif parts[-1] == "gff":
            format = "gff"
        elif parts[-1] == "gtf":
            format = "gtf"
    
    return format


def getUrlLib():
    # Get the basename of the original path
    gtf_source_base_name = os.path.basename("${gtf_source}")
    gtf_source_sorted = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz")
    print(gtf_source_sorted)
    gtf_source_sorted_index = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz.tbi")
    print(gtf_source_sorted_index)
    lib = {}
    if check_url_existence(gtf_source_sorted):
        lib["gtfURL"] = gtf_source_sorted
    else:
        lib["gtfURL"] = "${gtf_source}"
    if check_url_existence(gtf_source_sorted_index):
        lib["gtfIndexURL"] = gtf_source_sorted_index
    lib["fastaURL"] = "${genome_source_url}"
    lib["fastaIndexURL"] = "${genome_source_url}.fai"
    
    return lib




def Generating_Json_files(groupfile, publishWebDir):
    urlLib = getUrlLib()
    
    data = {}
    data["reference"] = {}
    data["reference"]["id"] = "${genome_build}"
    data["reference"]["name"] = "${genome_build}"
    data["reference"]["fastaURL"] = urlLib["fastaURL"]
    data["reference"]["indexURL"] = urlLib["fastaIndexURL"]
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    if cytobandurl is not None:
        data["reference"]["cytobandURL"] = cytobandurl
    if locusStr is not None:
        data["locus"] = []
        data["locus"].append(locusStr)
    data["tracks"] = []
    # prepare gtf Track
    gtfTrack = {}
    gtfTrack["name"] = "${genome_build}"
    gtfTrack["gtf"] = "gtf"
    gtfTrack["url"] = urlLib["gtfURL"]
    if "gtfIndexURL" in urlLib:
        gtfTrack["indexURL"] = urlLib["gtfIndexURL"]

    # prepare cytobands Track
    if groupfile and os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_color_dict = dict()
        for cond in condition:
            r = lambda: random.randint(0, 255)
            condition_color_dict[cond] = '#%02X%02X%02X' % (r(), r(), r())

    # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                if basename in data_parsed:
                    newdata[file] = data_parsed[basename]
                    newdata[file]["fullname"] = file

        tracks = []
        for j in newdata.keys():
            parts = j.split(".")
            format = getFileFormat(j, "igv_json")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": condition_color_dict[newdata[j]['group']],
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
    else:

        # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                newdata[file] = basename
                newdata[file] = file
        tracks = []
        for j in newdata.keys():
            format = getFileFormat(j, "igv_json")
            parts = j.split(".")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            r = lambda: random.randint(0, 255)
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": '#%02X%02X%02X' % (r(), r(), r()),
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
        
def read_group_file(groupfile: Path) -> Dict[str, Dict[str, str]]:
    if os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        groupfile = Path(groupfile)
        with groupfile.open("r") as file:
            reader = csv.DictReader(file, delimiter="\t")
            return {row["sample_name"]: row for row in reader}
    else:
        return 0

def generate_color_dict(groups: List[str]) -> Dict[str, str]:
    return {
        group: f"#{random.randint(0, 255):02X}{random.randint(0, 255):02X}{random.randint(0, 255):02X}"
        for group in groups
    }

def create_igv_session(
    data: Dict[str, Dict[str, str]], publish_web_dir: Path
) -> str:
    urlLib = getUrlLib()
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    locusStrAll = ""
    indexUrlText = ""
    cytobandURLText = ""
    gtfIndexText = ""
    
    if "fastaIndexURL" in urlLib:
        indexUrlText = f'index="{urlLib["fastaIndexURL"]}"'
    if cytobandurl is not None:
        cytobandURLText = f'cytoband="{cytobandurl}"'
    if locusStr is not None:
        locusStrAll = f'locus="{locusStr}"'
    if "gtfIndexURL" in urlLib:
        gtfIndexText = f'index="{urlLib["gtfIndexURL"]}"'
        
        
    header = '<?xml version="1.0" encoding="UTF-8" standalone="no"?>'
    session_start = f'<Session {indexUrlText} {cytobandURLText} genome="{urlLib["fastaURL"]}"  {locusStrAll} nextAutoscaleGroup="9" version="8">'
    resource_start = '<Resources>'
    resource_end = '</Resources>'
    resources = []
    tracks = []
    panel_start = '<Panel height="622" name="DataPanel" width="1456">'
    if "gtfURL" in urlLib and check_url_existence(urlLib["gtfURL"]):
        resources.append(f'<Resource {gtfIndexText} path="{urlLib["gtfURL"]}" type="gtf" name="${genome_build}"/>')
        track = f'<Track attributeKey="{urlLib["gtfURL"]}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{urlLib["gtfURL"]}" name="${genome_build}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false" type="LOG"/></Track>'
        tracks.append(track)
    if data!=0:
        groups = set(sample_data["group"] for sample_data in data.values())
        color_dict = generate_color_dict(list(groups))
        for filepath in Path('./src').glob('*'):
            print("suffix:")
            print(filepath.suffix)
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                print("2")
                if filepath.stem in data:
                    track_info = data[filepath.stem]
                    track_color = color_dict[track_info["group"]]
                    track = f'<Track altColor="{track_color}" attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" color="{track_color}" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
                else:
                    track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
    else:
        for filepath in Path('./src').glob('*'):
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                tracks.append(track)
                resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}" />'
                resources.append(resource)

    panel_end = "</Panel>"
    hidden_attributes = '<HiddenAttributes><Attribute name="DATA FILE"/><Attribute name="DATA TYPE"/><Attribute name="NAME"/></HiddenAttributes>'
    session_end = "</Session>"
    if len(resources) == 1:
        resources.insert(0, resources[0])
    if len(tracks) == 1:
        tracks.insert(0, '<Track></Track>')

    xml_content = header + session_start + resource_start + "".join(resources) + resource_end + panel_start + "".join(tracks) + panel_end + hidden_attributes + session_end
    write_xml_file(xml_content, Path("./access_IGV.xml"))


def write_xml_file(xml_content: str, output_path: Path):
    with output_path.open("w") as file:
        file.write(xml_content)

if __name__ == "__main__":
    publish_web_dir = '{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_kallisto' + "/src"
    find_and_move_folders_with_bw_files(".")
    if "${genome_build_short}" != "":
        Generate_HubFile("${group_file}")
    # Generating_Json_files("${group_file}", publish_web_dir)
    # XML File Generation
    group_data = read_group_file("${group_file}")
    create_igv_session(group_data, publish_web_dir)
    
"""
}

//* params.bed =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Kallisto_RSeQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rseqc_kallisto/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path bed
 val mate

output:
 path "*"  ,emit:g255_134_outputFileOut014_g_177 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rseqc:1.0" : "quay.io/viascientific/rseqc:1.0" }"

when:
(params.run_RSeQC && (params.run_RSeQC == "yes")) || !params.run_RSeQC

script:
run_bam_stat = params.BAM_Analysis_Module_Kallisto_RSeQC.run_bam_stat
run_read_distribution = params.BAM_Analysis_Module_Kallisto_RSeQC.run_read_distribution
run_inner_distance = params.BAM_Analysis_Module_Kallisto_RSeQC.run_inner_distance
run_junction_annotation = params.BAM_Analysis_Module_Kallisto_RSeQC.run_junction_annotation
run_junction_saturation = params.BAM_Analysis_Module_Kallisto_RSeQC.run_junction_saturation
//run_geneBody_coverage and run_infer_experiment needs subsampling
run_geneBody_coverage = params.BAM_Analysis_Module_Kallisto_RSeQC.run_geneBody_coverage
run_infer_experiment = params.BAM_Analysis_Module_Kallisto_RSeQC.run_infer_experiment
"""
# junction_saturation is memory intensive process, so execute at first in case it hits the memory limit
if [ "$run_junction_saturation" == "true" ]; then junction_saturation.py -i $bam  -r $bed -o ${name}; fi
if [ "$run_bam_stat" == "true" ]; then bam_stat.py  -i ${bam} > ${name}.bam_stat.txt; fi
if [ "$run_read_distribution" == "true" ]; then read_distribution.py  -i ${bam} -r ${bed}> ${name}.read_distribution.out; fi


if [ "$run_infer_experiment" == "true" -o "$run_geneBody_coverage" == "true" ]; then
	numAlignedReads=\$(samtools view -c -F 4 $bam)

	if [ "\$numAlignedReads" -gt 1000000 ]; then
    	echo "Read number is greater than 1000000. Subsampling..."
    	finalRead=1000000
    	fraction=\$(samtools idxstats  $bam | cut -f3 | awk -v ct=\$finalRead 'BEGIN {total=0} {total += \$1} END {print ct/total}')
    	samtools view -b -s \${fraction} $bam > ${name}_sampled.bam
    	samtools index ${name}_sampled.bam
    	if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i ${name}_sampled.bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i ${name}_sampled.bam  -r $bed -o ${name}; fi
	else
		if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i $bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i $bam  -r $bed -o ${name}; fi
	fi

fi


if [ "${mate}" == "pair" ]; then
	if [ "$run_inner_distance" == "true" ]; then inner_distance.py -i $bam  -r $bed -o ${name}.inner_distance > stdout.txt; fi
	if [ "$run_inner_distance" == "true" ]; then head -n 2 stdout.txt > ${name}.inner_distance_mean.txt; fi
fi
if [ "$run_junction_annotation" == "true" ]; then junction_annotation.py -i $bam  -r $bed -o ${name}.junction_annotation 2> ${name}.junction_annotation.log; fi
if [ -e class.log ] ; then mv class.log ${name}_class.log; fi
if [ -e log.txt ] ; then mv log.txt ${name}_log.txt; fi
if [ -e stdout.txt ] ; then mv stdout.txt ${name}_stdout.txt; fi


"""

}

igv_extention_factor = params.BAM_Analysis_Module_Kallisto_IGV_BAM2TDF_converter.igv_extention_factor
igv_window_size = params.BAM_Analysis_Module_Kallisto_IGV_BAM2TDF_converter.igv_window_size

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Kallisto_IGV_BAM2TDF_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tdf$/) "igvtools_kallisto/$filename"}
input:
 val mate
 tuple val(name), file(bam)
 path genomeSizes

output:
 path "*.tdf"  ,emit:g255_131_outputFileOut00 

when:
(params.run_IGV_TDF_Conversion && (params.run_IGV_TDF_Conversion == "yes")) || !params.run_IGV_TDF_Conversion

script:
pairedText = (params.nucleicAcidType == "dna" && mate == "pair") ? " --pairs " : ""
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
"""
$runSamtools
igvtools count -w ${igv_window_size} -e ${igv_extention_factor} ${pairedText} ${nameFinal} ${name}.tdf ${genomeSizes}
"""
}

//* params.hisat2_index =  ""  //* @input


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process HISAT2_Module_Map_HISAT2 {

input:
 val mate
 tuple val(name), file(reads)
 path hisat2index

output:
 tuple val(name), file("*.bam")  ,emit:g249_14_mapped_reads00_g249_13 
 tuple val(name), file("*.align_summary.txt")  ,emit:g249_14_outputFileTxt10_g249_2 
 tuple val(name), file("*.flagstat.txt")  ,emit:g249_14_outputFileOut22 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/hisat2:2.2.1.commit7e01700" : "quay.io/viascientific/hisat2:2.2.1.commit7e01700" }"
when:
(params.run_HISAT2 && (params.run_HISAT2 == "yes")) || !params.run_HISAT2

script:
HISAT2_parameters = params.HISAT2_Module_Map_HISAT2.HISAT2_parameters
nameAll = reads.toString()
nameArray = nameAll.split(' ')
file2 = ""
if (nameAll.contains('.gz')) {
    file1 =  nameArray[0]
    if (mate == "pair") {file2 =  nameArray[1] }
} 

"""
basename=\$(basename ${hisat2index}/*.8.ht2 | cut -d. -f1)
mkdir -p tmp
if [ "${mate}" == "pair" ]; then
    hisat2 --temp-directory tmp ${HISAT2_parameters} -x ${hisat2index}/\${basename} -1 ${file1} -2 ${file2} -S ${name}.sam &> ${name}.align_summary.txt
else
    hisat2 --temp-directory tmp ${HISAT2_parameters} -x ${hisat2index}/\${basename} -U ${file1} -S ${name}.sam &> ${name}.align_summary.txt
fi
samtools view -bS ${name}.sam > ${name}.bam
rm -rf ${name}.sam tmp
samtools flagstat ${name}.bam > ${name}.flagstat.txt
"""

}



//* autofill
//* platform
//* platform
//* autofill

process HISAT2_Module_Merge_Bam {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_sorted.*bai$/) "hisat2/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_sorted.*bam$/) "hisat2/$filename"}
input:
 tuple val(oldname), file(bamfiles)

output:
 tuple val(oldname), file("${oldname}.bam")  ,emit:g249_13_merged_bams00 
 tuple val(oldname), file("*_sorted*bai")  ,emit:g249_13_bam_index11 
 tuple val(oldname), file("*_sorted*bam")  ,emit:g249_13_sorted_bam21_g252_131 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/bowtie2-samtools:1.0.0" : "quay.io/viascientific/bowtie2-samtools:1.0.0" }"

script:
"""
num=\$(echo "${bamfiles.join(" ")}" | awk -F" " '{print NF-1}')
if [ "\${num}" -gt 0 ]; then
    samtools merge ${oldname}.bam ${bamfiles.join(" ")} && samtools sort -T ${oldname} -O bam -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
else
    mv ${bamfiles.join(" ")} ${oldname}.bam 2>/dev/null || true
    samtools sort -T ${oldname} -O bam -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
fi
"""
}

//* params.pdfbox_path =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_HISAT2_Picard {

input:
 tuple val(name), file(bam)

output:
 path "*_metrics"  ,emit:g252_121_outputFileOut00_g252_82 
 path "results/*.pdf"  ,emit:g252_121_outputFilePdf12_g252_82 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/picard:1.0" : "quay.io/viascientific/picard:1.0" }"

when:
(params.run_Picard_CollectMultipleMetrics && (params.run_Picard_CollectMultipleMetrics == "yes")) || !params.run_Picard_CollectMultipleMetrics

script:
"""
picard CollectMultipleMetrics OUTPUT=${name}_multiple.out VALIDATION_STRINGENCY=LENIENT INPUT=${bam}
mkdir results && java -jar ${params.pdfbox_path} PDFMerger *.pdf results/${name}_multi_metrics.pdf
"""
}


process BAM_Analysis_Module_HISAT2_Picard_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "picard_summary_hisat2/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rseqc_summary_hisat2/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /results\/.*.pdf$/) "picard_summary_pdf_hisat2/$filename"}
input:
 path picardOut
 val mate
 path picardPdf

output:
 path "*.tsv"  ,emit:g252_82_outputFileTSV00 
 path "results/*.pdf"  ,emit:g252_82_outputFilePdf11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

runCommand("mkdir results && mv *.pdf results/. ");

my \$indir = \$ENV{'PWD'};
my \$outd = \$ENV{'PWD'};
my @files = ();
my @outtypes = ("CollectRnaSeqMetrics", "alignment_summary_metrics", "base_distribution_by_cycle_metrics", "insert_size_metrics", "quality_by_cycle_metrics", "quality_distribution_metrics" );

foreach my \$outtype (@outtypes)
{
my \$ext="_multiple.out";
\$ext.=".\$outtype" if (\$outtype ne "CollectRnaSeqMetrics");
@files = <\$indir/*\$ext>;

my @rowheaders=();
my @libs=();
my %metricvals=();
my %histvals=();

my \$pdffile="";
my \$libname="";
foreach my \$d (@files){
  my \$libname=basename(\$d, \$ext);
  print \$libname."\\n";
  push(@libs, \$libname); 
  getMetricVals(\$d, \$libname, \\%metricvals, \\%histvals, \\@rowheaders);
}

my \$sizemetrics = keys %metricvals;
write_results("\$outd/\$outtype.stats.tsv", \\@libs,\\%metricvals, \\@rowheaders, "metric") if (\$sizemetrics>0);
my \$sizehist = keys %histvals;
write_results("\$outd/\$outtype.hist.tsv", \\@libs,\\%histvals, "none", "nt") if (\$sizehist>0);

}

sub write_results
{
  my (\$outfile, \$libs, \$vals, \$rowheaders, \$name )=@_;
  open(OUT, ">\$outfile");
  print OUT "\$name\\t".join("\\t", @{\$libs})."\\n";
  my \$size=0;
  \$size=scalar(@{\${\$vals}{\${\$libs}[0]}}) if(exists \${\$libs}[0] and exists \${\$vals}{\${\$libs}[0]} );
  
  for (my \$i=0; \$i<\$size;\$i++)
  { 
    my \$rowname=\$i;
    \$rowname = \${\$rowheaders}[\$i] if (\$name=~/metric/);
    print OUT \$rowname;
    foreach my \$lib (@{\$libs})
    {
      print OUT "\\t".\${\${\$vals}{\$lib}}[\$i];
    } 
    print OUT "\\n";
  }
  close(OUT);
}

sub getMetricVals{
  my (\$filename, \$libname, \$metricvals, \$histvals,\$rowheaders)=@_;
  if (-e \$filename){
     my \$nextisheader=0;
     my \$nextisvals=0;
     my \$nexthist=0;
     open(IN, \$filename);
     while(my \$line=<IN>)
     {
       chomp(\$line);
       @{\$rowheaders}=split(/\\t/, \$line) if (\$nextisheader && !scalar(@{\$rowheaders})); 
       if (\$nextisvals) {
         @{\${\$metricvals}{\$libname}}=split(/\\t/, \$line);
         \$nextisvals=0;
       }
       if(\$nexthist){
          my @vals=split(/[\\s\\t]+/,\$line); 
          push(@{\${\$histvals}{\$libname}}, \$vals[1]) if (exists \$vals[1]);
       }
       \$nextisvals=1 if (\$nextisheader); \$nextisheader=0;
       \$nextisheader=1 if (\$line=~/METRICS CLASS/);
       \$nexthist=1 if (\$line=~/normalized_position/);
     } 
  }
  
}


sub runCommand {
	my (\$com) = @_;
	if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
	if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process BAM_Analysis_Module_HISAT2_bam_sort_index {

input:
 tuple val(name), file(bam)

output:
 tuple val(name), file("bam/*.bam"), file("bam/*.bam.bai")  ,emit:g252_143_bam_bai00_g252_134 

when:
params.run_BigWig_Conversion == "yes" || params.run_RSeQC == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}

"""
$runSamtools
mkdir -p bam
mv ${name}_sorted.bam ${name}_sorted.bam.bai bam/.
"""
}



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bw$/) "bigwig_hisat2/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path genomeSizes

output:
 path "*.bw" ,optional:true  ,emit:g252_142_outputFileBw00 
 path "publish/*.bw" ,optional:true  ,emit:g252_142_publishBw10_g252_145 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/deeptools:3.5.4--pyhdfd78af_1" : "quay.io/viascientific/deeptools:3.5.4--pyhdfd78af_1" }"

when:
params.run_BigWig_Conversion == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = ""
    nameFinal = nameAll
} else {
    runSamtools = "mv $bam ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
deeptools_parameters = params.BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter.deeptools_parameters
visualize_bigwig_in_reports = params.BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter.visualize_bigwig_in_reports

"""
$runSamtools
bamCoverage ${deeptools_parameters}  -b ${nameFinal} -o ${name}.bw 

if [ "${visualize_bigwig_in_reports}" == "yes" ]; then
	mkdir -p publish
	mv ${name}.bw publish/.
fi
"""

}


process BAM_Analysis_Module_HISAT2_Genome_Browser {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "genome_browser_hisat2/$filename"}
input:
 path bigwigs
 path "group.txt"

output:
 path "*"  ,emit:g252_145_bigWig_file00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/python-basics:3.0" : "quay.io/viascientific/python-basics:3.0" }"

when:
(bams && bams.size() > 0 && bams.every { !it.startsWith("NO_FILE") }) || (beds && beds.size() > 0 && beds.every { !it.startsWith("NO_FILE") } ) || (bigwigs && bigwigs.size() > 0 && bigwigs.every { !it.startsWith("NO_FILE") } )

script:
genome_build = ""
group_file = "group.txt"
try { bam_files = bams } catch (MissingPropertyException e) { bam_files = [] }
try { bed_files = beds } catch (MissingPropertyException e) { bed_files = [] }
try { bigwig_files = bigwigs } catch (MissingPropertyException e) { bigwig_files = [] }
try { genome_build = params.genome_build ? params.genome_build : "genome" } catch (MissingPropertyException e) { genome_build = "genome" }
try { gtf_source = params.gtf_source ? params.gtf_source : gtf_source } catch (MissingPropertyException e) { gtf_source = "" }

if (params.genome_source){
	genome_source_url = params.genome_source
	genome_source_file = ""
} else if (genome_src) {
	genome_source_url ='{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_hisat2' + "/src/genome.fa"
	genome_source_file = genome_src
}


sourceFiles=[]
sourceFiles = bam_files + bed_files + bigwig_files
sourceFiles = sourceFiles.findAll { !it.startsWith("NO_FILE") }
sourceFiles = sourceFiles.join(" ")

genome_build_map = [
    "mm10": "mm10",
    "hg19": "hg19",
    "hg38": "hg38",
    "rn6": "rn6",
    "GRCz11": "GRCz11",
    "ce11": "ce11",
    "dm6": "dm6",
    "sacCer3": "sacCer3",
    "ASM294v2": "ASM294v2",
    "ASM584v2": "ASM584v2",
    "canFam3": "canFam3"
]

genome_build_short = ""
genome_build_map.each { key, value ->
    if (genome_build.contains(key)) {
        genome_build_short = value
    }
}

"""
#!/usr/bin/env python3

import glob,json,os,sys,csv,random,shutil,requests,subprocess
from pathlib import Path
from typing import Dict, List
import xml.etree.ElementTree as ET
from urllib.parse import urlparse

def is_valid_url_string(url):
    try:
        result = urlparse(url)
        # A URL is considered valid if it has a scheme and netloc
        return all([result.scheme, result.netloc])
    except ValueError:
        return False

def check_url_existence(url):
    if not is_valid_url_string(url):
        print(f"Invalid URL: {url}")
        return False
    try:
        response = requests.head(url, allow_redirects=True)
        # Check if the status code is in the success range (200-399)
        return 200 <= response.status_code < 400
    except requests.RequestException as e:
        print(f"Request failed: {e}")
        return False

def get_lib_val(str, libname):
    locusLib = {}
    # MYC locations
    locusLib["hg19"] = "chr8:128,746,315-128,755,680"
    locusLib["hg38"] = "chr8:127,733,434-127,744,951"
    locusLib["mm10"] = "chr15:61,983,341-61,992,361"
    locusLib["rn6"] = "chr7:102,584,313-102,593,240"
    locusLib["dm6"] = "chrX:3,371,159-3,393,697"
    locusLib["canFam3"] = "chr13:25,198,772-25,207,309"

    cytobandLib = {}
    cytobandLib["hg19"] = "https://igv-genepattern-org.s3.amazonaws.com/genomes/seq/hg19/cytoBand.txt"
    cytobandLib["hg38"] = "https://s3.amazonaws.com/igv.org.genomes/hg38/annotations/cytoBandIdeo.txt.gz"
    cytobandLib["mm10"] = "https://s3.amazonaws.com/igv.broadinstitute.org/annotations/mm10/cytoBandIdeo.txt.gz"
    cytobandLib["rn6"] = "https://s3.amazonaws.com/igv.org.genomes/rn6/cytoBand.txt.gz"
    cytobandLib["dm6"] = "https://s3.amazonaws.com/igv.org.genomes/dm6/cytoBandIdeo.txt.gz"
    cytobandLib["ce11"] = "https://s3.amazonaws.com/igv.org.genomes/ce11/cytoBandIdeo.txt.gz"
    cytobandLib["canFam3"] = "https://s3.amazonaws.com/igv.org.genomes/canFam3/cytoBandIdeo.txt.gz"
    
    lib = {}
    if libname == "cytoband":
        lib = cytobandLib
    elif libname == "locus":
        lib = locusLib
    
    for key, value in lib.items():
        if key.lower() in str.lower():
            return value
    return None

def find_and_move_folders_with_bw_files(start_dir):
    source_dir = "src"
    if os.path.exists(source_dir)!=True:
        os.makedirs(source_dir)
    subprocess.getoutput(f"cp ${sourceFiles} {source_dir}/. ")
    if os.path.exists("${genome_source_file}")==True:
        subprocess.getoutput(f"cp ${genome_source_file} {source_dir}/genome.fa")
        cmd = ["samtools", "faidx", f"{source_dir}/genome.fa"]
        p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        stdout, stderr = p.communicate()
        print(stdout.decode())
        print(stderr.decode())
        if p.returncode != 0:
            sys.exit(p.returncode)

def Generate_HubFile(groupfile):
    # hub.txt
    Hub = open("hub.txt", "w")
    Hub.write("hub UCSCHub \\n")
    Hub.write("shortLabel UCSCHub \\n")
    Hub.write("longLabel UCSCHub \\n")
    Hub.write("genomesFile genomes.txt \\n")
    Hub.write("email support@viascientific.com \\n")
    Hub.write("\\n")
    Hub.close()

    # genomes.txt
    genomes = open("genomes.txt", "w")
    genomes.write("genome ${genome_build_short} \\n")
    genomes.write("trackDb src/trackDb.txt \\n")
    genomes.write("\\n")
    genomes.close()
    #trackDb = open("src/trackDb.txt", "w")
    path = r'src/*.bw'
    files = glob.glob(path)
    files.sort()
    sample={}
    for i in files:
        temp=i.split('.')[0]
        temp=temp.replace('src/','')
        if temp in sample.keys():
            sample[temp].append(i.replace('src/',''))
        else:
            sample[temp]=[]
            sample[temp].append(i.replace('src/',''))
    second_layer_indent=" "*2
    third_layer_indent = " " * 14
    if not groupfile or not os.path.isfile(groupfile) or os.stat(groupfile).st_size == 0:
        #No GroupFile
        trackDb = open("src/trackDb.txt", "w")
        for i in sample.keys():
            trackDb.write('track %s\\n' %i)
            trackDb.write('shortLabel %s\\n' %i)
            trackDb.write('longLabel %s\\n' %i)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for j in sample[i]:
                trackDb.write(second_layer_indent+'track %s\\n' % j)
                trackDb.write(second_layer_indent+'bigDataUrl %s\\n' % j)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %i)
                trackDb.write('\\n')
        trackDb.close()
    else:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_to_sample={}
        for cond in condition:
            if cond not in condition_to_sample.keys():
                condition_to_sample[cond]=[]
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
            else:
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
        trackDb = open("src/trackDb.txt", "w")
        for cond in condition:
            trackDb.write('track %s\\n' %cond)
            trackDb.write('shortLabel %s\\n' %cond)
            trackDb.write('longLabel %s\\n' %cond)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for samp in condition_to_sample[cond]:
                trackDb.write(second_layer_indent+'track %s\\n' % samp)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'view Signal \\n')
                trackDb.write(second_layer_indent+'visibility full \\n')
                trackDb.write(second_layer_indent+'viewLimits 0:20 \\n')
                trackDb.write(second_layer_indent+'autoScale on \\n')
                trackDb.write(second_layer_indent+'maxHeightPixels 128:20:8 \\n')
                trackDb.write(second_layer_indent+'configurable on \\n')
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %cond)
                trackDb.write('\\n')
                for file in sample[samp]:
                    trackDb.write(third_layer_indent + 'track %s\\n' % file)
                    trackDb.write(third_layer_indent + 'bigDataUrl %s\\n' % file)
                    trackDb.write(third_layer_indent + 'shortLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'longLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'type bigWig\\n')
                    trackDb.write(third_layer_indent+'parent %s\\n' %samp)

                    trackDb.write('\\n')

        trackDb.close()



def getFileFormat(file, type):
    format = ""
    parts = file.rsplit('.', 1)
    if type == "igv_json":
        if parts[-1] == "bw":
            format =  "bigwig"
        elif parts[-1] == "bam":
            format = "bam"
        elif parts[-1] == "bed":
            format = "bed"
        elif parts[-1] == "bedgraph":
            format = "bedgraph"
        elif parts[-1] == "gff":
            format = "gff"
        elif parts[-1] == "gtf":
            format = "gtf"
    
    return format


def getUrlLib():
    # Get the basename of the original path
    gtf_source_base_name = os.path.basename("${gtf_source}")
    gtf_source_sorted = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz")
    print(gtf_source_sorted)
    gtf_source_sorted_index = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz.tbi")
    print(gtf_source_sorted_index)
    lib = {}
    if check_url_existence(gtf_source_sorted):
        lib["gtfURL"] = gtf_source_sorted
    else:
        lib["gtfURL"] = "${gtf_source}"
    if check_url_existence(gtf_source_sorted_index):
        lib["gtfIndexURL"] = gtf_source_sorted_index
    lib["fastaURL"] = "${genome_source_url}"
    lib["fastaIndexURL"] = "${genome_source_url}.fai"
    
    return lib




def Generating_Json_files(groupfile, publishWebDir):
    urlLib = getUrlLib()
    
    data = {}
    data["reference"] = {}
    data["reference"]["id"] = "${genome_build}"
    data["reference"]["name"] = "${genome_build}"
    data["reference"]["fastaURL"] = urlLib["fastaURL"]
    data["reference"]["indexURL"] = urlLib["fastaIndexURL"]
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    if cytobandurl is not None:
        data["reference"]["cytobandURL"] = cytobandurl
    if locusStr is not None:
        data["locus"] = []
        data["locus"].append(locusStr)
    data["tracks"] = []
    # prepare gtf Track
    gtfTrack = {}
    gtfTrack["name"] = "${genome_build}"
    gtfTrack["gtf"] = "gtf"
    gtfTrack["url"] = urlLib["gtfURL"]
    if "gtfIndexURL" in urlLib:
        gtfTrack["indexURL"] = urlLib["gtfIndexURL"]

    # prepare cytobands Track
    if groupfile and os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_color_dict = dict()
        for cond in condition:
            r = lambda: random.randint(0, 255)
            condition_color_dict[cond] = '#%02X%02X%02X' % (r(), r(), r())

    # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                if basename in data_parsed:
                    newdata[file] = data_parsed[basename]
                    newdata[file]["fullname"] = file

        tracks = []
        for j in newdata.keys():
            parts = j.split(".")
            format = getFileFormat(j, "igv_json")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": condition_color_dict[newdata[j]['group']],
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
    else:

        # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                newdata[file] = basename
                newdata[file] = file
        tracks = []
        for j in newdata.keys():
            format = getFileFormat(j, "igv_json")
            parts = j.split(".")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            r = lambda: random.randint(0, 255)
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": '#%02X%02X%02X' % (r(), r(), r()),
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
        
def read_group_file(groupfile: Path) -> Dict[str, Dict[str, str]]:
    if os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        groupfile = Path(groupfile)
        with groupfile.open("r") as file:
            reader = csv.DictReader(file, delimiter="\t")
            return {row["sample_name"]: row for row in reader}
    else:
        return 0

def generate_color_dict(groups: List[str]) -> Dict[str, str]:
    return {
        group: f"#{random.randint(0, 255):02X}{random.randint(0, 255):02X}{random.randint(0, 255):02X}"
        for group in groups
    }

def create_igv_session(
    data: Dict[str, Dict[str, str]], publish_web_dir: Path
) -> str:
    urlLib = getUrlLib()
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    locusStrAll = ""
    indexUrlText = ""
    cytobandURLText = ""
    gtfIndexText = ""
    
    if "fastaIndexURL" in urlLib:
        indexUrlText = f'index="{urlLib["fastaIndexURL"]}"'
    if cytobandurl is not None:
        cytobandURLText = f'cytoband="{cytobandurl}"'
    if locusStr is not None:
        locusStrAll = f'locus="{locusStr}"'
    if "gtfIndexURL" in urlLib:
        gtfIndexText = f'index="{urlLib["gtfIndexURL"]}"'
        
        
    header = '<?xml version="1.0" encoding="UTF-8" standalone="no"?>'
    session_start = f'<Session {indexUrlText} {cytobandURLText} genome="{urlLib["fastaURL"]}"  {locusStrAll} nextAutoscaleGroup="9" version="8">'
    resource_start = '<Resources>'
    resource_end = '</Resources>'
    resources = []
    tracks = []
    panel_start = '<Panel height="622" name="DataPanel" width="1456">'
    if "gtfURL" in urlLib and check_url_existence(urlLib["gtfURL"]):
        resources.append(f'<Resource {gtfIndexText} path="{urlLib["gtfURL"]}" type="gtf" name="${genome_build}"/>')
        track = f'<Track attributeKey="{urlLib["gtfURL"]}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{urlLib["gtfURL"]}" name="${genome_build}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false" type="LOG"/></Track>'
        tracks.append(track)
    if data!=0:
        groups = set(sample_data["group"] for sample_data in data.values())
        color_dict = generate_color_dict(list(groups))
        for filepath in Path('./src').glob('*'):
            print("suffix:")
            print(filepath.suffix)
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                print("2")
                if filepath.stem in data:
                    track_info = data[filepath.stem]
                    track_color = color_dict[track_info["group"]]
                    track = f'<Track altColor="{track_color}" attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" color="{track_color}" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
                else:
                    track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
    else:
        for filepath in Path('./src').glob('*'):
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                tracks.append(track)
                resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}" />'
                resources.append(resource)

    panel_end = "</Panel>"
    hidden_attributes = '<HiddenAttributes><Attribute name="DATA FILE"/><Attribute name="DATA TYPE"/><Attribute name="NAME"/></HiddenAttributes>'
    session_end = "</Session>"
    if len(resources) == 1:
        resources.insert(0, resources[0])
    if len(tracks) == 1:
        tracks.insert(0, '<Track></Track>')

    xml_content = header + session_start + resource_start + "".join(resources) + resource_end + panel_start + "".join(tracks) + panel_end + hidden_attributes + session_end
    write_xml_file(xml_content, Path("./access_IGV.xml"))


def write_xml_file(xml_content: str, output_path: Path):
    with output_path.open("w") as file:
        file.write(xml_content)

if __name__ == "__main__":
    publish_web_dir = '{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_hisat2' + "/src"
    find_and_move_folders_with_bw_files(".")
    if "${genome_build_short}" != "":
        Generate_HubFile("${group_file}")
    # Generating_Json_files("${group_file}", publish_web_dir)
    # XML File Generation
    group_data = read_group_file("${group_file}")
    create_igv_session(group_data, publish_web_dir)
    
"""
}

//* params.bed =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_HISAT2_RSeQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rseqc_hisat2/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path bed
 val mate

output:
 path "*"  ,emit:g252_134_outputFileOut09_g_177 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rseqc:1.0" : "quay.io/viascientific/rseqc:1.0" }"

when:
(params.run_RSeQC && (params.run_RSeQC == "yes")) || !params.run_RSeQC

script:
run_bam_stat = params.BAM_Analysis_Module_HISAT2_RSeQC.run_bam_stat
run_read_distribution = params.BAM_Analysis_Module_HISAT2_RSeQC.run_read_distribution
run_inner_distance = params.BAM_Analysis_Module_HISAT2_RSeQC.run_inner_distance
run_junction_annotation = params.BAM_Analysis_Module_HISAT2_RSeQC.run_junction_annotation
run_junction_saturation = params.BAM_Analysis_Module_HISAT2_RSeQC.run_junction_saturation
//run_geneBody_coverage and run_infer_experiment needs subsampling
run_geneBody_coverage = params.BAM_Analysis_Module_HISAT2_RSeQC.run_geneBody_coverage
run_infer_experiment = params.BAM_Analysis_Module_HISAT2_RSeQC.run_infer_experiment
"""
# junction_saturation is memory intensive process, so execute at first in case it hits the memory limit
if [ "$run_junction_saturation" == "true" ]; then junction_saturation.py -i $bam  -r $bed -o ${name}; fi
if [ "$run_bam_stat" == "true" ]; then bam_stat.py  -i ${bam} > ${name}.bam_stat.txt; fi
if [ "$run_read_distribution" == "true" ]; then read_distribution.py  -i ${bam} -r ${bed}> ${name}.read_distribution.out; fi


if [ "$run_infer_experiment" == "true" -o "$run_geneBody_coverage" == "true" ]; then
	numAlignedReads=\$(samtools view -c -F 4 $bam)

	if [ "\$numAlignedReads" -gt 1000000 ]; then
    	echo "Read number is greater than 1000000. Subsampling..."
    	finalRead=1000000
    	fraction=\$(samtools idxstats  $bam | cut -f3 | awk -v ct=\$finalRead 'BEGIN {total=0} {total += \$1} END {print ct/total}')
    	samtools view -b -s \${fraction} $bam > ${name}_sampled.bam
    	samtools index ${name}_sampled.bam
    	if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i ${name}_sampled.bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i ${name}_sampled.bam  -r $bed -o ${name}; fi
	else
		if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i $bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i $bam  -r $bed -o ${name}; fi
	fi

fi


if [ "${mate}" == "pair" ]; then
	if [ "$run_inner_distance" == "true" ]; then inner_distance.py -i $bam  -r $bed -o ${name}.inner_distance > stdout.txt; fi
	if [ "$run_inner_distance" == "true" ]; then head -n 2 stdout.txt > ${name}.inner_distance_mean.txt; fi
fi
if [ "$run_junction_annotation" == "true" ]; then junction_annotation.py -i $bam  -r $bed -o ${name}.junction_annotation 2> ${name}.junction_annotation.log; fi
if [ -e class.log ] ; then mv class.log ${name}_class.log; fi
if [ -e log.txt ] ; then mv log.txt ${name}_log.txt; fi
if [ -e stdout.txt ] ; then mv stdout.txt ${name}_stdout.txt; fi


"""

}

igv_extention_factor = params.BAM_Analysis_Module_HISAT2_IGV_BAM2TDF_converter.igv_extention_factor
igv_window_size = params.BAM_Analysis_Module_HISAT2_IGV_BAM2TDF_converter.igv_window_size

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_HISAT2_IGV_BAM2TDF_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tdf$/) "igvtools_hisat2/$filename"}
input:
 val mate
 tuple val(name), file(bam)
 path genomeSizes

output:
 path "*.tdf"  ,emit:g252_131_outputFileOut00 

when:
(params.run_IGV_TDF_Conversion && (params.run_IGV_TDF_Conversion == "yes")) || !params.run_IGV_TDF_Conversion

script:
pairedText = (params.nucleicAcidType == "dna" && mate == "pair") ? " --pairs " : ""
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
"""
$runSamtools
igvtools count -w ${igv_window_size} -e ${igv_extention_factor} ${pairedText} ${nameFinal} ${name}.tdf ${genomeSizes}
"""
}


process HISAT2_Module_HISAT2_Summary {

input:
 tuple val(name), file(alignSum)

output:
 path "*.tsv"  ,emit:g249_2_outputFile00_g249_10 
 val "hisat2_alignment_sum"  ,emit:g249_2_name11_g249_10 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

my %tsv;
my @headers = ();
my \$name = "${name}";


alteredAligned();

my @keys = keys %tsv;
my \$summary = "\$name"."_hisat_sum.tsv";
my \$header_string = join("\\t", @headers);
`echo "\$header_string" > \$summary`;
foreach my \$key (@keys){
	my \$values = join("\\t", @{ \$tsv{\$key} });
	`echo "\$values" >> \$summary`;
}


sub alteredAligned
{
	my @files = qw(${alignSum});
	my \$multimappedSum;
	my \$alignedSum;
	my \$inputCountSum;
	push(@headers, "Sample");
    push(@headers, "Total Reads");
	push(@headers, "Multimapped Reads Aligned (HISAT2)");
	push(@headers, "Unique Reads Aligned (HISAT2)");
	foreach my \$file (@files){
		my \$multimapped;
		my \$aligned;
		my \$inputCount;
		chomp(\$inputCount = `cat \$file | grep 'reads; of these:' | awk '{sum+=\\\$1} END {print sum}'`);
		chomp(\$aligned = `cat \$file | grep 'aligned.*exactly 1 time' | awk '{sum+=\\\$1} END {print sum}'`);
		chomp(\$multimapped = `cat \$file | grep 'aligned.*>1 times' | awk '{sum+=\\\$1} END {print sum}'`);
		\$multimappedSum += int(\$multimapped);
        \$alignedSum += int(\$aligned);
        \$inputCountSum += int(\$inputCount);
	}
	\$tsv{\$name} = [\$name, \$inputCountSum];
	push(@{\$tsv{\$name}}, \$multimappedSum);
	push(@{\$tsv{\$name}}, \$alignedSum);
}
"""

}


process HISAT2_Module_Merge_TSV_Files {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}.tsv$/) "hisat2_summary/$filename"}
input:
 path tsv
 val outputFileName

output:
 path "${name}.tsv"  ,emit:g249_10_outputFileTSV02_g_198 

errorStrategy 'retry'
maxRetries 3

script:
name = outputFileName[0]
"""    
awk 'FNR==1 && NR!=1 {  getline; } 1 {print} ' *.tsv > ${name}.tsv
"""
}

//* params.rsem_ref_using_star_index =  ""  //* @input
//* params.rsem_ref_using_bowtie2_index =  ""  //* @input
//* params.rsem_ref_using_bowtie_index =  ""  //* @input
//* @style @condition:{no_bam_output="false", output_genome_bam}, {no_bam_output="true"} @multicolumn:{no_bam_output, output_genome_bam}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 40
}
//* platform
//* platform
//* autofill


process RSEM_module_RSEM {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /pipe.rsem.${name}$/) "rsem/$filename"}
input:
 val mate
 tuple val(name), file(reads)
 path rsemIndex

output:
 path "pipe.rsem.${name}"  ,emit:g250_26_rsemOut00_g250_21 
 tuple val(name), file("pipe.rsem.*/*.genome.bam") ,optional:true  ,emit:g250_26_bam_file11_g251_131 

stageOutMode 'copy'
container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rsem:1.0" : "quay.io/viascientific/rsem:1.0" }"

when:
(params.run_RSEM && (params.run_RSEM == "yes")) || !params.run_RSEM

script:
RSEM_reference_type = params.RSEM_module_RSEM.RSEM_reference_type
RSEM_parameters = params.RSEM_module_RSEM.RSEM_parameters
no_bam_output = params.RSEM_module_RSEM.no_bam_output
output_genome_bam = params.RSEM_module_RSEM.output_genome_bam
sense_antisense = params.RSEM_module_RSEM.sense_antisense

nameAll = reads.toString()
nameArray = nameAll.split(' ')
def file2=""
if (nameAll.contains('.gz')) {
    file1 =  nameArray[0] - '.gz' 
    if (mate == "pair") {file2 =  nameArray[1] - '.gz'}
    runGzip = "ls *.gz | xargs -i echo gzip -df {} | sh"
} 
noBamText = ""
genome_BamText = ""

if (output_genome_bam.toString() != "false"){
	genome_BamText = "--output-genome-bam"
	// to prevent "two mates are aligned to two different transcripts" error, we use --star-output-genome-bam
	// so we need to sort bam file after rsem
	if (RSEM_reference_type == "star"){
		genome_BamText = "--star-output-genome-bam"
	}
}

if (no_bam_output.toString() != "false"){
    noBamText = "--no-bam-output"
    genome_BamText = ""
} 


refType = ""
finalReads = ""
if (RSEM_reference_type == "star"){
    refType = "--star --star-gzipped-read-file"
    runGzip = ''
    finalReads= "${reads}"
} else if (RSEM_reference_type == "bowtie2"){
    refType = "--bowtie2"
    finalReads= "${file1} ${file2}"
} else if (RSEM_reference_type == "bowtie"){
    refType = ""
    finalReads= "${file1} ${file2}"
}
"""
basename=\$(basename ${rsemIndex}/*.ti | cut -d. -f1)
rsemRef=${rsemIndex}/\${basename}
$runGzip
mkdir -p pipe.rsem.${name}

if [ "${mate}" == "pair" ]; then
    echo "rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --paired-end ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.${name}"
    rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --paired-end ${finalReads}  \${rsemRef} pipe.rsem.${name}/rsem.out.${name}
	if [ "${sense_antisense}" == "Yes" ]; then
		 rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --forward-prob 1 --paired-end ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.forward.${name}
		 rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --forward-prob 0 --paired-end ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.reverse.${name}
	fi
else
    echo "rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText}  ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.${name}"
    rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText}  ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.${name}
	if [ "${sense_antisense}" == "Yes" ]; then
	    rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --forward-prob 1 ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.forward.${name}
    	rsem-calculate-expression ${refType} -p ${task.cpus} ${RSEM_parameters} ${genome_BamText} ${noBamText} --forward-prob 0 ${finalReads} \${rsemRef} pipe.rsem.${name}/rsem.out.reverse.${name}
	fi
fi

## --star-output-genome-bam flag creates unsorted STAR genome bam
if [ -e "pipe.rsem.${name}/rsem.out.${name}.STAR.genome.bam" ] ; then
	mv pipe.rsem.${name}/rsem.out.${name}.STAR.genome.bam pipe.rsem.${name}/rsem.out.${name}.genome.bam
fi

if [ -e "pipe.rsem.${name}/rsem.out.${name}.genome.bam" ] ; then
    mv pipe.rsem.${name}/rsem.out.${name}.genome.bam pipe.rsem.${name}/rsem.out.${name}.genome.unsorted.bam
    samtools sort -o pipe.rsem.${name}/rsem.out.${name}.genome.bam pipe.rsem.${name}/rsem.out.${name}.genome.unsorted.bam
    rm pipe.rsem.${name}/rsem.out.${name}.genome.unsorted.bam
fi
"""

}

//* autofill
//* platform
//* platform
//* autofill

process RSEM_module_RSEM_Alignment_Summary {

input:
 path rsemDir

output:
 path "rsem_alignment_sum.tsv"  ,emit:g250_17_outputFileTSV03_g_198 

disk 1000.GB 
script:
"""

#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;
my \$indir = \$ENV{'PWD'};

opendir D, \$indir or die "Could not open \$indir";
my @alndirs = sort { \$a cmp \$b } grep /^pipe/, readdir(D);
closedir D;

my @a=();
my %b=();
my %c=();
my \$i=0;
my @headers = ();
my %tsv;
foreach my \$d (@alndirs){
    my \$dir = "\${indir}/\$d";
    my \$libname=\$d;
    \$libname=~s/pipe\\.rsem\\.//;
    my \$multimapped;
    my \$aligned;
    my \$total;
    
    chomp(\$total = `awk 'NR == 1 {print \\\$4}' \${dir}/rsem.out.\$libname.stat/rsem.out.\$libname.cnt`);
    chomp(\$aligned = `awk 'NR == 1 {print \\\$2}' \${dir}/rsem.out.\$libname.stat/rsem.out.\$libname.cnt`);
    chomp(\$multimapped = `awk 'NR == 2 {print \\\$2}' \${dir}/rsem.out.\$libname.stat/rsem.out.\$libname.cnt`);
    \$tsv{\$libname}=[\$libname, \$total];
    push(@{\$tsv{\$libname}}, \$multimapped);
    push(@{\$tsv{\$libname}}, (int(\$aligned) - int(\$multimapped))."");
}


push(@headers, "Sample");
push(@headers, "Total Reads");
push(@headers, "Multimapped Reads Aligned (RSEM)");
push(@headers, "Unique Aligned Reads (RSEM)");


my @keys = keys %tsv;
my \$summary = "rsem_alignment_sum.tsv";
my \$header_string = join("\\t", @headers);
`echo "\$header_string" > \$summary`;
foreach my \$key (@keys){
    my \$values = join("\\t", @{ \$tsv{\$key} });
        `echo "\$values" >> \$summary`;
}
"""
}

//* autofill
//* platform
//* platform
//* autofill

process RSEM_module_RSEM_Count {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rsem_summary/$filename"}
input:
 path rsemOut

output:
 path "*.tsv"  ,emit:g250_21_outputFile00_g292_42 

script:
if (params.gtf){
	gtf=params.gtf
}
if (params.senseantisense){
	senseantisense = params.senseantisense
}
"""
#!/usr/bin/env perl

my %tf = (
        expected_count => 4,
        tpm => 5,
        fpkm => 6,
    );

my \$indir = \$ENV{'PWD'};
\$outdir = \$ENV{'PWD'};

my @sense_antisense = ("", ".forward", ".reverse");
my @gene_iso_ar = ("genes", "isoforms");
my @tpm_fpkm_expectedCount_ar = ("expected_count", "tpm");
for(\$m = 0; \$m <= \$#sense_antisense; \$m++) {
	my \$sa = \$sense_antisense[\$m];
	for(\$l = 0; \$l <= \$#gene_iso_ar; \$l++) {
	    my \$gene_iso = \$gene_iso_ar[\$l];
	    for(\$ll = 0; \$ll <= \$#tpm_fpkm_expectedCount_ar; \$ll++) {
	        my \$tpm_fpkm_expectedCount = \$tpm_fpkm_expectedCount_ar[\$ll];
	
	        opendir D, \$indir or die "Could not open \$indir\n";
	        my @alndirs = sort { \$a cmp \$b } grep /^pipe/, readdir(D);
	        closedir D;
	    
	        my @a=();
	        my %b=();
	        my %c=();
	        my \$i=0;
	        my \$saexist=0;
	        foreach my \$d (@alndirs){ 
	            my \$dir = "\${indir}/\$d";
	            print \$d."\n";
	            my \$libname=\$d;
	            \$libname=~s/pipe\\.rsem\\.//;
	    
	            \$i++;
	            \$a[\$i]=\$libname;
	            if (-e "\${dir}/rsem.out\$sa.\$libname.\$gene_iso.results"){
	            	\$saexist=1;
	         
		            open IN,"\${dir}/rsem.out\$sa.\$libname.\$gene_iso.results";
		            \$_=<IN>;
		            while(<IN>)
		            {
		                my @v=split; 
		                \$b{\$v[0]}{\$i}=\$v[\$tf{\$tpm_fpkm_expectedCount}];
		                \$c{\$v[0]}=\$v[1];
		            }
		            close IN;
	            }
	        }
	        if (\$saexist==1){
		        my \$outfile="\${indir}/\${gene_iso}\${sa}_expression_"."\$tpm_fpkm_expectedCount".".tsv";
		        open OUT, ">\$outfile";
		        if (\$gene_iso ne "isoforms") {
		            print OUT "gene\ttranscript";
		        } else {
		            print OUT "transcript\tgene";
		        }
		    
		        for(my \$j=1;\$j<=\$i;\$j++) {
		            print OUT "\t\$a[\$j]";
		        }
		        print OUT "\n";
		    
		        foreach my \$key (keys %b) {
		            print OUT "\$key\t\$c{\$key}";
		            for(my \$j=1;\$j<=\$i;\$j++){
		                print OUT "\t\$b{\$key}{\$j}";
		            }
		            print OUT "\n";
		        }
		        close OUT;
		        if (\$sa eq ".reverse"){
		        	my \$com = "perl ${senseantisense} ${gtf} \${indir}/\${gene_iso}.forward_expression_\${tpm_fpkm_expectedCount}.tsv \${indir}/\${gene_iso}\${sa}_expression_\${tpm_fpkm_expectedCount}.tsv";
		        	`\$com`;
		        	\$com = "rm -rf \${indir}/\${gene_iso}.forward_expression_\${tpm_fpkm_expectedCount}.tsv \${indir}/\${gene_iso}\${sa}_expression_\${tpm_fpkm_expectedCount}.tsv";
		        	`\$com`;
		        }
	        }
	    }
	}
}
"""
}

//* params.pdfbox_path =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_RSEM_Picard {

input:
 tuple val(name), file(bam)

output:
 path "*_metrics"  ,emit:g251_121_outputFileOut00_g251_82 
 path "results/*.pdf"  ,emit:g251_121_outputFilePdf12_g251_82 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/picard:1.0" : "quay.io/viascientific/picard:1.0" }"

when:
(params.run_Picard_CollectMultipleMetrics && (params.run_Picard_CollectMultipleMetrics == "yes")) || !params.run_Picard_CollectMultipleMetrics

script:
"""
picard CollectMultipleMetrics OUTPUT=${name}_multiple.out VALIDATION_STRINGENCY=LENIENT INPUT=${bam}
mkdir results && java -jar ${params.pdfbox_path} PDFMerger *.pdf results/${name}_multi_metrics.pdf
"""
}


process BAM_Analysis_Module_RSEM_Picard_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "picard_summary_rsem/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rseqc_summary_rsem/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /results\/.*.pdf$/) "picard_summary_pdf_rsem/$filename"}
input:
 path picardOut
 val mate
 path picardPdf

output:
 path "*.tsv"  ,emit:g251_82_outputFileTSV00 
 path "results/*.pdf"  ,emit:g251_82_outputFilePdf11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

runCommand("mkdir results && mv *.pdf results/. ");

my \$indir = \$ENV{'PWD'};
my \$outd = \$ENV{'PWD'};
my @files = ();
my @outtypes = ("CollectRnaSeqMetrics", "alignment_summary_metrics", "base_distribution_by_cycle_metrics", "insert_size_metrics", "quality_by_cycle_metrics", "quality_distribution_metrics" );

foreach my \$outtype (@outtypes)
{
my \$ext="_multiple.out";
\$ext.=".\$outtype" if (\$outtype ne "CollectRnaSeqMetrics");
@files = <\$indir/*\$ext>;

my @rowheaders=();
my @libs=();
my %metricvals=();
my %histvals=();

my \$pdffile="";
my \$libname="";
foreach my \$d (@files){
  my \$libname=basename(\$d, \$ext);
  print \$libname."\\n";
  push(@libs, \$libname); 
  getMetricVals(\$d, \$libname, \\%metricvals, \\%histvals, \\@rowheaders);
}

my \$sizemetrics = keys %metricvals;
write_results("\$outd/\$outtype.stats.tsv", \\@libs,\\%metricvals, \\@rowheaders, "metric") if (\$sizemetrics>0);
my \$sizehist = keys %histvals;
write_results("\$outd/\$outtype.hist.tsv", \\@libs,\\%histvals, "none", "nt") if (\$sizehist>0);

}

sub write_results
{
  my (\$outfile, \$libs, \$vals, \$rowheaders, \$name )=@_;
  open(OUT, ">\$outfile");
  print OUT "\$name\\t".join("\\t", @{\$libs})."\\n";
  my \$size=0;
  \$size=scalar(@{\${\$vals}{\${\$libs}[0]}}) if(exists \${\$libs}[0] and exists \${\$vals}{\${\$libs}[0]} );
  
  for (my \$i=0; \$i<\$size;\$i++)
  { 
    my \$rowname=\$i;
    \$rowname = \${\$rowheaders}[\$i] if (\$name=~/metric/);
    print OUT \$rowname;
    foreach my \$lib (@{\$libs})
    {
      print OUT "\\t".\${\${\$vals}{\$lib}}[\$i];
    } 
    print OUT "\\n";
  }
  close(OUT);
}

sub getMetricVals{
  my (\$filename, \$libname, \$metricvals, \$histvals,\$rowheaders)=@_;
  if (-e \$filename){
     my \$nextisheader=0;
     my \$nextisvals=0;
     my \$nexthist=0;
     open(IN, \$filename);
     while(my \$line=<IN>)
     {
       chomp(\$line);
       @{\$rowheaders}=split(/\\t/, \$line) if (\$nextisheader && !scalar(@{\$rowheaders})); 
       if (\$nextisvals) {
         @{\${\$metricvals}{\$libname}}=split(/\\t/, \$line);
         \$nextisvals=0;
       }
       if(\$nexthist){
          my @vals=split(/[\\s\\t]+/,\$line); 
          push(@{\${\$histvals}{\$libname}}, \$vals[1]) if (exists \$vals[1]);
       }
       \$nextisvals=1 if (\$nextisheader); \$nextisheader=0;
       \$nextisheader=1 if (\$line=~/METRICS CLASS/);
       \$nexthist=1 if (\$line=~/normalized_position/);
     } 
  }
  
}


sub runCommand {
	my (\$com) = @_;
	if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
	if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process BAM_Analysis_Module_RSEM_bam_sort_index {

input:
 tuple val(name), file(bam)

output:
 tuple val(name), file("bam/*.bam"), file("bam/*.bam.bai")  ,emit:g251_143_bam_bai00_g251_134 

when:
params.run_BigWig_Conversion == "yes" || params.run_RSeQC == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}

"""
$runSamtools
mkdir -p bam
mv ${name}_sorted.bam ${name}_sorted.bam.bai bam/.
"""
}



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bw$/) "bigwig_rsem/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path genomeSizes

output:
 path "*.bw" ,optional:true  ,emit:g251_142_outputFileBw00 
 path "publish/*.bw" ,optional:true  ,emit:g251_142_publishBw10_g251_145 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/deeptools:3.5.4--pyhdfd78af_1" : "quay.io/viascientific/deeptools:3.5.4--pyhdfd78af_1" }"

when:
params.run_BigWig_Conversion == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = ""
    nameFinal = nameAll
} else {
    runSamtools = "mv $bam ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
deeptools_parameters = params.BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter.deeptools_parameters
visualize_bigwig_in_reports = params.BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter.visualize_bigwig_in_reports

"""
$runSamtools
bamCoverage ${deeptools_parameters}  -b ${nameFinal} -o ${name}.bw 

if [ "${visualize_bigwig_in_reports}" == "yes" ]; then
	mkdir -p publish
	mv ${name}.bw publish/.
fi
"""

}


process BAM_Analysis_Module_RSEM_Genome_Browser {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "genome_browser_rsem/$filename"}
input:
 path bigwigs
 path "group.txt"

output:
 path "*"  ,emit:g251_145_bigWig_file00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/python-basics:3.0" : "quay.io/viascientific/python-basics:3.0" }"

when:
(bams && bams.size() > 0 && bams.every { !it.startsWith("NO_FILE") }) || (beds && beds.size() > 0 && beds.every { !it.startsWith("NO_FILE") } ) || (bigwigs && bigwigs.size() > 0 && bigwigs.every { !it.startsWith("NO_FILE") } )

script:
genome_build = ""
group_file = "group.txt"
try { bam_files = bams } catch (MissingPropertyException e) { bam_files = [] }
try { bed_files = beds } catch (MissingPropertyException e) { bed_files = [] }
try { bigwig_files = bigwigs } catch (MissingPropertyException e) { bigwig_files = [] }
try { genome_build = params.genome_build ? params.genome_build : "genome" } catch (MissingPropertyException e) { genome_build = "genome" }
try { gtf_source = params.gtf_source ? params.gtf_source : gtf_source } catch (MissingPropertyException e) { gtf_source = "" }

if (params.genome_source){
	genome_source_url = params.genome_source
	genome_source_file = ""
} else if (genome_src) {
	genome_source_url ='{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_rsem' + "/src/genome.fa"
	genome_source_file = genome_src
}


sourceFiles=[]
sourceFiles = bam_files + bed_files + bigwig_files
sourceFiles = sourceFiles.findAll { !it.startsWith("NO_FILE") }
sourceFiles = sourceFiles.join(" ")

genome_build_map = [
    "mm10": "mm10",
    "hg19": "hg19",
    "hg38": "hg38",
    "rn6": "rn6",
    "GRCz11": "GRCz11",
    "ce11": "ce11",
    "dm6": "dm6",
    "sacCer3": "sacCer3",
    "ASM294v2": "ASM294v2",
    "ASM584v2": "ASM584v2",
    "canFam3": "canFam3"
]

genome_build_short = ""
genome_build_map.each { key, value ->
    if (genome_build.contains(key)) {
        genome_build_short = value
    }
}

"""
#!/usr/bin/env python3

import glob,json,os,sys,csv,random,shutil,requests,subprocess
from pathlib import Path
from typing import Dict, List
import xml.etree.ElementTree as ET
from urllib.parse import urlparse

def is_valid_url_string(url):
    try:
        result = urlparse(url)
        # A URL is considered valid if it has a scheme and netloc
        return all([result.scheme, result.netloc])
    except ValueError:
        return False

def check_url_existence(url):
    if not is_valid_url_string(url):
        print(f"Invalid URL: {url}")
        return False
    try:
        response = requests.head(url, allow_redirects=True)
        # Check if the status code is in the success range (200-399)
        return 200 <= response.status_code < 400
    except requests.RequestException as e:
        print(f"Request failed: {e}")
        return False

def get_lib_val(str, libname):
    locusLib = {}
    # MYC locations
    locusLib["hg19"] = "chr8:128,746,315-128,755,680"
    locusLib["hg38"] = "chr8:127,733,434-127,744,951"
    locusLib["mm10"] = "chr15:61,983,341-61,992,361"
    locusLib["rn6"] = "chr7:102,584,313-102,593,240"
    locusLib["dm6"] = "chrX:3,371,159-3,393,697"
    locusLib["canFam3"] = "chr13:25,198,772-25,207,309"

    cytobandLib = {}
    cytobandLib["hg19"] = "https://igv-genepattern-org.s3.amazonaws.com/genomes/seq/hg19/cytoBand.txt"
    cytobandLib["hg38"] = "https://s3.amazonaws.com/igv.org.genomes/hg38/annotations/cytoBandIdeo.txt.gz"
    cytobandLib["mm10"] = "https://s3.amazonaws.com/igv.broadinstitute.org/annotations/mm10/cytoBandIdeo.txt.gz"
    cytobandLib["rn6"] = "https://s3.amazonaws.com/igv.org.genomes/rn6/cytoBand.txt.gz"
    cytobandLib["dm6"] = "https://s3.amazonaws.com/igv.org.genomes/dm6/cytoBandIdeo.txt.gz"
    cytobandLib["ce11"] = "https://s3.amazonaws.com/igv.org.genomes/ce11/cytoBandIdeo.txt.gz"
    cytobandLib["canFam3"] = "https://s3.amazonaws.com/igv.org.genomes/canFam3/cytoBandIdeo.txt.gz"
    
    lib = {}
    if libname == "cytoband":
        lib = cytobandLib
    elif libname == "locus":
        lib = locusLib
    
    for key, value in lib.items():
        if key.lower() in str.lower():
            return value
    return None

def find_and_move_folders_with_bw_files(start_dir):
    source_dir = "src"
    if os.path.exists(source_dir)!=True:
        os.makedirs(source_dir)
    subprocess.getoutput(f"cp ${sourceFiles} {source_dir}/. ")
    if os.path.exists("${genome_source_file}")==True:
        subprocess.getoutput(f"cp ${genome_source_file} {source_dir}/genome.fa")
        cmd = ["samtools", "faidx", f"{source_dir}/genome.fa"]
        p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        stdout, stderr = p.communicate()
        print(stdout.decode())
        print(stderr.decode())
        if p.returncode != 0:
            sys.exit(p.returncode)

def Generate_HubFile(groupfile):
    # hub.txt
    Hub = open("hub.txt", "w")
    Hub.write("hub UCSCHub \\n")
    Hub.write("shortLabel UCSCHub \\n")
    Hub.write("longLabel UCSCHub \\n")
    Hub.write("genomesFile genomes.txt \\n")
    Hub.write("email support@viascientific.com \\n")
    Hub.write("\\n")
    Hub.close()

    # genomes.txt
    genomes = open("genomes.txt", "w")
    genomes.write("genome ${genome_build_short} \\n")
    genomes.write("trackDb src/trackDb.txt \\n")
    genomes.write("\\n")
    genomes.close()
    #trackDb = open("src/trackDb.txt", "w")
    path = r'src/*.bw'
    files = glob.glob(path)
    files.sort()
    sample={}
    for i in files:
        temp=i.split('.')[0]
        temp=temp.replace('src/','')
        if temp in sample.keys():
            sample[temp].append(i.replace('src/',''))
        else:
            sample[temp]=[]
            sample[temp].append(i.replace('src/',''))
    second_layer_indent=" "*2
    third_layer_indent = " " * 14
    if not groupfile or not os.path.isfile(groupfile) or os.stat(groupfile).st_size == 0:
        #No GroupFile
        trackDb = open("src/trackDb.txt", "w")
        for i in sample.keys():
            trackDb.write('track %s\\n' %i)
            trackDb.write('shortLabel %s\\n' %i)
            trackDb.write('longLabel %s\\n' %i)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for j in sample[i]:
                trackDb.write(second_layer_indent+'track %s\\n' % j)
                trackDb.write(second_layer_indent+'bigDataUrl %s\\n' % j)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %i)
                trackDb.write('\\n')
        trackDb.close()
    else:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_to_sample={}
        for cond in condition:
            if cond not in condition_to_sample.keys():
                condition_to_sample[cond]=[]
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
            else:
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
        trackDb = open("src/trackDb.txt", "w")
        for cond in condition:
            trackDb.write('track %s\\n' %cond)
            trackDb.write('shortLabel %s\\n' %cond)
            trackDb.write('longLabel %s\\n' %cond)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for samp in condition_to_sample[cond]:
                trackDb.write(second_layer_indent+'track %s\\n' % samp)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'view Signal \\n')
                trackDb.write(second_layer_indent+'visibility full \\n')
                trackDb.write(second_layer_indent+'viewLimits 0:20 \\n')
                trackDb.write(second_layer_indent+'autoScale on \\n')
                trackDb.write(second_layer_indent+'maxHeightPixels 128:20:8 \\n')
                trackDb.write(second_layer_indent+'configurable on \\n')
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %cond)
                trackDb.write('\\n')
                for file in sample[samp]:
                    trackDb.write(third_layer_indent + 'track %s\\n' % file)
                    trackDb.write(third_layer_indent + 'bigDataUrl %s\\n' % file)
                    trackDb.write(third_layer_indent + 'shortLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'longLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'type bigWig\\n')
                    trackDb.write(third_layer_indent+'parent %s\\n' %samp)

                    trackDb.write('\\n')

        trackDb.close()



def getFileFormat(file, type):
    format = ""
    parts = file.rsplit('.', 1)
    if type == "igv_json":
        if parts[-1] == "bw":
            format =  "bigwig"
        elif parts[-1] == "bam":
            format = "bam"
        elif parts[-1] == "bed":
            format = "bed"
        elif parts[-1] == "bedgraph":
            format = "bedgraph"
        elif parts[-1] == "gff":
            format = "gff"
        elif parts[-1] == "gtf":
            format = "gtf"
    
    return format


def getUrlLib():
    # Get the basename of the original path
    gtf_source_base_name = os.path.basename("${gtf_source}")
    gtf_source_sorted = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz")
    print(gtf_source_sorted)
    gtf_source_sorted_index = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz.tbi")
    print(gtf_source_sorted_index)
    lib = {}
    if check_url_existence(gtf_source_sorted):
        lib["gtfURL"] = gtf_source_sorted
    else:
        lib["gtfURL"] = "${gtf_source}"
    if check_url_existence(gtf_source_sorted_index):
        lib["gtfIndexURL"] = gtf_source_sorted_index
    lib["fastaURL"] = "${genome_source_url}"
    lib["fastaIndexURL"] = "${genome_source_url}.fai"
    
    return lib




def Generating_Json_files(groupfile, publishWebDir):
    urlLib = getUrlLib()
    
    data = {}
    data["reference"] = {}
    data["reference"]["id"] = "${genome_build}"
    data["reference"]["name"] = "${genome_build}"
    data["reference"]["fastaURL"] = urlLib["fastaURL"]
    data["reference"]["indexURL"] = urlLib["fastaIndexURL"]
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    if cytobandurl is not None:
        data["reference"]["cytobandURL"] = cytobandurl
    if locusStr is not None:
        data["locus"] = []
        data["locus"].append(locusStr)
    data["tracks"] = []
    # prepare gtf Track
    gtfTrack = {}
    gtfTrack["name"] = "${genome_build}"
    gtfTrack["gtf"] = "gtf"
    gtfTrack["url"] = urlLib["gtfURL"]
    if "gtfIndexURL" in urlLib:
        gtfTrack["indexURL"] = urlLib["gtfIndexURL"]

    # prepare cytobands Track
    if groupfile and os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_color_dict = dict()
        for cond in condition:
            r = lambda: random.randint(0, 255)
            condition_color_dict[cond] = '#%02X%02X%02X' % (r(), r(), r())

    # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                if basename in data_parsed:
                    newdata[file] = data_parsed[basename]
                    newdata[file]["fullname"] = file

        tracks = []
        for j in newdata.keys():
            parts = j.split(".")
            format = getFileFormat(j, "igv_json")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": condition_color_dict[newdata[j]['group']],
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
    else:

        # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                newdata[file] = basename
                newdata[file] = file
        tracks = []
        for j in newdata.keys():
            format = getFileFormat(j, "igv_json")
            parts = j.split(".")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            r = lambda: random.randint(0, 255)
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": '#%02X%02X%02X' % (r(), r(), r()),
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
        
def read_group_file(groupfile: Path) -> Dict[str, Dict[str, str]]:
    if os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        groupfile = Path(groupfile)
        with groupfile.open("r") as file:
            reader = csv.DictReader(file, delimiter="\t")
            return {row["sample_name"]: row for row in reader}
    else:
        return 0

def generate_color_dict(groups: List[str]) -> Dict[str, str]:
    return {
        group: f"#{random.randint(0, 255):02X}{random.randint(0, 255):02X}{random.randint(0, 255):02X}"
        for group in groups
    }

def create_igv_session(
    data: Dict[str, Dict[str, str]], publish_web_dir: Path
) -> str:
    urlLib = getUrlLib()
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    locusStrAll = ""
    indexUrlText = ""
    cytobandURLText = ""
    gtfIndexText = ""
    
    if "fastaIndexURL" in urlLib:
        indexUrlText = f'index="{urlLib["fastaIndexURL"]}"'
    if cytobandurl is not None:
        cytobandURLText = f'cytoband="{cytobandurl}"'
    if locusStr is not None:
        locusStrAll = f'locus="{locusStr}"'
    if "gtfIndexURL" in urlLib:
        gtfIndexText = f'index="{urlLib["gtfIndexURL"]}"'
        
        
    header = '<?xml version="1.0" encoding="UTF-8" standalone="no"?>'
    session_start = f'<Session {indexUrlText} {cytobandURLText} genome="{urlLib["fastaURL"]}"  {locusStrAll} nextAutoscaleGroup="9" version="8">'
    resource_start = '<Resources>'
    resource_end = '</Resources>'
    resources = []
    tracks = []
    panel_start = '<Panel height="622" name="DataPanel" width="1456">'
    if "gtfURL" in urlLib and check_url_existence(urlLib["gtfURL"]):
        resources.append(f'<Resource {gtfIndexText} path="{urlLib["gtfURL"]}" type="gtf" name="${genome_build}"/>')
        track = f'<Track attributeKey="{urlLib["gtfURL"]}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{urlLib["gtfURL"]}" name="${genome_build}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false" type="LOG"/></Track>'
        tracks.append(track)
    if data!=0:
        groups = set(sample_data["group"] for sample_data in data.values())
        color_dict = generate_color_dict(list(groups))
        for filepath in Path('./src').glob('*'):
            print("suffix:")
            print(filepath.suffix)
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                print("2")
                if filepath.stem in data:
                    track_info = data[filepath.stem]
                    track_color = color_dict[track_info["group"]]
                    track = f'<Track altColor="{track_color}" attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" color="{track_color}" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
                else:
                    track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
    else:
        for filepath in Path('./src').glob('*'):
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                tracks.append(track)
                resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}" />'
                resources.append(resource)

    panel_end = "</Panel>"
    hidden_attributes = '<HiddenAttributes><Attribute name="DATA FILE"/><Attribute name="DATA TYPE"/><Attribute name="NAME"/></HiddenAttributes>'
    session_end = "</Session>"
    if len(resources) == 1:
        resources.insert(0, resources[0])
    if len(tracks) == 1:
        tracks.insert(0, '<Track></Track>')

    xml_content = header + session_start + resource_start + "".join(resources) + resource_end + panel_start + "".join(tracks) + panel_end + hidden_attributes + session_end
    write_xml_file(xml_content, Path("./access_IGV.xml"))


def write_xml_file(xml_content: str, output_path: Path):
    with output_path.open("w") as file:
        file.write(xml_content)

if __name__ == "__main__":
    publish_web_dir = '{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_rsem' + "/src"
    find_and_move_folders_with_bw_files(".")
    if "${genome_build_short}" != "":
        Generate_HubFile("${group_file}")
    # Generating_Json_files("${group_file}", publish_web_dir)
    # XML File Generation
    group_data = read_group_file("${group_file}")
    create_igv_session(group_data, publish_web_dir)
    
"""
}

//* params.bed =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_RSEM_RSeQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rseqc_rsem/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path bed
 val mate

output:
 path "*"  ,emit:g251_134_outputFileOut07_g_177 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rseqc:1.0" : "quay.io/viascientific/rseqc:1.0" }"

when:
(params.run_RSeQC && (params.run_RSeQC == "yes")) || !params.run_RSeQC

script:
run_bam_stat = params.BAM_Analysis_Module_RSEM_RSeQC.run_bam_stat
run_read_distribution = params.BAM_Analysis_Module_RSEM_RSeQC.run_read_distribution
run_inner_distance = params.BAM_Analysis_Module_RSEM_RSeQC.run_inner_distance
run_junction_annotation = params.BAM_Analysis_Module_RSEM_RSeQC.run_junction_annotation
run_junction_saturation = params.BAM_Analysis_Module_RSEM_RSeQC.run_junction_saturation
//run_geneBody_coverage and run_infer_experiment needs subsampling
run_geneBody_coverage = params.BAM_Analysis_Module_RSEM_RSeQC.run_geneBody_coverage
run_infer_experiment = params.BAM_Analysis_Module_RSEM_RSeQC.run_infer_experiment
"""
# junction_saturation is memory intensive process, so execute at first in case it hits the memory limit
if [ "$run_junction_saturation" == "true" ]; then junction_saturation.py -i $bam  -r $bed -o ${name}; fi
if [ "$run_bam_stat" == "true" ]; then bam_stat.py  -i ${bam} > ${name}.bam_stat.txt; fi
if [ "$run_read_distribution" == "true" ]; then read_distribution.py  -i ${bam} -r ${bed}> ${name}.read_distribution.out; fi


if [ "$run_infer_experiment" == "true" -o "$run_geneBody_coverage" == "true" ]; then
	numAlignedReads=\$(samtools view -c -F 4 $bam)

	if [ "\$numAlignedReads" -gt 1000000 ]; then
    	echo "Read number is greater than 1000000. Subsampling..."
    	finalRead=1000000
    	fraction=\$(samtools idxstats  $bam | cut -f3 | awk -v ct=\$finalRead 'BEGIN {total=0} {total += \$1} END {print ct/total}')
    	samtools view -b -s \${fraction} $bam > ${name}_sampled.bam
    	samtools index ${name}_sampled.bam
    	if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i ${name}_sampled.bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i ${name}_sampled.bam  -r $bed -o ${name}; fi
	else
		if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i $bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i $bam  -r $bed -o ${name}; fi
	fi

fi


if [ "${mate}" == "pair" ]; then
	if [ "$run_inner_distance" == "true" ]; then inner_distance.py -i $bam  -r $bed -o ${name}.inner_distance > stdout.txt; fi
	if [ "$run_inner_distance" == "true" ]; then head -n 2 stdout.txt > ${name}.inner_distance_mean.txt; fi
fi
if [ "$run_junction_annotation" == "true" ]; then junction_annotation.py -i $bam  -r $bed -o ${name}.junction_annotation 2> ${name}.junction_annotation.log; fi
if [ -e class.log ] ; then mv class.log ${name}_class.log; fi
if [ -e log.txt ] ; then mv log.txt ${name}_log.txt; fi
if [ -e stdout.txt ] ; then mv stdout.txt ${name}_stdout.txt; fi


"""

}

igv_extention_factor = params.BAM_Analysis_Module_RSEM_IGV_BAM2TDF_converter.igv_extention_factor
igv_window_size = params.BAM_Analysis_Module_RSEM_IGV_BAM2TDF_converter.igv_window_size

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_RSEM_IGV_BAM2TDF_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tdf$/) "igvtools_rsem/$filename"}
input:
 val mate
 tuple val(name), file(bam)
 path genomeSizes

output:
 path "*.tdf"  ,emit:g251_131_outputFileOut00 

when:
(params.run_IGV_TDF_Conversion && (params.run_IGV_TDF_Conversion == "yes")) || !params.run_IGV_TDF_Conversion

script:
pairedText = (params.nucleicAcidType == "dna" && mate == "pair") ? " --pairs " : ""
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
"""
$runSamtools
igvtools count -w ${igv_window_size} -e ${igv_extention_factor} ${pairedText} ${nameFinal} ${name}.tdf ${genomeSizes}
"""
}


process Adapter_Trimmer_Quality_Module_Quality_Filtering_Summary {

input:
 path logfile
 val mate

output:
 path "quality_filter_summary.tsv"  ,emit:g257_16_outputFileTSV07_g_198 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_files;
my %tsv;
my %headerHash;
my %headerText;

my \$i = 0;
chomp( my \$contents = `ls *.log` );
my @files = split( /[\\n]+/, \$contents );
foreach my \$file (@files) {
    \$i++;
    my \$mapper   = "";
    my \$mapOrder = "1";
    if (\$file =~ /(.*)\\.fastx_quality\\.log/){
        \$mapper   = "fastx";
        \$file =~ /(.*)\\.fastx_quality\\.log/;
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );
        my \$in;
        my \$out;
        chomp( \$in =`cat \$file | grep 'Input:' | awk '{sum+=\\\$2} END {print sum}'` );
        chomp( \$out =`cat \$file | grep 'Output:' | awk '{sum+=\\\$2} END {print sum}'` );
        \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
        \$headerHash{\$mapOrder} = \$mapper;
        \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Quality Filtering" ];
    } elsif (\$file =~ /(.*)\\.trimmomatic_quality\\.log/){
        \$mapper   = "trimmomatic";
        \$file =~ /(.*)\\.trimmomatic_quality\\.log/;
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );
        my \$in;
        my \$out;
        if ( "${mate}" eq "pair"){
            chomp( \$in =`cat \$file | grep 'Input Read Pairs:' | awk '{sum+=\\\$4} END {print sum}'` );
            chomp( \$out =`cat \$file | grep 'Input Read Pairs:' | awk '{sum+=\\\$7} END {print sum}'` );
        } else {
            chomp( \$in =`cat \$file | grep 'Input Reads:' | awk '{sum+=\\\$3} END {print sum}'` );
            chomp( \$out =`cat \$file | grep 'Input Reads:' | awk '{sum+=\\\$5} END {print sum}'` );
        }
        \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
        \$headerHash{\$mapOrder} = \$mapper;
        \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Quality Filtering" ];
    }
    
}

my @mapOrderArray = ( keys %headerHash );
my @sortedOrderArray = sort { \$a <=> \$b } @mapOrderArray;

my \$summary          = "quality_filter_summary.tsv";
writeFile( \$summary,          \\%headerText,       \\%tsv );

sub writeFile {
    my \$summary    = \$_[0];
    my %headerText = %{ \$_[1] };
    my %tsv        = %{ \$_[2] };
    open( OUT, ">\$summary" );
    print OUT "Sample\\t";
    my @headArr = ();
    for my \$mapOrder (@sortedOrderArray) {
        push( @headArr, @{ \$headerText{\$mapOrder} } );
    }
    my \$headArrAll = join( "\\t", @headArr );
    print OUT "\$headArrAll\\n";

    foreach my \$name ( keys %tsv ) {
        my @rowArr = ();
        for my \$mapOrder (@sortedOrderArray) {
            push( @rowArr, @{ \$tsv{\$name}{ \$headerHash{\$mapOrder} } } );
        }
        my \$rowArrAll = join( "\\t", @rowArr );
        print OUT "\$name\\t\$rowArrAll\\n";
    }
    close(OUT);
}

"""
}


process Adapter_Trimmer_Quality_Module_Umitools_Summary {

input:
 path logfile
 val mate

output:
 path "umitools_summary.tsv"  ,emit:g257_24_outputFileTSV08_g_198 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_files;
my %tsv;
my %tsvDetail;
my %headerHash;
my %headerText;
my %headerTextDetail;

my \$i = 0;
chomp( my \$contents = `ls *.log` );

my @files = split( /[\\n]+/, \$contents );
foreach my \$file (@files) {
    \$i++;
    my \$mapOrder = "1";
    if (\$file =~ /(.*)\\.umitools\\.log/){
        \$file =~ /(.*)\\.umitools\\.log/;
        my \$mapper   = "umitools";
        my \$name = \$1;    ##sample name
        push( @header, \$mapper );
        my \$in;
        my \$out;
        my \$dedupout;
        chomp( \$in =`cat \$file | grep 'INFO Input Reads:' | awk '{sum=\\\$6} END {print sum}'` );
        chomp( \$out =`cat \$file | grep 'INFO Reads output:' | awk '{sum=\\\$6} END {print sum}'` );
        my \$deduplog = \$name.".dedup.log";
        \$headerHash{\$mapOrder} = \$mapper;
        if (-e \$deduplog) {
            print "dedup log found\\n";
            chomp( \$dedupout =`cat \$deduplog | grep '\$name' | awk '{sum=\\\$3} END {print sum}'` );
            \$tsv{\$name}{\$mapper} = [ \$in, \$out, \$dedupout];
            \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Umiextract", "Reads After Deduplication" ]; 
        } else {
            \$tsv{\$name}{\$mapper} = [ \$in, \$out ];
            \$headerText{\$mapOrder} = [ "Total Reads", "Reads After Umiextract" ]; 
        }
        
        
    }
}

my @mapOrderArray = ( keys %headerHash );
my @sortedOrderArray = sort { \$a <=> \$b } @mapOrderArray;

my \$summary          = "umitools_summary.tsv";
writeFile( \$summary,          \\%headerText,       \\%tsv );

sub writeFile {
    my \$summary    = \$_[0];
    my %headerText = %{ \$_[1] };
    my %tsv        = %{ \$_[2] };
    open( OUT, ">\$summary" );
    print OUT "Sample\\t";
    my @headArr = ();
    for my \$mapOrder (@sortedOrderArray) {
        push( @headArr, @{ \$headerText{\$mapOrder} } );
    }
    my \$headArrAll = join( "\\t", @headArr );
    print OUT "\$headArrAll\\n";

    foreach my \$name ( keys %tsv ) {
        my @rowArr = ();
        for my \$mapOrder (@sortedOrderArray) {
            push( @rowArr, @{ \$tsv{\$name}{ \$headerHash{\$mapOrder} } } );
        }
        my \$rowArrAll = join( "\\t", @rowArr );
        print OUT "\$name\\t\$rowArrAll\\n";
    }
    close(OUT);
}

"""
}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process Adapter_Trimmer_Quality_Module_FastQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.(html|zip)$/) "fastqc/$filename"}
input:
 val mate
 tuple val(name), file(reads)

output:
 path '*.{html,zip}'  ,emit:g257_28_FastQCout04_g_177 

when:
(params.run_FastQC && (params.run_FastQC == "yes"))

script:
"""
fastqc ${reads} 
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process Adapter_Trimmer_Quality_Module_FastQC_after_Adapter_Removal {

input:
 val mate
 tuple val(name), file(reads)

output:
 path '*.{html,zip}'  ,emit:g257_31_FastQCout015_g_177 

when:
(params.run_FastQC && params.run_FastQC == "yes" && params.run_Adapter_Removal && params.run_Adapter_Removal == "yes")

script:
"""
fastqc ${reads} 
"""
}

build_STAR_index = params.STAR_Module_Check_Build_STAR_Index.build_STAR_index

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 150
}
//* platform
//* platform
//* autofill

process STAR_Module_Check_Build_STAR_Index {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /STARIndex$/) "star_index/$filename"}
input:
 path genome
 path gtf

output:
 path "STARIndex"  ,emit:g264_21_starIndex00_g264_26 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rsem:1.0" : "quay.io/viascientific/rsem:1.0" }"

when:
build_STAR_index == true && ((params.run_STAR && (params.run_STAR == "yes")) || !params.run_STAR)

script:
star_build_parameters = params.STAR_Module_Check_Build_STAR_Index.star_build_parameters
newDirName = "STARIndex" 
"""
if [ ! -e "${params.star_index}/SA" ] ; then
    echo "STAR index not found"
    mkdir -p $newDirName 
    STAR --runMode genomeGenerate ${star_build_parameters} --genomeDir $newDirName --genomeFastaFiles ${genome} --sjdbGTFfile ${gtf}
else 
	ln -s ${params.star_index} STARIndex
fi

"""





}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process STAR_Module_check_STAR_files {

input:
 path star

output:
 path "*/${star2}" ,optional:true  ,emit:g264_26_starIndex02_g264_31 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
(params.run_STAR && (params.run_STAR == "yes")) || !params.run_STAR

script:
(cmd, star2) = pathChecker(star, params.star_index, "folder")
"""
$cmd
"""
}

//* params.star_index =  ""  //* @input

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 10
    $MEMORY = 50
}
//* platform
//* platform
//* autofill

process STAR_Module_Map_STAR {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}Log.out$/) "star/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}SJ.out.tab$/) "star/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /${name}Log.final.out$/) "star/$filename"}
input:
 val mate
 tuple val(name), file(reads)
 path star_index

output:
 tuple val(name), file("${name}Log.final.out")  ,emit:g264_31_outputFileOut00_g264_18 
 path "${name}Log.out"  ,emit:g264_31_logOut11 
 tuple val(name), file("${name}.bam")  ,emit:g264_31_mapped_reads20_g264_30 
 tuple val(name), file("${name}SJ.out.tab")  ,emit:g264_31_outputFileTab33 
 path "${name}Log.progress.out"  ,emit:g264_31_progressOut44 
 tuple val(name), file("${name}Aligned.toTranscriptome.out.bam") ,optional:true  ,emit:g264_31_transcriptome_bam50_g264_15 
 path "${name}Log.final.out"  ,emit:g264_31_logFinalOut62_g_177 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rsem:1.0" : "quay.io/viascientific/rsem:1.0" }"

when:
(params.run_STAR && (params.run_STAR == "yes")) || !params.run_STAR

script:
params_STAR = params.STAR_Module_Map_STAR.params_STAR
transcriptomeSAM = ""
if (params.run_Salmon_after_STAR && params.run_Salmon_after_STAR == "yes" && params_STAR.indexOf("--quantMode") < 0){
	transcriptomeSAM = " --quantMode TranscriptomeSAM "
}

"""
STAR --runThreadN ${task.cpus} ${params_STAR} ${transcriptomeSAM} --genomeDir ${star_index} --readFilesCommand zcat --readFilesIn $reads --outFileNamePrefix ${name}
echo "Alignment completed."
if [ ! -e "${name}Aligned.toTranscriptome.out.bam" -a -e "${name}Aligned.toTranscriptome.out.sam" ] ; then
    samtools view -S -b ${name}Aligned.toTranscriptome.out.sam > ${name}Aligned.toTranscriptome.out.bam
elif [ ! -e "${name}Aligned.out.bam" -a -e "${name}Aligned.out.sam" ] ; then
    samtools view -S -b ${name}Aligned.out.sam > ${name}Aligned.out.bam
fi
rm -rf *.sam
if [ -e "${name}Aligned.sortedByCoord.out.bam" ] ; then
    mv ${name}Aligned.sortedByCoord.out.bam ${name}.bam
elif [ -e "${name}Aligned.out.bam" ] ; then
    mv ${name}Aligned.out.bam ${name}.bam
fi

"""


}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process STAR_Module_Merge_Bam_and_create_sense_antisense {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_sorted.bam.bai$/) "star/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_sorted.bam$/) "star/$filename"}
input:
 tuple val(oldname), file(bamfiles)
 val mate

output:
 path "*_sorted.bam.bai"  ,emit:g264_30_bam_index00 
 tuple val(oldname), file("*_sorted.bam")  ,emit:g264_30_bamFile11_g253_131 

script:
"""
num=\$(echo "${bamfiles.join(" ")}" | awk -F" " '{print NF-1}')
if [ "\${num}" -gt 0 ]; then
    samtools merge ${oldname}.bam ${bamfiles.join(" ")} && samtools sort -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
else
    mv ${bamfiles.join(" ")} ${oldname}.bam 2>/dev/null || true
    samtools sort  -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
fi
"""
}

//* params.pdfbox_path =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_STAR_Picard {

input:
 tuple val(name), file(bam)

output:
 path "*_metrics"  ,emit:g253_121_outputFileOut00_g253_82 
 path "results/*.pdf"  ,emit:g253_121_outputFilePdf12_g253_82 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/picard:1.0" : "quay.io/viascientific/picard:1.0" }"

when:
(params.run_Picard_CollectMultipleMetrics && (params.run_Picard_CollectMultipleMetrics == "yes")) || !params.run_Picard_CollectMultipleMetrics

script:
"""
picard CollectMultipleMetrics OUTPUT=${name}_multiple.out VALIDATION_STRINGENCY=LENIENT INPUT=${bam}
mkdir results && java -jar ${params.pdfbox_path} PDFMerger *.pdf results/${name}_multi_metrics.pdf
"""
}


process BAM_Analysis_Module_STAR_Picard_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "picard_summary_star/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rseqc_summary_star/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /results\/.*.pdf$/) "picard_summary_pdf_star/$filename"}
input:
 path picardOut
 val mate
 path picardPdf

output:
 path "*.tsv"  ,emit:g253_82_outputFileTSV00 
 path "results/*.pdf"  ,emit:g253_82_outputFilePdf11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

runCommand("mkdir results && mv *.pdf results/. ");

my \$indir = \$ENV{'PWD'};
my \$outd = \$ENV{'PWD'};
my @files = ();
my @outtypes = ("CollectRnaSeqMetrics", "alignment_summary_metrics", "base_distribution_by_cycle_metrics", "insert_size_metrics", "quality_by_cycle_metrics", "quality_distribution_metrics" );

foreach my \$outtype (@outtypes)
{
my \$ext="_multiple.out";
\$ext.=".\$outtype" if (\$outtype ne "CollectRnaSeqMetrics");
@files = <\$indir/*\$ext>;

my @rowheaders=();
my @libs=();
my %metricvals=();
my %histvals=();

my \$pdffile="";
my \$libname="";
foreach my \$d (@files){
  my \$libname=basename(\$d, \$ext);
  print \$libname."\\n";
  push(@libs, \$libname); 
  getMetricVals(\$d, \$libname, \\%metricvals, \\%histvals, \\@rowheaders);
}

my \$sizemetrics = keys %metricvals;
write_results("\$outd/\$outtype.stats.tsv", \\@libs,\\%metricvals, \\@rowheaders, "metric") if (\$sizemetrics>0);
my \$sizehist = keys %histvals;
write_results("\$outd/\$outtype.hist.tsv", \\@libs,\\%histvals, "none", "nt") if (\$sizehist>0);

}

sub write_results
{
  my (\$outfile, \$libs, \$vals, \$rowheaders, \$name )=@_;
  open(OUT, ">\$outfile");
  print OUT "\$name\\t".join("\\t", @{\$libs})."\\n";
  my \$size=0;
  \$size=scalar(@{\${\$vals}{\${\$libs}[0]}}) if(exists \${\$libs}[0] and exists \${\$vals}{\${\$libs}[0]} );
  
  for (my \$i=0; \$i<\$size;\$i++)
  { 
    my \$rowname=\$i;
    \$rowname = \${\$rowheaders}[\$i] if (\$name=~/metric/);
    print OUT \$rowname;
    foreach my \$lib (@{\$libs})
    {
      print OUT "\\t".\${\${\$vals}{\$lib}}[\$i];
    } 
    print OUT "\\n";
  }
  close(OUT);
}

sub getMetricVals{
  my (\$filename, \$libname, \$metricvals, \$histvals,\$rowheaders)=@_;
  if (-e \$filename){
     my \$nextisheader=0;
     my \$nextisvals=0;
     my \$nexthist=0;
     open(IN, \$filename);
     while(my \$line=<IN>)
     {
       chomp(\$line);
       @{\$rowheaders}=split(/\\t/, \$line) if (\$nextisheader && !scalar(@{\$rowheaders})); 
       if (\$nextisvals) {
         @{\${\$metricvals}{\$libname}}=split(/\\t/, \$line);
         \$nextisvals=0;
       }
       if(\$nexthist){
          my @vals=split(/[\\s\\t]+/,\$line); 
          push(@{\${\$histvals}{\$libname}}, \$vals[1]) if (exists \$vals[1]);
       }
       \$nextisvals=1 if (\$nextisheader); \$nextisheader=0;
       \$nextisheader=1 if (\$line=~/METRICS CLASS/);
       \$nexthist=1 if (\$line=~/normalized_position/);
     } 
  }
  
}


sub runCommand {
	my (\$com) = @_;
	if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
	if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process BAM_Analysis_Module_STAR_bam_sort_index {

input:
 tuple val(name), file(bam)

output:
 tuple val(name), file("bam/*.bam"), file("bam/*.bam.bai")  ,emit:g253_143_bam_bai00_g253_134 

when:
params.run_BigWig_Conversion == "yes" || params.run_RSeQC == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}

"""
$runSamtools
mkdir -p bam
mv ${name}_sorted.bam ${name}_sorted.bam.bai bam/.
"""
}



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bw$/) "bigwig_star/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path genomeSizes

output:
 path "*.bw" ,optional:true  ,emit:g253_142_outputFileBw00 
 path "publish/*.bw" ,optional:true  ,emit:g253_142_publishBw10_g253_145 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/deeptools:3.5.4--pyhdfd78af_1" : "quay.io/viascientific/deeptools:3.5.4--pyhdfd78af_1" }"

when:
params.run_BigWig_Conversion == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = ""
    nameFinal = nameAll
} else {
    runSamtools = "mv $bam ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
deeptools_parameters = params.BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter.deeptools_parameters
visualize_bigwig_in_reports = params.BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter.visualize_bigwig_in_reports

"""
$runSamtools
bamCoverage ${deeptools_parameters}  -b ${nameFinal} -o ${name}.bw 

if [ "${visualize_bigwig_in_reports}" == "yes" ]; then
	mkdir -p publish
	mv ${name}.bw publish/.
fi
"""

}


process BAM_Analysis_Module_STAR_Genome_Browser {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "genome_browser_star/$filename"}
input:
 path bigwigs
 path "group.txt"

output:
 path "*"  ,emit:g253_145_bigWig_file00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/python-basics:3.0" : "quay.io/viascientific/python-basics:3.0" }"

when:
(bams && bams.size() > 0 && bams.every { !it.startsWith("NO_FILE") }) || (beds && beds.size() > 0 && beds.every { !it.startsWith("NO_FILE") } ) || (bigwigs && bigwigs.size() > 0 && bigwigs.every { !it.startsWith("NO_FILE") } )

script:
genome_build = ""
group_file = "group.txt"
try { bam_files = bams } catch (MissingPropertyException e) { bam_files = [] }
try { bed_files = beds } catch (MissingPropertyException e) { bed_files = [] }
try { bigwig_files = bigwigs } catch (MissingPropertyException e) { bigwig_files = [] }
try { genome_build = params.genome_build ? params.genome_build : "genome" } catch (MissingPropertyException e) { genome_build = "genome" }
try { gtf_source = params.gtf_source ? params.gtf_source : gtf_source } catch (MissingPropertyException e) { gtf_source = "" }

if (params.genome_source){
	genome_source_url = params.genome_source
	genome_source_file = ""
} else if (genome_src) {
	genome_source_url ='{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_star' + "/src/genome.fa"
	genome_source_file = genome_src
}


sourceFiles=[]
sourceFiles = bam_files + bed_files + bigwig_files
sourceFiles = sourceFiles.findAll { !it.startsWith("NO_FILE") }
sourceFiles = sourceFiles.join(" ")

genome_build_map = [
    "mm10": "mm10",
    "hg19": "hg19",
    "hg38": "hg38",
    "rn6": "rn6",
    "GRCz11": "GRCz11",
    "ce11": "ce11",
    "dm6": "dm6",
    "sacCer3": "sacCer3",
    "ASM294v2": "ASM294v2",
    "ASM584v2": "ASM584v2",
    "canFam3": "canFam3"
]

genome_build_short = ""
genome_build_map.each { key, value ->
    if (genome_build.contains(key)) {
        genome_build_short = value
    }
}

"""
#!/usr/bin/env python3

import glob,json,os,sys,csv,random,shutil,requests,subprocess
from pathlib import Path
from typing import Dict, List
import xml.etree.ElementTree as ET
from urllib.parse import urlparse

def is_valid_url_string(url):
    try:
        result = urlparse(url)
        # A URL is considered valid if it has a scheme and netloc
        return all([result.scheme, result.netloc])
    except ValueError:
        return False

def check_url_existence(url):
    if not is_valid_url_string(url):
        print(f"Invalid URL: {url}")
        return False
    try:
        response = requests.head(url, allow_redirects=True)
        # Check if the status code is in the success range (200-399)
        return 200 <= response.status_code < 400
    except requests.RequestException as e:
        print(f"Request failed: {e}")
        return False

def get_lib_val(str, libname):
    locusLib = {}
    # MYC locations
    locusLib["hg19"] = "chr8:128,746,315-128,755,680"
    locusLib["hg38"] = "chr8:127,733,434-127,744,951"
    locusLib["mm10"] = "chr15:61,983,341-61,992,361"
    locusLib["rn6"] = "chr7:102,584,313-102,593,240"
    locusLib["dm6"] = "chrX:3,371,159-3,393,697"
    locusLib["canFam3"] = "chr13:25,198,772-25,207,309"

    cytobandLib = {}
    cytobandLib["hg19"] = "https://igv-genepattern-org.s3.amazonaws.com/genomes/seq/hg19/cytoBand.txt"
    cytobandLib["hg38"] = "https://s3.amazonaws.com/igv.org.genomes/hg38/annotations/cytoBandIdeo.txt.gz"
    cytobandLib["mm10"] = "https://s3.amazonaws.com/igv.broadinstitute.org/annotations/mm10/cytoBandIdeo.txt.gz"
    cytobandLib["rn6"] = "https://s3.amazonaws.com/igv.org.genomes/rn6/cytoBand.txt.gz"
    cytobandLib["dm6"] = "https://s3.amazonaws.com/igv.org.genomes/dm6/cytoBandIdeo.txt.gz"
    cytobandLib["ce11"] = "https://s3.amazonaws.com/igv.org.genomes/ce11/cytoBandIdeo.txt.gz"
    cytobandLib["canFam3"] = "https://s3.amazonaws.com/igv.org.genomes/canFam3/cytoBandIdeo.txt.gz"
    
    lib = {}
    if libname == "cytoband":
        lib = cytobandLib
    elif libname == "locus":
        lib = locusLib
    
    for key, value in lib.items():
        if key.lower() in str.lower():
            return value
    return None

def find_and_move_folders_with_bw_files(start_dir):
    source_dir = "src"
    if os.path.exists(source_dir)!=True:
        os.makedirs(source_dir)
    subprocess.getoutput(f"cp ${sourceFiles} {source_dir}/. ")
    if os.path.exists("${genome_source_file}")==True:
        subprocess.getoutput(f"cp ${genome_source_file} {source_dir}/genome.fa")
        cmd = ["samtools", "faidx", f"{source_dir}/genome.fa"]
        p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        stdout, stderr = p.communicate()
        print(stdout.decode())
        print(stderr.decode())
        if p.returncode != 0:
            sys.exit(p.returncode)

def Generate_HubFile(groupfile):
    # hub.txt
    Hub = open("hub.txt", "w")
    Hub.write("hub UCSCHub \\n")
    Hub.write("shortLabel UCSCHub \\n")
    Hub.write("longLabel UCSCHub \\n")
    Hub.write("genomesFile genomes.txt \\n")
    Hub.write("email support@viascientific.com \\n")
    Hub.write("\\n")
    Hub.close()

    # genomes.txt
    genomes = open("genomes.txt", "w")
    genomes.write("genome ${genome_build_short} \\n")
    genomes.write("trackDb src/trackDb.txt \\n")
    genomes.write("\\n")
    genomes.close()
    #trackDb = open("src/trackDb.txt", "w")
    path = r'src/*.bw'
    files = glob.glob(path)
    files.sort()
    sample={}
    for i in files:
        temp=i.split('.')[0]
        temp=temp.replace('src/','')
        if temp in sample.keys():
            sample[temp].append(i.replace('src/',''))
        else:
            sample[temp]=[]
            sample[temp].append(i.replace('src/',''))
    second_layer_indent=" "*2
    third_layer_indent = " " * 14
    if not groupfile or not os.path.isfile(groupfile) or os.stat(groupfile).st_size == 0:
        #No GroupFile
        trackDb = open("src/trackDb.txt", "w")
        for i in sample.keys():
            trackDb.write('track %s\\n' %i)
            trackDb.write('shortLabel %s\\n' %i)
            trackDb.write('longLabel %s\\n' %i)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for j in sample[i]:
                trackDb.write(second_layer_indent+'track %s\\n' % j)
                trackDb.write(second_layer_indent+'bigDataUrl %s\\n' % j)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %i)
                trackDb.write('\\n')
        trackDb.close()
    else:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_to_sample={}
        for cond in condition:
            if cond not in condition_to_sample.keys():
                condition_to_sample[cond]=[]
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
            else:
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
        trackDb = open("src/trackDb.txt", "w")
        for cond in condition:
            trackDb.write('track %s\\n' %cond)
            trackDb.write('shortLabel %s\\n' %cond)
            trackDb.write('longLabel %s\\n' %cond)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for samp in condition_to_sample[cond]:
                trackDb.write(second_layer_indent+'track %s\\n' % samp)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'view Signal \\n')
                trackDb.write(second_layer_indent+'visibility full \\n')
                trackDb.write(second_layer_indent+'viewLimits 0:20 \\n')
                trackDb.write(second_layer_indent+'autoScale on \\n')
                trackDb.write(second_layer_indent+'maxHeightPixels 128:20:8 \\n')
                trackDb.write(second_layer_indent+'configurable on \\n')
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %cond)
                trackDb.write('\\n')
                for file in sample[samp]:
                    trackDb.write(third_layer_indent + 'track %s\\n' % file)
                    trackDb.write(third_layer_indent + 'bigDataUrl %s\\n' % file)
                    trackDb.write(third_layer_indent + 'shortLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'longLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'type bigWig\\n')
                    trackDb.write(third_layer_indent+'parent %s\\n' %samp)

                    trackDb.write('\\n')

        trackDb.close()



def getFileFormat(file, type):
    format = ""
    parts = file.rsplit('.', 1)
    if type == "igv_json":
        if parts[-1] == "bw":
            format =  "bigwig"
        elif parts[-1] == "bam":
            format = "bam"
        elif parts[-1] == "bed":
            format = "bed"
        elif parts[-1] == "bedgraph":
            format = "bedgraph"
        elif parts[-1] == "gff":
            format = "gff"
        elif parts[-1] == "gtf":
            format = "gtf"
    
    return format


def getUrlLib():
    # Get the basename of the original path
    gtf_source_base_name = os.path.basename("${gtf_source}")
    gtf_source_sorted = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz")
    print(gtf_source_sorted)
    gtf_source_sorted_index = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz.tbi")
    print(gtf_source_sorted_index)
    lib = {}
    if check_url_existence(gtf_source_sorted):
        lib["gtfURL"] = gtf_source_sorted
    else:
        lib["gtfURL"] = "${gtf_source}"
    if check_url_existence(gtf_source_sorted_index):
        lib["gtfIndexURL"] = gtf_source_sorted_index
    lib["fastaURL"] = "${genome_source_url}"
    lib["fastaIndexURL"] = "${genome_source_url}.fai"
    
    return lib




def Generating_Json_files(groupfile, publishWebDir):
    urlLib = getUrlLib()
    
    data = {}
    data["reference"] = {}
    data["reference"]["id"] = "${genome_build}"
    data["reference"]["name"] = "${genome_build}"
    data["reference"]["fastaURL"] = urlLib["fastaURL"]
    data["reference"]["indexURL"] = urlLib["fastaIndexURL"]
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    if cytobandurl is not None:
        data["reference"]["cytobandURL"] = cytobandurl
    if locusStr is not None:
        data["locus"] = []
        data["locus"].append(locusStr)
    data["tracks"] = []
    # prepare gtf Track
    gtfTrack = {}
    gtfTrack["name"] = "${genome_build}"
    gtfTrack["gtf"] = "gtf"
    gtfTrack["url"] = urlLib["gtfURL"]
    if "gtfIndexURL" in urlLib:
        gtfTrack["indexURL"] = urlLib["gtfIndexURL"]

    # prepare cytobands Track
    if groupfile and os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_color_dict = dict()
        for cond in condition:
            r = lambda: random.randint(0, 255)
            condition_color_dict[cond] = '#%02X%02X%02X' % (r(), r(), r())

    # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                if basename in data_parsed:
                    newdata[file] = data_parsed[basename]
                    newdata[file]["fullname"] = file

        tracks = []
        for j in newdata.keys():
            parts = j.split(".")
            format = getFileFormat(j, "igv_json")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": condition_color_dict[newdata[j]['group']],
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
    else:

        # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                newdata[file] = basename
                newdata[file] = file
        tracks = []
        for j in newdata.keys():
            format = getFileFormat(j, "igv_json")
            parts = j.split(".")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            r = lambda: random.randint(0, 255)
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": '#%02X%02X%02X' % (r(), r(), r()),
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
        
def read_group_file(groupfile: Path) -> Dict[str, Dict[str, str]]:
    if os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        groupfile = Path(groupfile)
        with groupfile.open("r") as file:
            reader = csv.DictReader(file, delimiter="\t")
            return {row["sample_name"]: row for row in reader}
    else:
        return 0

def generate_color_dict(groups: List[str]) -> Dict[str, str]:
    return {
        group: f"#{random.randint(0, 255):02X}{random.randint(0, 255):02X}{random.randint(0, 255):02X}"
        for group in groups
    }

def create_igv_session(
    data: Dict[str, Dict[str, str]], publish_web_dir: Path
) -> str:
    urlLib = getUrlLib()
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    locusStrAll = ""
    indexUrlText = ""
    cytobandURLText = ""
    gtfIndexText = ""
    
    if "fastaIndexURL" in urlLib:
        indexUrlText = f'index="{urlLib["fastaIndexURL"]}"'
    if cytobandurl is not None:
        cytobandURLText = f'cytoband="{cytobandurl}"'
    if locusStr is not None:
        locusStrAll = f'locus="{locusStr}"'
    if "gtfIndexURL" in urlLib:
        gtfIndexText = f'index="{urlLib["gtfIndexURL"]}"'
        
        
    header = '<?xml version="1.0" encoding="UTF-8" standalone="no"?>'
    session_start = f'<Session {indexUrlText} {cytobandURLText} genome="{urlLib["fastaURL"]}"  {locusStrAll} nextAutoscaleGroup="9" version="8">'
    resource_start = '<Resources>'
    resource_end = '</Resources>'
    resources = []
    tracks = []
    panel_start = '<Panel height="622" name="DataPanel" width="1456">'
    if "gtfURL" in urlLib and check_url_existence(urlLib["gtfURL"]):
        resources.append(f'<Resource {gtfIndexText} path="{urlLib["gtfURL"]}" type="gtf" name="${genome_build}"/>')
        track = f'<Track attributeKey="{urlLib["gtfURL"]}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{urlLib["gtfURL"]}" name="${genome_build}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false" type="LOG"/></Track>'
        tracks.append(track)
    if data!=0:
        groups = set(sample_data["group"] for sample_data in data.values())
        color_dict = generate_color_dict(list(groups))
        for filepath in Path('./src').glob('*'):
            print("suffix:")
            print(filepath.suffix)
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                print("2")
                if filepath.stem in data:
                    track_info = data[filepath.stem]
                    track_color = color_dict[track_info["group"]]
                    track = f'<Track altColor="{track_color}" attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" color="{track_color}" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
                else:
                    track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
    else:
        for filepath in Path('./src').glob('*'):
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                tracks.append(track)
                resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}" />'
                resources.append(resource)

    panel_end = "</Panel>"
    hidden_attributes = '<HiddenAttributes><Attribute name="DATA FILE"/><Attribute name="DATA TYPE"/><Attribute name="NAME"/></HiddenAttributes>'
    session_end = "</Session>"
    if len(resources) == 1:
        resources.insert(0, resources[0])
    if len(tracks) == 1:
        tracks.insert(0, '<Track></Track>')

    xml_content = header + session_start + resource_start + "".join(resources) + resource_end + panel_start + "".join(tracks) + panel_end + hidden_attributes + session_end
    write_xml_file(xml_content, Path("./access_IGV.xml"))


def write_xml_file(xml_content: str, output_path: Path):
    with output_path.open("w") as file:
        file.write(xml_content)

if __name__ == "__main__":
    publish_web_dir = '{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_star' + "/src"
    find_and_move_folders_with_bw_files(".")
    if "${genome_build_short}" != "":
        Generate_HubFile("${group_file}")
    # Generating_Json_files("${group_file}", publish_web_dir)
    # XML File Generation
    group_data = read_group_file("${group_file}")
    create_igv_session(group_data, publish_web_dir)
    
"""
}

//* params.bed =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_STAR_RSeQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rseqc_star/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path bed
 val mate

output:
 path "*"  ,emit:g253_134_outputFileOut08_g_177 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rseqc:1.0" : "quay.io/viascientific/rseqc:1.0" }"

when:
(params.run_RSeQC && (params.run_RSeQC == "yes")) || !params.run_RSeQC

script:
run_bam_stat = params.BAM_Analysis_Module_STAR_RSeQC.run_bam_stat
run_read_distribution = params.BAM_Analysis_Module_STAR_RSeQC.run_read_distribution
run_inner_distance = params.BAM_Analysis_Module_STAR_RSeQC.run_inner_distance
run_junction_annotation = params.BAM_Analysis_Module_STAR_RSeQC.run_junction_annotation
run_junction_saturation = params.BAM_Analysis_Module_STAR_RSeQC.run_junction_saturation
//run_geneBody_coverage and run_infer_experiment needs subsampling
run_geneBody_coverage = params.BAM_Analysis_Module_STAR_RSeQC.run_geneBody_coverage
run_infer_experiment = params.BAM_Analysis_Module_STAR_RSeQC.run_infer_experiment
"""
# junction_saturation is memory intensive process, so execute at first in case it hits the memory limit
if [ "$run_junction_saturation" == "true" ]; then junction_saturation.py -i $bam  -r $bed -o ${name}; fi
if [ "$run_bam_stat" == "true" ]; then bam_stat.py  -i ${bam} > ${name}.bam_stat.txt; fi
if [ "$run_read_distribution" == "true" ]; then read_distribution.py  -i ${bam} -r ${bed}> ${name}.read_distribution.out; fi


if [ "$run_infer_experiment" == "true" -o "$run_geneBody_coverage" == "true" ]; then
	numAlignedReads=\$(samtools view -c -F 4 $bam)

	if [ "\$numAlignedReads" -gt 1000000 ]; then
    	echo "Read number is greater than 1000000. Subsampling..."
    	finalRead=1000000
    	fraction=\$(samtools idxstats  $bam | cut -f3 | awk -v ct=\$finalRead 'BEGIN {total=0} {total += \$1} END {print ct/total}')
    	samtools view -b -s \${fraction} $bam > ${name}_sampled.bam
    	samtools index ${name}_sampled.bam
    	if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i ${name}_sampled.bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i ${name}_sampled.bam  -r $bed -o ${name}; fi
	else
		if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i $bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i $bam  -r $bed -o ${name}; fi
	fi

fi


if [ "${mate}" == "pair" ]; then
	if [ "$run_inner_distance" == "true" ]; then inner_distance.py -i $bam  -r $bed -o ${name}.inner_distance > stdout.txt; fi
	if [ "$run_inner_distance" == "true" ]; then head -n 2 stdout.txt > ${name}.inner_distance_mean.txt; fi
fi
if [ "$run_junction_annotation" == "true" ]; then junction_annotation.py -i $bam  -r $bed -o ${name}.junction_annotation 2> ${name}.junction_annotation.log; fi
if [ -e class.log ] ; then mv class.log ${name}_class.log; fi
if [ -e log.txt ] ; then mv log.txt ${name}_log.txt; fi
if [ -e stdout.txt ] ; then mv stdout.txt ${name}_stdout.txt; fi


"""

}

igv_extention_factor = params.BAM_Analysis_Module_STAR_IGV_BAM2TDF_converter.igv_extention_factor
igv_window_size = params.BAM_Analysis_Module_STAR_IGV_BAM2TDF_converter.igv_window_size

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_STAR_IGV_BAM2TDF_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tdf$/) "igvtools_star/$filename"}
input:
 val mate
 tuple val(name), file(bam)
 path genomeSizes

output:
 path "*.tdf"  ,emit:g253_131_outputFileOut00 

when:
(params.run_IGV_TDF_Conversion && (params.run_IGV_TDF_Conversion == "yes")) || !params.run_IGV_TDF_Conversion

script:
pairedText = (params.nucleicAcidType == "dna" && mate == "pair") ? " --pairs " : ""
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
"""
$runSamtools
igvtools count -w ${igv_window_size} -e ${igv_extention_factor} ${pairedText} ${nameFinal} ${name}.tdf ${genomeSizes}
"""
}


process STAR_Module_STAR_Summary {

input:
 tuple val(name), file(alignSum)

output:
 path "*.tsv"  ,emit:g264_18_outputFile00_g264_11 
 val "star_alignment_sum"  ,emit:g264_18_name11_g264_11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

my %tsv;
my @headers = ();
my \$name = '${name}';


alteredAligned();

my @keys = keys %tsv;
my \$summary = "\$name"."_star_sum.tsv";
my \$header_string = join("\\t", @headers);
`echo "\$header_string" > \$summary`;
foreach my \$key (@keys){
	my \$values = join("\\t", @{ \$tsv{\$key} });
	`echo "\$values" >> \$summary`;
}


sub alteredAligned
{
	my @files = qw(${alignSum});
	my \$multimappedSum;
	my \$alignedSum;
	my \$inputCountSum;
	push(@headers, "Sample");
    push(@headers, "Total Reads");
	push(@headers, "Multimapped Reads Aligned (STAR)");
	push(@headers, "Unique Reads Aligned (STAR)");
	foreach my \$file (@files){
		my \$multimapped;
		my \$aligned;
		my \$inputCount;
		chomp(\$inputCount = `cat \$file | grep 'Number of input reads' | awk '{sum+=\\\$6} END {print sum}'`);
		chomp(\$aligned = `cat \$file | grep 'Uniquely mapped reads number' | awk '{sum+=\\\$6} END {print sum}'`);
		chomp(\$multimapped = `cat \$file | grep 'Number of reads mapped to multiple loci' | awk '{sum+=\\\$9} END {print sum}'`);
		\$multimappedSum += int(\$multimapped);
        \$alignedSum += int(\$aligned);
        \$inputCountSum += int(\$inputCount);
	}
	\$tsv{\$name} = [\$name, \$inputCountSum];
	push(@{\$tsv{\$name}}, \$multimappedSum);
	push(@{\$tsv{\$name}}, \$alignedSum);
}

sub runCommand {
    my (\$com) = @_;
    if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
    if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}


process STAR_Module_merge_tsv_files_with_same_header {

input:
 path tsv
 val outputFileName

output:
 path "${name}.tsv"  ,emit:g264_11_outputFileTSV00_g_198 

errorStrategy 'retry'
maxRetries 3

script:
name = outputFileName[0]
"""    
awk 'FNR==1 && NR!=1 {  getline; } 1 {print} ' *.tsv > ${name}.tsv
"""
}



//* autofill
//* platform
//* platform
//* autofill

process STAR_Module_merge_transcriptome_bam {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_sorted.*bam$/) "star/$filename"}
input:
 tuple val(oldname), file(bamfiles)

output:
 tuple val(oldname), file("${oldname}.bam")  ,emit:g264_15_merged_bams00 
 tuple val(oldname), file("*_sorted*bai")  ,emit:g264_15_bam_index11 
 tuple val(oldname), file("*_sorted*bam")  ,emit:g264_15_sorted_bam23_g276_9 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/bowtie2-samtools:1.0.0" : "quay.io/viascientific/bowtie2-samtools:1.0.0" }"

script:
"""
num=\$(echo "${bamfiles.join(" ")}" | awk -F" " '{print NF-1}')
if [ "\${num}" -gt 0 ]; then
    samtools merge ${oldname}.bam ${bamfiles.join(" ")} && samtools sort -T ${oldname} -O bam -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
else
    mv ${bamfiles.join(" ")} ${oldname}.bam 2>/dev/null || true
    samtools sort -T ${oldname} -O bam -o ${oldname}_sorted.bam ${oldname}.bam && samtools index ${oldname}_sorted.bam
fi
"""
}

build_Salmon_index = params.Salmon_module_Check_Build_Salmon_Index.build_Salmon_index

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process Salmon_module_Check_Build_Salmon_Index {

input:
 path genome
 path gtf

output:
 path "$index"  ,emit:g268_42_salmon_index00_g268_43 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/salmon:1.0" : "quay.io/viascientific/salmon:1.0" }"

when:
build_Salmon_index == true && ((params.run_Salmon && (params.run_Salmon == "yes")) || !params.run_Salmon)

script:
index_dir = ""
if (params.salmon_index.indexOf('/') > -1 && params.salmon_index.indexOf('s3://') < 0){
	index_dir = file(params.salmon_index).getParent()
}
index = "SalmonIndex" 
salmon_index_parameters = params.Salmon_module_Check_Build_Salmon_Index.salmon_index_parameters
"""
if [ ! -e "${index_dir}/sa.bin" ] ; then
    echo "${index_dir}/sa.bin Salmon index not found"
    
    # filter_gtf_for_genes_in_genome.py --gtf ${gtf} --fasta ${genome} -o genome_filtered_genes.gtf
    gffread -F -w transcripts_raw.fa -g ${genome} ${gtf}
    cut -d ' ' -f1 transcripts_raw.fa > transcripts.fa

    grep '^>' $genome | cut -d ' ' -f 1 > decoys.txt
    sed -i.bak -e 's/>//g' decoys.txt
    cat transcripts.fa $genome > gentrome.fa
    salmon  index --threads $task.cpus -t gentrome.fa -d decoys.txt $salmon_index_parameters -i ${index}

else 
	ln -s ${index_dir} $index
fi
"""




}


process Salmon_module_check_Salmon_files {

input:
 path salmon

output:
 path "*/${salmon2}" ,optional:true  ,emit:g268_43_salmon_index02_g268_44 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/pipeline_base_image:1.0" : "quay.io/viascientific/pipeline_base_image:1.0" }"
stageInMode 'copy'

when:
(params.run_Salmon && (params.run_Salmon == "yes")) || !params.run_Salmon

script:
(cmd, salmon2) = pathChecker(salmon, params.salmon_index, "folder")
"""
$cmd
"""
}

//* params.salmon_index =  ""  //* @input
//* params.genome_sizes =  ""  //* @input
//* params.gtf =  ""  //* @input
//* @style @multicolumn:{fragment_length,standard_deviation} @condition:{single_or_paired_end_reads="single", fragment_length,standard_deviation}, {single_or_paired_end_reads="pair"}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 20 
}
//* platform
//* platform
//* autofill


process Salmon_module_salmon_quant {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /salmon_${name}$/) "salmon/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bam$/) "salmon/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bam.bai$/) "salmon/$filename"}
input:
 val mate
 tuple val(name), file(reads)
 path salmon_index
 path gtf
 path genome_sizes
 path genome

output:
 path "salmon_${name}"  ,emit:g268_44_outputDir00_g268_45 
 tuple val(name), file("*.bam") ,optional:true  ,emit:g268_44_bam_file11_g274_131 
 path "*.bam.bai" ,optional:true  ,emit:g268_44_bam_bai22 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/salmon:1.0" : "quay.io/viascientific/salmon:1.0" }"
disk 500.GB 

when:
(params.run_Salmon && (params.run_Salmon == "yes")) || !params.run_Salmon

script:
salmon_parameters = params.Salmon_module_salmon_quant.salmon_parameters
input_reads = mate == "single" ? "-r $reads" : "-1 ${reads[0]} -2 ${reads[1]}"
libType = params.Salmon_module_salmon_quant.libType
//. strandedness = meta.single_end ? 'U' : 'IU'
//     if (meta.strandedness == 'forward') {
//         strandedness = meta.single_end ? 'SF' : 'ISF'
//     } else if (meta.strandedness == 'reverse') {
//         strandedness = meta.single_end ? 'SR' : 'ISR'
"""
# --writeQualities added to support picard CollectMultipleMetrics
salmon quant --geneMap $gtf --threads $task.cpus --libType=$libType --index $salmon_index $input_reads  $salmon_parameters --writeMappings=${name}.sam --writeQualities -o salmon_${name}


if ls ${name}.sam 1> /dev/null 2>&1; then
	samtools view -S -F 4 -b ${name}.sam > ${name}_clean.bam
    samtools sort -o ${name}_sorted.bam ${name}_clean.bam && samtools index ${name}_sorted.bam
    rm ${name}_clean.bam ${name}.sam
fi


if [ -f salmon_${name}/quant.sf ]; then
  mv salmon_${name}/quant.sf  salmon_${name}/abundance_isoforms.tsv
fi


"""

}

//* autofill
//* platform
//* platform
//* autofill

process Salmon_module_Salmon_Alignment_Summary {

input:
 path kallistoDir

output:
 path "salmon_alignment_sum.tsv"  ,emit:g268_45_outFileTSV011_g_198 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;
my \$indir = \$ENV{'PWD'};

opendir D, \$indir or die "Could not open \$indir";
my @alndirs = sort { \$a cmp \$b } grep /^salmon_/, readdir(D);
closedir D;

my @a=();
my %b=();
my %c=();
my \$i=0;
my @headers = ();
my %tsv;
foreach my \$d (@alndirs){
    my \$dir = "\${indir}/\$d";
    my \$libname=\$d;
    \$libname=~s/salmon_//;
    my \$multimapped;
    my \$aligned;
    my \$total;
    my \$unique;
    
    # eg. [quant] processed 24,788 reads, 19,238 reads pseudoaligned
	chomp(\$total   = `cat \${dir}/aux_info/meta_info.json | grep 'num_processed' | sed 's/,//g' | sed 's/"//g' | sed 's/://g' | awk '{sum+=\\\$2} END {print sum}'`);
	chomp(\$aligned = `cat \${dir}/aux_info/meta_info.json | grep 'num_mapped' | sed 's/,//g' | sed 's/"//g' | sed 's/://g' | awk '{sum+=\\\$2} END {print sum}'`);
	chomp(\$unique = `cat \${dir}/aux_info/ambig_info.tsv  | awk -F"\\t" '{ sum+=\\\$1} END {print sum}'`);
    \$tsv{\$libname}=[\$libname, \$total];
    push(@{\$tsv{\$libname}}, \$aligned);
    push(@{\$tsv{\$libname}}, \$unique);
}

push(@headers, "Sample");
push(@headers, "Total Reads");
push(@headers, "Pseudoaligned Reads (Salmon)");
push(@headers, "Uniquely Mapped Reads (Salmon)");

my @keys = keys %tsv;
my \$summary = "salmon_alignment_sum.tsv";
my \$header_string = join("\\t", @headers);
`echo "\$header_string" > \$summary`;
foreach my \$key (@keys){
    my \$values = join("\\t", @{ \$tsv{\$key} });
        `echo "\$values" >> \$summary`;
}
"""
}

//* autofill
//* platform
//* platform
//* autofill

process Overall_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /overall_summary.tsv$/) "summary/$filename"}
input:
 path starSum
 path sequentialSum
 path hisatSum
 path rsemSum
 path adapterSum
 path trimmerSum
 path qualitySum
 path umiSum
 path kallistoSum
 path salmonSum

output:
 path "overall_summary.tsv" ,optional:true  ,emit:g_198_outputFileTSV00 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage;
use Data::Dumper;

my @header;
my %all_rows;
my @seen_cols;
my \$ID_header;

chomp(my \$contents = `ls *.tsv`);
my @rawFiles = split(/[\\n]+/, \$contents);
if (scalar @rawFiles == 0){
    exit;
}
my @files = ();
# order must be in this order for chipseq pipeline: bowtie->dedup
# rsem bam pipeline: dedup->rsem, star->dedup
# riboseq ncRNA_removal->star
my @order = ("adapter_removal","trimmer","quality","extractUMI","extractValid","tRAX","sequential_mapping","ncRNA_removal","bowtie","star","hisat2","tophat2", "dedup","rsem","kallisto","salmon","esat","count");
for ( my \$k = 0 ; \$k <= \$#order ; \$k++ ) {
    for ( my \$i = 0 ; \$i <= \$#rawFiles ; \$i++ ) {
        if ( \$rawFiles[\$i] =~ /\$order[\$k]/ ) {
            push @files, \$rawFiles[\$i];
        }
    }
}

print Dumper \\@files;
##add rest of the files
for ( my \$i = 0 ; \$i <= \$#rawFiles ; \$i++ ) {
    push(@files, \$rawFiles[\$i]) unless grep{\$_ == \$rawFiles[\$i]} @files;
}
print Dumper \\@files;

##Merge each file according to array order

foreach my \$file (@files){
        open IN,"\$file";
        my \$line1 = <IN>;
        chomp(\$line1);
        ( \$ID_header, my @header) = ( split("\\t", \$line1) );
        push @seen_cols, @header;

        while (my \$line=<IN>) {
        chomp(\$line);
        my ( \$ID, @fields ) = ( split("\\t", \$line) ); 
        my %this_row;
        @this_row{@header} = @fields;

        #print Dumper \\%this_row;

        foreach my \$column (@header) {
            if (! exists \$all_rows{\$ID}{\$column}) {
                \$all_rows{\$ID}{\$column} = \$this_row{\$column}; 
            }
        }   
    }
    close IN;
}

#print for debugging
#print Dumper \\%all_rows;
#print Dumper \\%seen_cols;

#grab list of column headings we've seen, and order them. 
my @cols_to_print = uniq(@seen_cols);
my \$summary = "overall_summary.tsv";
open OUT, ">\$summary";
print OUT join ("\\t", \$ID_header,@cols_to_print),"\\n";
foreach my \$key ( keys %all_rows ) { 
    #map iterates all the columns, and gives the value or an empty string. if it's undefined. (prevents errors)
    print OUT join ("\\t", \$key, (map { \$all_rows{\$key}{\$_} // '' } @cols_to_print)),"\\n";
}
close OUT;

sub uniq {
    my %seen;
    grep ! \$seen{\$_}++, @_;
}

"""


}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Salmon_module_Salmon_transcript_to_gene_count {

input:
 path outDir
 path gtf

output:
 path newoutDir  ,emit:g268_48_outputDir00_g268_47 

script:
newoutDir = "genes_" + outDir
"""
#!/usr/bin/env perl
use strict;
use Getopt::Long;
use IO::File;
use Data::Dumper;

my \$gtf_file = "${gtf}";
my \$transcript_matrix_in = "${outDir}/abundance_isoforms.tsv";
my \$transcript_matrix_out = "${outDir}/abundance_genes.tsv";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
  } 
}


# print Dumper \\%all_genes;

#Parse the salmon input file, determine gene IDs for each transcript, and calculate sum TPM values
my %gene_exp;
my %gene_length;
my %samples;
my \$ki_fh = IO::File->new(\$transcript_matrix_in, 'r');
my \$header = '';
my \$h = 0;
while (my \$ki_line = \$ki_fh->getline) {
  \$h++;
  chomp(\$ki_line);
  my @ki_entry = split("\\t", \$ki_line);
  my \$s = 0;
  if (\$h == 1){
    \$header = \$ki_line;
    my \$first_col = shift @ki_entry;
    my \$second_col = shift @ki_entry;
    foreach my \$sample (@ki_entry){
      \$s++;
      \$samples{\$s}{name} = \$sample;
    }
    next;
  }
  my \$trans_id = shift @ki_entry;
  my \$length = shift @ki_entry;
  my \$gene_id;
  if (\$all_genes{\$trans_id}){
    \$gene_id = \$all_genes{\$trans_id};
  }elsif(\$trans_id =~ /ERCC/){
    \$gene_id = \$trans_id;
  }else{
    print "\\n\\nCould not identify gene id from trans id: \$trans_id\\n\\n";
  }

  \$s = 0;
  foreach my \$value (@ki_entry){
    \$s++;
    \$gene_exp{\$gene_id}{\$s} += \$value;
  }
  if (\$gene_length{\$gene_id}){
    \$gene_length{\$gene_id} = \$length if (\$length > \$gene_length{\$gene_id});
  }else{
    \$gene_length{\$gene_id} = \$length;
  }

}
\$ki_fh->close;

my \$ko_fh = IO::File->new(\$transcript_matrix_out, 'w');
unless (\$ko_fh) { die('Failed to open file: '. \$transcript_matrix_out); }

print \$ko_fh "\$header\\n";
foreach my \$gene_id (sort {\$a cmp \$b} keys %gene_exp){
  print \$ko_fh "\$gene_id\\t\$gene_length{\$gene_id}\\t";
  my @vals;
  foreach my \$s (sort {\$a <=> \$b} keys %samples){
     push(@vals, \$gene_exp{\$gene_id}{\$s});
  }
  my \$val_string = join("\\t", @vals);
  print \$ko_fh "\$val_string\\n";
}


\$ko_fh->close;
if (checkFile("${outDir}")){
	rename ("${outDir}", "${newoutDir}");
}

sub checkFile {
    my (\$file) = @_;
    print "\$file\\n";
    return 1 if ( -e \$file );
    return 0;
}

"""
}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Salmon_module_Salmon_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "salmon_count/$filename"}
input:
 path salmonOut
 path gtf

output:
 path "*.tsv"  ,emit:g268_47_outputFile00_g304_42 

disk 1000.GB 

script:
"""
#!/usr/bin/env perl
use Data::Dumper;
use strict;

### Parse gtf file
my \$gtf_file = "${gtf}";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
my %all_trans; # map transcript_id of genes
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
    if(!exists(\$all_trans{\$attribs{'gene_id'}->[0]})){
        \$all_trans{\$attribs{'gene_id'}->[0]} = \$attribs{'transcript_id'}->[0];
    } else {
    	if (index(\$all_trans{\$attribs{'gene_id'}->[0]}, \$attribs{'transcript_id'}->[0]) == -1) {
			\$all_trans{\$attribs{'gene_id'}->[0]} = \$all_trans{\$attribs{'gene_id'}->[0]} . "," .\$attribs{'transcript_id'}->[0];
		}
    	
    }
  } 
}


print Dumper \\%all_trans;



#### Create summary table

my %tf = (
        expected_count => 4,
        tpm => 3
    );

my \$indir = \$ENV{'PWD'};
my \$outdir = \$ENV{'PWD'};

my @gene_iso_ar = ("genes","isoforms");
my @tpm_fpkm_expectedCount_ar = ("expected_count", "tpm");
for(my \$l = 0; \$l <= \$#gene_iso_ar; \$l++) {
    my \$gene_iso = \$gene_iso_ar[\$l];
    for(my \$ll = 0; \$ll <= \$#tpm_fpkm_expectedCount_ar; \$ll++) {
        my \$tpm_fpkm_expectedCount = \$tpm_fpkm_expectedCount_ar[\$ll];

        opendir D, \$indir or die "Could not open \$indir\\n";
        my @alndirs = sort { \$a cmp \$b } grep /^genes_salmon_/, readdir(D);
        closedir D;
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        foreach my \$d (@alndirs){ 
            my \$dir = "\${indir}/\$d";
            print \$d."\\n";
            my \$libname=\$d;
            \$libname=~s/genes_salmon_//;
            \$i++;
            \$a[\$i]=\$libname;
            open IN,"\${dir}/abundance_\${gene_iso}.tsv";
            \$_=<IN>;
            while(<IN>)
            {
                my @v=split; 
                # \$v[0] -> transcript_id
                # \$all_genes{\$v[0]} -> \$gene_id
                if (\$gene_iso eq "isoforms"){
                	\$c{\$v[0]}=\$all_genes{\$v[0]};
                } elsif (\$gene_iso eq "genes"){
                	\$c{\$v[0]}=\$all_trans{\$v[0]};
                } 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$tpm_fpkm_expectedCount}];
                 
            }
            close IN;
        }
        my \$outfile="\${indir}/"."\$gene_iso"."_expression_"."\$tpm_fpkm_expectedCount".".tsv";
        open OUT, ">\$outfile";
        if (\$gene_iso ne "isoforms") {
            print OUT "gene\\ttranscript";
        } else {
            print OUT "transcript\\tgene";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\\t\$a[\$j]";
        }
        print OUT "\\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\\t\$b{\$key}{\$j}";
            }
            print OUT "\\n";
        }
        close OUT;
    }
}

"""
}

//* params.pdfbox_path =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 32
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Salmon_Picard {

input:
 tuple val(name), file(bam)

output:
 path "*_metrics"  ,emit:g274_121_outputFileOut00_g274_82 
 path "results/*.pdf"  ,emit:g274_121_outputFilePdf12_g274_82 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/picard:1.0" : "quay.io/viascientific/picard:1.0" }"

when:
(params.run_Picard_CollectMultipleMetrics && (params.run_Picard_CollectMultipleMetrics == "yes")) || !params.run_Picard_CollectMultipleMetrics

script:
"""
picard CollectMultipleMetrics OUTPUT=${name}_multiple.out VALIDATION_STRINGENCY=LENIENT INPUT=${bam}
mkdir results && java -jar ${params.pdfbox_path} PDFMerger *.pdf results/${name}_multi_metrics.pdf
"""
}


process BAM_Analysis_Module_Salmon_Picard_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "picard_summary_salmon/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "rseqc_salmon/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /results\/.*.pdf$/) "picard_summary_pdf_salmon/$filename"}
input:
 path picardOut
 val mate
 path picardPdf

output:
 path "*.tsv"  ,emit:g274_82_outputFileTSV00 
 path "results/*.pdf"  ,emit:g274_82_outputFilePdf11 

script:
"""
#!/usr/bin/env perl
use List::Util qw[min max];
use strict;
use File::Basename;
use Getopt::Long;
use Pod::Usage; 
use Data::Dumper;

runCommand("mkdir results && mv *.pdf results/. ");

my \$indir = \$ENV{'PWD'};
my \$outd = \$ENV{'PWD'};
my @files = ();
my @outtypes = ("CollectRnaSeqMetrics", "alignment_summary_metrics", "base_distribution_by_cycle_metrics", "insert_size_metrics", "quality_by_cycle_metrics", "quality_distribution_metrics" );

foreach my \$outtype (@outtypes)
{
my \$ext="_multiple.out";
\$ext.=".\$outtype" if (\$outtype ne "CollectRnaSeqMetrics");
@files = <\$indir/*\$ext>;

my @rowheaders=();
my @libs=();
my %metricvals=();
my %histvals=();

my \$pdffile="";
my \$libname="";
foreach my \$d (@files){
  my \$libname=basename(\$d, \$ext);
  print \$libname."\\n";
  push(@libs, \$libname); 
  getMetricVals(\$d, \$libname, \\%metricvals, \\%histvals, \\@rowheaders);
}

my \$sizemetrics = keys %metricvals;
write_results("\$outd/\$outtype.stats.tsv", \\@libs,\\%metricvals, \\@rowheaders, "metric") if (\$sizemetrics>0);
my \$sizehist = keys %histvals;
write_results("\$outd/\$outtype.hist.tsv", \\@libs,\\%histvals, "none", "nt") if (\$sizehist>0);

}

sub write_results
{
  my (\$outfile, \$libs, \$vals, \$rowheaders, \$name )=@_;
  open(OUT, ">\$outfile");
  print OUT "\$name\\t".join("\\t", @{\$libs})."\\n";
  my \$size=0;
  \$size=scalar(@{\${\$vals}{\${\$libs}[0]}}) if(exists \${\$libs}[0] and exists \${\$vals}{\${\$libs}[0]} );
  
  for (my \$i=0; \$i<\$size;\$i++)
  { 
    my \$rowname=\$i;
    \$rowname = \${\$rowheaders}[\$i] if (\$name=~/metric/);
    print OUT \$rowname;
    foreach my \$lib (@{\$libs})
    {
      print OUT "\\t".\${\${\$vals}{\$lib}}[\$i];
    } 
    print OUT "\\n";
  }
  close(OUT);
}

sub getMetricVals{
  my (\$filename, \$libname, \$metricvals, \$histvals,\$rowheaders)=@_;
  if (-e \$filename){
     my \$nextisheader=0;
     my \$nextisvals=0;
     my \$nexthist=0;
     open(IN, \$filename);
     while(my \$line=<IN>)
     {
       chomp(\$line);
       @{\$rowheaders}=split(/\\t/, \$line) if (\$nextisheader && !scalar(@{\$rowheaders})); 
       if (\$nextisvals) {
         @{\${\$metricvals}{\$libname}}=split(/\\t/, \$line);
         \$nextisvals=0;
       }
       if(\$nexthist){
          my @vals=split(/[\\s\\t]+/,\$line); 
          push(@{\${\$histvals}{\$libname}}, \$vals[1]) if (exists \$vals[1]);
       }
       \$nextisvals=1 if (\$nextisheader); \$nextisheader=0;
       \$nextisheader=1 if (\$line=~/METRICS CLASS/);
       \$nexthist=1 if (\$line=~/normalized_position/);
     } 
  }
  
}


sub runCommand {
	my (\$com) = @_;
	if (\$com eq ""){
		return "";
    }
    my \$error = system(@_);
	if   (\$error) { die "Command failed: \$error \$com\\n"; }
    else          { print "Command successful: \$com\\n"; }
}
"""

}

igv_extention_factor = params.BAM_Analysis_Module_Salmon_IGV_BAM2TDF_converter.igv_extention_factor
igv_window_size = params.BAM_Analysis_Module_Salmon_IGV_BAM2TDF_converter.igv_window_size

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Salmon_IGV_BAM2TDF_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tdf$/) "igvtools_salmon/$filename"}
input:
 val mate
 tuple val(name), file(bam)
 path genomeSizes

output:
 path "*.tdf"  ,emit:g274_131_outputFileOut00 

when:
(params.run_IGV_TDF_Conversion && (params.run_IGV_TDF_Conversion == "yes")) || !params.run_IGV_TDF_Conversion

script:
pairedText = (params.nucleicAcidType == "dna" && mate == "pair") ? " --pairs " : ""
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
"""
$runSamtools
igvtools count -w ${igv_window_size} -e ${igv_extention_factor} ${pairedText} ${nameFinal} ${name}.tdf ${genomeSizes}
"""
}


process BAM_Analysis_Module_Salmon_bam_sort_index {

input:
 tuple val(name), file(bam)

output:
 tuple val(name), file("bam/*.bam"), file("bam/*.bam.bai")  ,emit:g274_143_bam_bai00_g274_134 

when:
params.run_BigWig_Conversion == "yes" || params.run_RSeQC == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = "samtools index ${nameAll}"
    nameFinal = nameAll
} else {
    runSamtools = "samtools sort -o ${name}_sorted.bam $bam && samtools index ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}

"""
$runSamtools
mkdir -p bam
mv ${name}_sorted.bam ${name}_sorted.bam.bai bam/.
"""
}



//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 30
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.bw$/) "bigwig_salmon/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path genomeSizes

output:
 path "*.bw" ,optional:true  ,emit:g274_142_outputFileBw00 
 path "publish/*.bw" ,optional:true  ,emit:g274_142_publishBw10_g274_145 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/deeptools:3.5.4--pyhdfd78af_1" : "quay.io/viascientific/deeptools:3.5.4--pyhdfd78af_1" }"

when:
params.run_BigWig_Conversion == "yes"

script:
nameAll = bam.toString()
if (nameAll.contains('_sorted.bam')) {
    runSamtools = ""
    nameFinal = nameAll
} else {
    runSamtools = "mv $bam ${name}_sorted.bam "
    nameFinal = "${name}_sorted.bam"
}
deeptools_parameters = params.BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter.deeptools_parameters
visualize_bigwig_in_reports = params.BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter.visualize_bigwig_in_reports

"""
$runSamtools
bamCoverage ${deeptools_parameters}  -b ${nameFinal} -o ${name}.bw 

if [ "${visualize_bigwig_in_reports}" == "yes" ]; then
	mkdir -p publish
	mv ${name}.bw publish/.
fi
"""

}

//* params.bed =  ""  //* @input
//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 10
}
//* platform
//* platform
//* autofill

process BAM_Analysis_Module_Salmon_RSeQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rseqc_salmon/$filename"}
input:
 tuple val(name), file(bam), file(bai)
 path bed
 val mate

output:
 path "*"  ,emit:g274_134_outputFileOut00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/rseqc:1.0" : "quay.io/viascientific/rseqc:1.0" }"

when:
(params.run_RSeQC && (params.run_RSeQC == "yes")) || !params.run_RSeQC

script:
run_bam_stat = params.BAM_Analysis_Module_Salmon_RSeQC.run_bam_stat
run_read_distribution = params.BAM_Analysis_Module_Salmon_RSeQC.run_read_distribution
run_inner_distance = params.BAM_Analysis_Module_Salmon_RSeQC.run_inner_distance
run_junction_annotation = params.BAM_Analysis_Module_Salmon_RSeQC.run_junction_annotation
run_junction_saturation = params.BAM_Analysis_Module_Salmon_RSeQC.run_junction_saturation
//run_geneBody_coverage and run_infer_experiment needs subsampling
run_geneBody_coverage = params.BAM_Analysis_Module_Salmon_RSeQC.run_geneBody_coverage
run_infer_experiment = params.BAM_Analysis_Module_Salmon_RSeQC.run_infer_experiment
"""
# junction_saturation is memory intensive process, so execute at first in case it hits the memory limit
if [ "$run_junction_saturation" == "true" ]; then junction_saturation.py -i $bam  -r $bed -o ${name}; fi
if [ "$run_bam_stat" == "true" ]; then bam_stat.py  -i ${bam} > ${name}.bam_stat.txt; fi
if [ "$run_read_distribution" == "true" ]; then read_distribution.py  -i ${bam} -r ${bed}> ${name}.read_distribution.out; fi


if [ "$run_infer_experiment" == "true" -o "$run_geneBody_coverage" == "true" ]; then
	numAlignedReads=\$(samtools view -c -F 4 $bam)

	if [ "\$numAlignedReads" -gt 1000000 ]; then
    	echo "Read number is greater than 1000000. Subsampling..."
    	finalRead=1000000
    	fraction=\$(samtools idxstats  $bam | cut -f3 | awk -v ct=\$finalRead 'BEGIN {total=0} {total += \$1} END {print ct/total}')
    	samtools view -b -s \${fraction} $bam > ${name}_sampled.bam
    	samtools index ${name}_sampled.bam
    	if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i ${name}_sampled.bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i ${name}_sampled.bam  -r $bed -o ${name}; fi
	else
		if [ "$run_infer_experiment" == "true" ]; then infer_experiment.py -i $bam  -r $bed > ${name}; fi
		if [ "$run_geneBody_coverage" == "true" ]; then geneBody_coverage.py -i $bam  -r $bed -o ${name}; fi
	fi

fi


if [ "${mate}" == "pair" ]; then
	if [ "$run_inner_distance" == "true" ]; then inner_distance.py -i $bam  -r $bed -o ${name}.inner_distance > stdout.txt; fi
	if [ "$run_inner_distance" == "true" ]; then head -n 2 stdout.txt > ${name}.inner_distance_mean.txt; fi
fi
if [ "$run_junction_annotation" == "true" ]; then junction_annotation.py -i $bam  -r $bed -o ${name}.junction_annotation 2> ${name}.junction_annotation.log; fi
if [ -e class.log ] ; then mv class.log ${name}_class.log; fi
if [ -e log.txt ] ; then mv log.txt ${name}_log.txt; fi
if [ -e stdout.txt ] ; then mv stdout.txt ${name}_stdout.txt; fi


"""

}


process BAM_Analysis_Module_Salmon_Genome_Browser {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "genome_browser_salmon/$filename"}
input:
 path bigwigs
 path "group.txt"

output:
 path "*"  ,emit:g274_145_bigWig_file00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/python-basics:3.0" : "quay.io/viascientific/python-basics:3.0" }"

when:
(bams && bams.size() > 0 && bams.every { !it.startsWith("NO_FILE") }) || (beds && beds.size() > 0 && beds.every { !it.startsWith("NO_FILE") } ) || (bigwigs && bigwigs.size() > 0 && bigwigs.every { !it.startsWith("NO_FILE") } )

script:
genome_build = ""
group_file = "group.txt"
try { bam_files = bams } catch (MissingPropertyException e) { bam_files = [] }
try { bed_files = beds } catch (MissingPropertyException e) { bed_files = [] }
try { bigwig_files = bigwigs } catch (MissingPropertyException e) { bigwig_files = [] }
try { genome_build = params.genome_build ? params.genome_build : "genome" } catch (MissingPropertyException e) { genome_build = "genome" }
try { gtf_source = params.gtf_source ? params.gtf_source : gtf_source } catch (MissingPropertyException e) { gtf_source = "" }

if (params.genome_source){
	genome_source_url = params.genome_source
	genome_source_file = ""
} else if (genome_src) {
	genome_source_url ='{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_salmon' + "/src/genome.fa"
	genome_source_file = genome_src
}


sourceFiles=[]
sourceFiles = bam_files + bed_files + bigwig_files
sourceFiles = sourceFiles.findAll { !it.startsWith("NO_FILE") }
sourceFiles = sourceFiles.join(" ")

genome_build_map = [
    "mm10": "mm10",
    "hg19": "hg19",
    "hg38": "hg38",
    "rn6": "rn6",
    "GRCz11": "GRCz11",
    "ce11": "ce11",
    "dm6": "dm6",
    "sacCer3": "sacCer3",
    "ASM294v2": "ASM294v2",
    "ASM584v2": "ASM584v2",
    "canFam3": "canFam3"
]

genome_build_short = ""
genome_build_map.each { key, value ->
    if (genome_build.contains(key)) {
        genome_build_short = value
    }
}

"""
#!/usr/bin/env python3

import glob,json,os,sys,csv,random,shutil,requests,subprocess
from pathlib import Path
from typing import Dict, List
import xml.etree.ElementTree as ET
from urllib.parse import urlparse

def is_valid_url_string(url):
    try:
        result = urlparse(url)
        # A URL is considered valid if it has a scheme and netloc
        return all([result.scheme, result.netloc])
    except ValueError:
        return False

def check_url_existence(url):
    if not is_valid_url_string(url):
        print(f"Invalid URL: {url}")
        return False
    try:
        response = requests.head(url, allow_redirects=True)
        # Check if the status code is in the success range (200-399)
        return 200 <= response.status_code < 400
    except requests.RequestException as e:
        print(f"Request failed: {e}")
        return False

def get_lib_val(str, libname):
    locusLib = {}
    # MYC locations
    locusLib["hg19"] = "chr8:128,746,315-128,755,680"
    locusLib["hg38"] = "chr8:127,733,434-127,744,951"
    locusLib["mm10"] = "chr15:61,983,341-61,992,361"
    locusLib["rn6"] = "chr7:102,584,313-102,593,240"
    locusLib["dm6"] = "chrX:3,371,159-3,393,697"
    locusLib["canFam3"] = "chr13:25,198,772-25,207,309"

    cytobandLib = {}
    cytobandLib["hg19"] = "https://igv-genepattern-org.s3.amazonaws.com/genomes/seq/hg19/cytoBand.txt"
    cytobandLib["hg38"] = "https://s3.amazonaws.com/igv.org.genomes/hg38/annotations/cytoBandIdeo.txt.gz"
    cytobandLib["mm10"] = "https://s3.amazonaws.com/igv.broadinstitute.org/annotations/mm10/cytoBandIdeo.txt.gz"
    cytobandLib["rn6"] = "https://s3.amazonaws.com/igv.org.genomes/rn6/cytoBand.txt.gz"
    cytobandLib["dm6"] = "https://s3.amazonaws.com/igv.org.genomes/dm6/cytoBandIdeo.txt.gz"
    cytobandLib["ce11"] = "https://s3.amazonaws.com/igv.org.genomes/ce11/cytoBandIdeo.txt.gz"
    cytobandLib["canFam3"] = "https://s3.amazonaws.com/igv.org.genomes/canFam3/cytoBandIdeo.txt.gz"
    
    lib = {}
    if libname == "cytoband":
        lib = cytobandLib
    elif libname == "locus":
        lib = locusLib
    
    for key, value in lib.items():
        if key.lower() in str.lower():
            return value
    return None

def find_and_move_folders_with_bw_files(start_dir):
    source_dir = "src"
    if os.path.exists(source_dir)!=True:
        os.makedirs(source_dir)
    subprocess.getoutput(f"cp ${sourceFiles} {source_dir}/. ")
    if os.path.exists("${genome_source_file}")==True:
        subprocess.getoutput(f"cp ${genome_source_file} {source_dir}/genome.fa")
        cmd = ["samtools", "faidx", f"{source_dir}/genome.fa"]
        p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        stdout, stderr = p.communicate()
        print(stdout.decode())
        print(stderr.decode())
        if p.returncode != 0:
            sys.exit(p.returncode)

def Generate_HubFile(groupfile):
    # hub.txt
    Hub = open("hub.txt", "w")
    Hub.write("hub UCSCHub \\n")
    Hub.write("shortLabel UCSCHub \\n")
    Hub.write("longLabel UCSCHub \\n")
    Hub.write("genomesFile genomes.txt \\n")
    Hub.write("email support@viascientific.com \\n")
    Hub.write("\\n")
    Hub.close()

    # genomes.txt
    genomes = open("genomes.txt", "w")
    genomes.write("genome ${genome_build_short} \\n")
    genomes.write("trackDb src/trackDb.txt \\n")
    genomes.write("\\n")
    genomes.close()
    #trackDb = open("src/trackDb.txt", "w")
    path = r'src/*.bw'
    files = glob.glob(path)
    files.sort()
    sample={}
    for i in files:
        temp=i.split('.')[0]
        temp=temp.replace('src/','')
        if temp in sample.keys():
            sample[temp].append(i.replace('src/',''))
        else:
            sample[temp]=[]
            sample[temp].append(i.replace('src/',''))
    second_layer_indent=" "*2
    third_layer_indent = " " * 14
    if not groupfile or not os.path.isfile(groupfile) or os.stat(groupfile).st_size == 0:
        #No GroupFile
        trackDb = open("src/trackDb.txt", "w")
        for i in sample.keys():
            trackDb.write('track %s\\n' %i)
            trackDb.write('shortLabel %s\\n' %i)
            trackDb.write('longLabel %s\\n' %i)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for j in sample[i]:
                trackDb.write(second_layer_indent+'track %s\\n' % j)
                trackDb.write(second_layer_indent+'bigDataUrl %s\\n' % j)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % j)
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %i)
                trackDb.write('\\n')
        trackDb.close()
    else:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_to_sample={}
        for cond in condition:
            if cond not in condition_to_sample.keys():
                condition_to_sample[cond]=[]
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
            else:
                for i in sample.keys():
                    if data_parsed[i]['group']==cond:
                        condition_to_sample[cond].append(i)
        trackDb = open("src/trackDb.txt", "w")
        for cond in condition:
            trackDb.write('track %s\\n' %cond)
            trackDb.write('shortLabel %s\\n' %cond)
            trackDb.write('longLabel %s\\n' %cond)
            trackDb.write('visibility full\\n')
            trackDb.write('compositeTrack on\\n')
            trackDb.write('type bigWig\\n')
            trackDb.write('\\n')
            for samp in condition_to_sample[cond]:
                trackDb.write(second_layer_indent+'track %s\\n' % samp)
                trackDb.write(second_layer_indent+'shortLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'longLabel %s\\n' % samp)
                trackDb.write(second_layer_indent+'view Signal \\n')
                trackDb.write(second_layer_indent+'visibility full \\n')
                trackDb.write(second_layer_indent+'viewLimits 0:20 \\n')
                trackDb.write(second_layer_indent+'autoScale on \\n')
                trackDb.write(second_layer_indent+'maxHeightPixels 128:20:8 \\n')
                trackDb.write(second_layer_indent+'configurable on \\n')
                trackDb.write(second_layer_indent+'type bigWig\\n')
                trackDb.write(second_layer_indent+'parent %s\\n' %cond)
                trackDb.write('\\n')
                for file in sample[samp]:
                    trackDb.write(third_layer_indent + 'track %s\\n' % file)
                    trackDb.write(third_layer_indent + 'bigDataUrl %s\\n' % file)
                    trackDb.write(third_layer_indent + 'shortLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'longLabel %s\\n' % file)
                    trackDb.write(third_layer_indent + 'type bigWig\\n')
                    trackDb.write(third_layer_indent+'parent %s\\n' %samp)

                    trackDb.write('\\n')

        trackDb.close()



def getFileFormat(file, type):
    format = ""
    parts = file.rsplit('.', 1)
    if type == "igv_json":
        if parts[-1] == "bw":
            format =  "bigwig"
        elif parts[-1] == "bam":
            format = "bam"
        elif parts[-1] == "bed":
            format = "bed"
        elif parts[-1] == "bedgraph":
            format = "bedgraph"
        elif parts[-1] == "gff":
            format = "gff"
        elif parts[-1] == "gtf":
            format = "gtf"
    
    return format


def getUrlLib():
    # Get the basename of the original path
    gtf_source_base_name = os.path.basename("${gtf_source}")
    gtf_source_sorted = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz")
    print(gtf_source_sorted)
    gtf_source_sorted_index = os.path.join(os.path.dirname("${gtf_source}"), f"{os.path.splitext(gtf_source_base_name)[0]}.sorted.gtf.gz.tbi")
    print(gtf_source_sorted_index)
    lib = {}
    if check_url_existence(gtf_source_sorted):
        lib["gtfURL"] = gtf_source_sorted
    else:
        lib["gtfURL"] = "${gtf_source}"
    if check_url_existence(gtf_source_sorted_index):
        lib["gtfIndexURL"] = gtf_source_sorted_index
    lib["fastaURL"] = "${genome_source_url}"
    lib["fastaIndexURL"] = "${genome_source_url}.fai"
    
    return lib




def Generating_Json_files(groupfile, publishWebDir):
    urlLib = getUrlLib()
    
    data = {}
    data["reference"] = {}
    data["reference"]["id"] = "${genome_build}"
    data["reference"]["name"] = "${genome_build}"
    data["reference"]["fastaURL"] = urlLib["fastaURL"]
    data["reference"]["indexURL"] = urlLib["fastaIndexURL"]
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    if cytobandurl is not None:
        data["reference"]["cytobandURL"] = cytobandurl
    if locusStr is not None:
        data["locus"] = []
        data["locus"].append(locusStr)
    data["tracks"] = []
    # prepare gtf Track
    gtfTrack = {}
    gtfTrack["name"] = "${genome_build}"
    gtfTrack["gtf"] = "gtf"
    gtfTrack["url"] = urlLib["gtfURL"]
    if "gtfIndexURL" in urlLib:
        gtfTrack["indexURL"] = urlLib["gtfIndexURL"]

    # prepare cytobands Track
    if groupfile and os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        samplesheet = open(groupfile)
        table = csv.reader(samplesheet, delimiter="\t", quotechar='\\"')
        table_parsed = []
        data_parsed = dict()
        for rows in table:
            table_parsed.append(rows)
        data_column = table_parsed[0]
        table_parsed.pop(0)
        for rows in table_parsed:
            data_parsed[rows[0]] = dict()
            for i in range(len(data_column)):
                data_parsed[rows[0]][data_column[i]] = rows[i]
        condition = list()
        samplesheet.close()
        for j in data_parsed.keys():
            if data_parsed[j]['group'] not in condition:
                condition.append(data_parsed[j]['group'])
        condition_color_dict = dict()
        for cond in condition:
            r = lambda: random.randint(0, 255)
            condition_color_dict[cond] = '#%02X%02X%02X' % (r(), r(), r())

    # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                if basename in data_parsed:
                    newdata[file] = data_parsed[basename]
                    newdata[file]["fullname"] = file

        tracks = []
        for j in newdata.keys():
            parts = j.split(".")
            format = getFileFormat(j, "igv_json")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": condition_color_dict[newdata[j]['group']],
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
    else:

        # get all the files in directories
        newdata = {}
        for filepath in glob.iglob('./src/*.bw', recursive=True):
            if os.path.isfile(filepath):
                file = os.path.basename(filepath)
                basename = file.split('.')[0]
                newdata[file] = basename
                newdata[file] = file
        tracks = []
        for j in newdata.keys():
            format = getFileFormat(j, "igv_json")
            parts = j.split(".")
            sortName = parts[0]
            sortGroup = parts[-2] + "_" + parts[-1]
            r = lambda: random.randint(0, 255)
            tracktoadd = {
                "url": publishWebDir + "/" + j,
                "color": '#%02X%02X%02X' % (r(), r(), r()),
                "format": format,
                "filename": j,
                "sortName": sortName,
                "sortGroup": sortGroup,
                "sourceType": "file",
                "height": 50,
                "autoscale": True,
                "order": 4}
            tracks.append(tracktoadd)

        tracks.sort(key=lambda x: x["sortName"])
        tracks.sort(key=lambda x: x["sortGroup"])

        data['tracks'] = tracks
        data['tracks'].insert(0, gtfTrack)

        with open('./access_IGV.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=4)
        f.close()
        
def read_group_file(groupfile: Path) -> Dict[str, Dict[str, str]]:
    if os.path.isfile(groupfile) and os.stat(groupfile).st_size != 0:
        groupfile = Path(groupfile)
        with groupfile.open("r") as file:
            reader = csv.DictReader(file, delimiter="\t")
            return {row["sample_name"]: row for row in reader}
    else:
        return 0

def generate_color_dict(groups: List[str]) -> Dict[str, str]:
    return {
        group: f"#{random.randint(0, 255):02X}{random.randint(0, 255):02X}{random.randint(0, 255):02X}"
        for group in groups
    }

def create_igv_session(
    data: Dict[str, Dict[str, str]], publish_web_dir: Path
) -> str:
    urlLib = getUrlLib()
    cytobandurl = get_lib_val("${genome_build}", "cytoband")
    locusStr = get_lib_val("${genome_build}", "locus")
    locusStrAll = ""
    indexUrlText = ""
    cytobandURLText = ""
    gtfIndexText = ""
    
    if "fastaIndexURL" in urlLib:
        indexUrlText = f'index="{urlLib["fastaIndexURL"]}"'
    if cytobandurl is not None:
        cytobandURLText = f'cytoband="{cytobandurl}"'
    if locusStr is not None:
        locusStrAll = f'locus="{locusStr}"'
    if "gtfIndexURL" in urlLib:
        gtfIndexText = f'index="{urlLib["gtfIndexURL"]}"'
        
        
    header = '<?xml version="1.0" encoding="UTF-8" standalone="no"?>'
    session_start = f'<Session {indexUrlText} {cytobandURLText} genome="{urlLib["fastaURL"]}"  {locusStrAll} nextAutoscaleGroup="9" version="8">'
    resource_start = '<Resources>'
    resource_end = '</Resources>'
    resources = []
    tracks = []
    panel_start = '<Panel height="622" name="DataPanel" width="1456">'
    if "gtfURL" in urlLib and check_url_existence(urlLib["gtfURL"]):
        resources.append(f'<Resource {gtfIndexText} path="{urlLib["gtfURL"]}" type="gtf" name="${genome_build}"/>')
        track = f'<Track attributeKey="{urlLib["gtfURL"]}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{urlLib["gtfURL"]}" name="${genome_build}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false" type="LOG"/></Track>'
        tracks.append(track)
    if data!=0:
        groups = set(sample_data["group"] for sample_data in data.values())
        color_dict = generate_color_dict(list(groups))
        for filepath in Path('./src').glob('*'):
            print("suffix:")
            print(filepath.suffix)
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                print("2")
                if filepath.stem in data:
                    track_info = data[filepath.stem]
                    track_color = color_dict[track_info["group"]]
                    track = f'<Track altColor="{track_color}" attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" color="{track_color}" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
                else:
                    track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                    resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}"/>'
                    tracks.append(track)
                    resources.append(resource)
    else:
        for filepath in Path('./src').glob('*'):
            if filepath.suffix not in {'.txt', '.fa', '.fasta','.fai'}:
                track = f'<Track attributeKey="{publish_web_dir}/{filepath.name}" autoScale="true" clazz="org.broad.igv.track.DataSourceTrack" fontSize="10" id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" renderer="BAR_CHART" visible="true" windowFunction="mean"><DataRange baseline="0.0" drawBaseline="true" flipAxis="false"  type="LOG"/></Track>'
                tracks.append(track)
                resource = f'<Resource id="{publish_web_dir}/{filepath.name}" name="{filepath.stem}" path="{publish_web_dir}/{filepath.name}" />'
                resources.append(resource)

    panel_end = "</Panel>"
    hidden_attributes = '<HiddenAttributes><Attribute name="DATA FILE"/><Attribute name="DATA TYPE"/><Attribute name="NAME"/></HiddenAttributes>'
    session_end = "</Session>"
    if len(resources) == 1:
        resources.insert(0, resources[0])
    if len(tracks) == 1:
        tracks.insert(0, '<Track></Track>')

    xml_content = header + session_start + resource_start + "".join(resources) + resource_end + panel_start + "".join(tracks) + panel_end + hidden_attributes + session_end
    write_xml_file(xml_content, Path("./access_IGV.xml"))


def write_xml_file(xml_content: str, output_path: Path):
    with output_path.open("w") as file:
        file.write(xml_content)

if __name__ == "__main__":
    publish_web_dir = '{{FOUNDRY_WEB_REPORT_DIR}}/' + 'genome_browser_salmon' + "/src"
    find_and_move_folders_with_bw_files(".")
    if "${genome_build_short}" != "":
        Generate_HubFile("${group_file}")
    # Generating_Json_files("${group_file}", publish_web_dir)
    # XML File Generation
    group_data = read_group_file("${group_file}")
    create_igv_session(group_data, publish_web_dir)
    
"""
}

//* @style @array:{run_name,run_parameters} @multicolumn:{run_name,run_parameters}

process Bam_Quantify_Module_STAR_featureCounts_Prep {

input:
 val run_featureCounts

output:
 val run_params  ,emit:g276_0_run_parameters02_g276_1 

when:
run_featureCounts == "yes"

script:
run_name = params.Bam_Quantify_Module_STAR_featureCounts_Prep.run_name
run_parameters = params.Bam_Quantify_Module_STAR_featureCounts_Prep.run_parameters
sense_antisense = params.Bam_Quantify_Module_STAR_featureCounts_Prep.sense_antisense

//define run_name and run_parameters in map item and push into run_params array
run_params = []
for (i = 0; i < run_parameters.size(); i++) {
   map = [:]
   map["run_name"] = run_name[i].replaceAll(" ","_").replaceAll(",","_").replaceAll(";","_").replaceAll("'","_").replaceAll('"',"_")
   map["run_parameters"] = run_parameters[i]
   run_params[i] = map
}
templateRunParams = run_parameters[0] ? run_parameters[0] : "-g gene_id -s 0 -Q 20 -T 2 -B -d 50 -D 1000 -C --fracOverlap 0 --minOverlap 1"
if (sense_antisense == "Yes"){
   map = [:]
   map["run_name"] = "gene_id_forward_expression"
   map["run_parameters"] = templateRunParams.replaceAll("transcript_id","gene_id").replaceAll("-s 0","-s 1").replaceAll("-s 2","-s 1")
   run_params.push(map)
   map = [:]
   map["run_name"] = "gene_id_reverse_expression"
   map["run_parameters"] = templateRunParams.replaceAll("transcript_id","gene_id").replaceAll("-s 0","-s 2").replaceAll("-s 1","-s 2")
   run_params.push(map)
   map = [:]
   map["run_name"] = "transcript_id_forward_expression"
   map["run_parameters"] = templateRunParams.replaceAll("gene_id","transcript_id").replaceAll("-s 0","-s 1").replaceAll("-s 2","-s 1")
   run_params.push(map)
   map = [:]
   map["run_name"] = "transcript_id_reverse_expression"
   map["run_parameters"] = templateRunParams.replaceAll("gene_id","transcript_id").replaceAll("-s 0","-s 2").replaceAll("-s 1","-s 2")
   run_params.push(map)
}
"""
"""

}

//* params.gtf =  ""  //* @input


process Bam_Quantify_Module_STAR_featureCounts {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "featureCounts_after_STAR/$filename"}
input:
 tuple val(name), file(bam)
 val paired
 each run_params
 path gtf
 path saf

output:
 path "*"  ,emit:g276_1_outputFileTSV00_g276_2 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/subread:1.6.4--h84994c4_1" : "quay.io/viascientific/subread:1.6.4--h84994c4_1" }"

script:
pairText = ""
if (paired == "pair"){
    pairText = "-p"
}

run_name = run_params["run_name"] 
run_parameters = run_params["run_parameters"] 
// The default annotation file is the GTF file. However, if a SAF file is provided, it will be used as the annotation file instead.
annotationText = saf.name.startsWith('NO_FILE') ? "-a ${gtf} -F GTF" : "-a ${saf} -F SAF"


"""
featureCounts ${pairText} ${run_parameters} ${annotationText} -o ${name}@${run_name}@fCounts.txt ${bam}
## remove first line
sed -i '1d' ${name}@${run_name}@fCounts.txt

"""
}

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_STAR_featureCounts_summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_featureCounts.tsv$/) "featureCounts_after_STAR_summary/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_featureCounts.sum.tsv$/) "featureCounts_after_STAR_details/$filename"}
input:
 path featureCountsOut

output:
 path "*_featureCounts.tsv"  ,emit:g276_2_outputFile00_g305_42 
 path "*_featureCounts.sum.tsv"  ,emit:g276_2_outFileTSV11 

script:
"""
#!/usr/bin/env perl

# Step 1: Merge count files
my %tf = ( expected_count => 6 );
my @run_name=();
chomp(my \$contents = `ls *@fCounts.txt`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
    \$file=~/(.*)\\@(.*)\\@fCounts\\.txt/;
    my \$runname = \$2;
    push(@run_name, \$runname) unless grep{\$_ eq \$runname} @run_name;
}


my @expectedCount_ar = ("expected_count");
for(\$l = 0; \$l <= \$#run_name; \$l++) {
    my \$runName = \$run_name[\$l];
    for(\$ll = 0; \$ll <= \$#expectedCount_ar; \$ll++) {
        my \$expectedCount = \$expectedCount_ar[\$ll];
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        chomp(my \$contents = `ls *\\@\${runName}\\@fCounts.txt`);
        my @files = split(/[\\n]+/, \$contents);
        foreach my \$file (@files){
        \$i++;
        \$file=~/(.*)\\@\${runName}\\@fCounts\\.txt/;
        my \$libname = \$1; 
        \$a[\$i]=\$libname;
        open IN, \$file;
            \$_=<IN>;
            while(<IN>){
                my @v=split; 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$expectedCount}];
                \$c{\$v[0]}=\$v[5]; #length column
            }
            close IN;
        }
        my \$outfile="\$runName"."_featureCounts.tsv";
        open OUT, ">\$outfile";
        if (\$runName eq "transcript_id") {
            print OUT "transcript\tlength";
        } else {
            print OUT "gene\tlength";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\t\$a[\$j]";
        }
        print OUT "\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\t\$b{\$key}{\$j}";
            }
            print OUT "\n";
        }
        close OUT;
         
    }
}


	

# Step 2: Merge summary files
for(\$l = 0; \$l <= \$#run_name; \$l++) {
    my \$runName = \$run_name[\$l];
    my @a=();
    my %b=();
    my \$i=0;
    chomp(my \$contents = `ls *\\@\${runName}\\@fCounts.txt.summary`);
    my @files = split(/[\\n]+/, \$contents);
    foreach my \$file (@files){
        \$i++;
        \$file=~/(.*)\\@\${runName}\\@fCounts\\.txt\\.summary/;
        my \$libname = \$1; 
        \$a[\$i]=\$libname;
        open IN, \$file;
        \$_=<IN>;
        while(<IN>){
            my @v=split; 
            \$b{\$v[0]}{\$i}=\$v[1];
        }
        close IN;
    }
    my \$outfile="\$runName"."_featureCounts.sum.tsv";
    open OUT, ">\$outfile";
    print OUT "criteria";
    for(my \$j=1;\$j<=\$i;\$j++) {
        print OUT "\t\$a[\$j]";
    }
    print OUT "\n";
    
    foreach my \$key (keys %b) {
        print OUT "\$key";
        for(my \$j=1;\$j<=\$i;\$j++){
            print OUT "\t\$b{\$key}{\$j}";
        }
        print OUT "\n";
    }
    close OUT;
}

"""
}

//* params.salmon_index =  ""  //* @input
//* params.genome_sizes =  ""  //* @input
//* params.gtf =  ""  //* @input
//* @style @multicolumn:{fragment_length,standard_deviation} @condition:{single_or_paired_end_reads="single", fragment_length,standard_deviation}, {single_or_paired_end_reads="pair"}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 20 
}
//* platform
//* platform
//* autofill


process Bam_Quantify_Module_STAR_salmon_bam_quant {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /salmon_${name}$/) "salmon_bam_count_star/$filename"}
input:
 val mate
 path gtf
 path genome
 tuple val(name), file(bam)
 val runSalmonBamCount

output:
 path "salmon_${name}"  ,emit:g276_9_outputDir00_g276_14 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/salmon:1.0" : "quay.io/viascientific/salmon:1.0" }"

when:
runSalmonBamCount == "yes"

script:
salmon_parameters = params.Bam_Quantify_Module_STAR_salmon_bam_quant.salmon_parameters
libType = params.Bam_Quantify_Module_STAR_salmon_bam_quant.libType
//. strandedness = meta.single_end ? 'U' : 'IU'
//     if (meta.strandedness == 'forward') {
//         strandedness = meta.single_end ? 'SF' : 'ISF'
//     } else if (meta.strandedness == 'reverse') {
//         strandedness = meta.single_end ? 'SR' : 'ISR'
"""
# filter_gtf_for_genes_in_genome.py --gtf ${gtf} --fasta ${genome} -o genome_filtered_genes.gtf
gffread -F -w transcripts_raw.fa -g ${genome} ${gtf}
cut -d ' ' -f1 transcripts_raw.fa > transcripts.fa
salmon quant -t transcripts.fa --threads $task.cpus --libType=$libType -a $bam  $salmon_parameters  -o salmon_${name} 2> ${name}_error.log



if [ -f salmon_${name}/quant.sf ]; then
  mv salmon_${name}/quant.sf  salmon_${name}/abundance_isoforms.tsv
fi


"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 24
}
//* platform
//* platform
//* autofill

process MultiQC {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /multiqc_report.html$/) "multiqc/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "multiqc_data/$filename"}
input:
 path "rsem/*"
 path "star/*"
 path "fastqc/*"
 path "rseqc_rsem/*"
 path "rseqc_star/*"
 path "rseqc_hisat/*"
 path "kallisto/*"
 path "rseqc_kallisto/*"
 path "after_adapter_removal/*"
 path "salmon/*"
 path "salmon_bam_count/*"

output:
 path "multiqc_report.html" ,optional:true  ,emit:g_177_outputHTML00 
 path "*" ,optional:true  ,emit:g_177_outputDir11 

disk 1000.GB 
container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/multiqc:1.25.2--pyhdfd78af_0" : "quay.io/viascientific/multiqc:1.25.2--pyhdfd78af_0" }"


script:
multiqc_parameters = params.MultiQC.multiqc_parameters
plots_flat_numseries = params.MultiQC.plots_flat_numseries

"""
multiqc ${multiqc_parameters}  -d -dd 2 --cl-config "plots_flat_numseries: ${plots_flat_numseries}" .

"""


}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_STAR_Salmon_transcript_to_gene_count {

input:
 path outDir
 path gtf

output:
 path newoutDir  ,emit:g276_14_outputDir00_g276_15 

script:
newoutDir = "genes_" + outDir
"""
#!/usr/bin/env perl
use strict;
use Getopt::Long;
use IO::File;
use Data::Dumper;

my \$gtf_file = "${gtf}";
my \$transcript_matrix_in = "${outDir}/abundance_isoforms.tsv";
my \$transcript_matrix_out = "${outDir}/abundance_genes.tsv";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
  } 
}


# print Dumper \\%all_genes;

#Parse the salmon input file, determine gene IDs for each transcript, and calculate sum TPM values
my %gene_exp;
my %gene_length;
my %samples;
my \$ki_fh = IO::File->new(\$transcript_matrix_in, 'r');
my \$header = '';
my \$h = 0;
while (my \$ki_line = \$ki_fh->getline) {
  \$h++;
  chomp(\$ki_line);
  my @ki_entry = split("\\t", \$ki_line);
  my \$s = 0;
  if (\$h == 1){
    \$header = \$ki_line;
    my \$first_col = shift @ki_entry;
    my \$second_col = shift @ki_entry;
    foreach my \$sample (@ki_entry){
      \$s++;
      \$samples{\$s}{name} = \$sample;
    }
    next;
  }
  my \$trans_id = shift @ki_entry;
  my \$length = shift @ki_entry;
  my \$gene_id;
  if (\$all_genes{\$trans_id}){
    \$gene_id = \$all_genes{\$trans_id};
  }elsif(\$trans_id =~ /ERCC/){
    \$gene_id = \$trans_id;
  }else{
    print "\\n\\nCould not identify gene id from trans id: \$trans_id\\n\\n";
  }

  \$s = 0;
  foreach my \$value (@ki_entry){
    \$s++;
    \$gene_exp{\$gene_id}{\$s} += \$value;
  }
  if (\$gene_length{\$gene_id}){
    \$gene_length{\$gene_id} = \$length if (\$length > \$gene_length{\$gene_id});
  }else{
    \$gene_length{\$gene_id} = \$length;
  }

}
\$ki_fh->close;

my \$ko_fh = IO::File->new(\$transcript_matrix_out, 'w');
unless (\$ko_fh) { die('Failed to open file: '. \$transcript_matrix_out); }

print \$ko_fh "\$header\\n";
foreach my \$gene_id (sort {\$a cmp \$b} keys %gene_exp){
  print \$ko_fh "\$gene_id\\t\$gene_length{\$gene_id}\\t";
  my @vals;
  foreach my \$s (sort {\$a <=> \$b} keys %samples){
     push(@vals, \$gene_exp{\$gene_id}{\$s});
  }
  my \$val_string = join("\\t", @vals);
  print \$ko_fh "\$val_string\\n";
}


\$ko_fh->close;
if (checkFile("${outDir}")){
	rename ("${outDir}", "${newoutDir}");
}

sub checkFile {
    my (\$file) = @_;
    print "\$file\\n";
    return 1 if ( -e \$file );
    return 0;
}

"""
}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_STAR_Salmon_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "salmon_bam_count_star_summary/$filename"}
input:
 path salmonOut
 path gtf

output:
 path "*.tsv"  ,emit:g276_15_outputFile00_g302_42 

disk 1000.GB 

script:
"""
#!/usr/bin/env perl
use Data::Dumper;
use strict;

### Parse gtf file
my \$gtf_file = "${gtf}";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
my %all_trans; # map transcript_id of genes
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
    if(!exists(\$all_trans{\$attribs{'gene_id'}->[0]})){
        \$all_trans{\$attribs{'gene_id'}->[0]} = \$attribs{'transcript_id'}->[0];
    } else {
    	if (index(\$all_trans{\$attribs{'gene_id'}->[0]}, \$attribs{'transcript_id'}->[0]) == -1) {
			\$all_trans{\$attribs{'gene_id'}->[0]} = \$all_trans{\$attribs{'gene_id'}->[0]} . "," .\$attribs{'transcript_id'}->[0];
		}
    	
    }
  } 
}


print Dumper \\%all_trans;



#### Create summary table

my %tf = (
        expected_count => 4,
        tpm => 3
    );

my \$indir = \$ENV{'PWD'};
my \$outdir = \$ENV{'PWD'};

my @gene_iso_ar = ("genes","isoforms");
my @tpm_fpkm_expectedCount_ar = ("expected_count", "tpm");
for(my \$l = 0; \$l <= \$#gene_iso_ar; \$l++) {
    my \$gene_iso = \$gene_iso_ar[\$l];
    for(my \$ll = 0; \$ll <= \$#tpm_fpkm_expectedCount_ar; \$ll++) {
        my \$tpm_fpkm_expectedCount = \$tpm_fpkm_expectedCount_ar[\$ll];

        opendir D, \$indir or die "Could not open \$indir\\n";
        my @alndirs = sort { \$a cmp \$b } grep /^genes_salmon_/, readdir(D);
        closedir D;
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        foreach my \$d (@alndirs){ 
            my \$dir = "\${indir}/\$d";
            print \$d."\\n";
            my \$libname=\$d;
            \$libname=~s/genes_salmon_//;
            \$i++;
            \$a[\$i]=\$libname;
            open IN,"\${dir}/abundance_\${gene_iso}.tsv";
            \$_=<IN>;
            while(<IN>)
            {
                my @v=split; 
                # \$v[0] -> transcript_id
                # \$all_genes{\$v[0]} -> \$gene_id
                if (\$gene_iso eq "isoforms"){
                	\$c{\$v[0]}=\$all_genes{\$v[0]};
                } elsif (\$gene_iso eq "genes"){
                	\$c{\$v[0]}=\$all_trans{\$v[0]};
                } 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$tpm_fpkm_expectedCount}];
                 
            }
            close IN;
        }
        my \$outfile="\${indir}/"."\$gene_iso"."_expression_"."\$tpm_fpkm_expectedCount".".tsv";
        open OUT, ">\$outfile";
        if (\$gene_iso ne "isoforms") {
            print OUT "gene\\ttranscript";
        } else {
            print OUT "transcript\\tgene";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\\t\$a[\$j]";
        }
        print OUT "\\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\\t\$b{\$key}{\$j}";
            }
            print OUT "\\n";
        }
        close OUT;
    }
}

"""
}

//* @style @array:{run_name,run_parameters} @multicolumn:{run_name,run_parameters}

process Bam_Quantify_Module_HISAT2_featureCounts_Prep {

input:
 val run_featureCounts

output:
 val run_params  ,emit:g280_0_run_parameters02_g280_1 

when:
run_featureCounts == "yes"

script:
run_name = params.Bam_Quantify_Module_HISAT2_featureCounts_Prep.run_name
run_parameters = params.Bam_Quantify_Module_HISAT2_featureCounts_Prep.run_parameters
sense_antisense = params.Bam_Quantify_Module_HISAT2_featureCounts_Prep.sense_antisense

//define run_name and run_parameters in map item and push into run_params array
run_params = []
for (i = 0; i < run_parameters.size(); i++) {
   map = [:]
   map["run_name"] = run_name[i].replaceAll(" ","_").replaceAll(",","_").replaceAll(";","_").replaceAll("'","_").replaceAll('"',"_")
   map["run_parameters"] = run_parameters[i]
   run_params[i] = map
}
templateRunParams = run_parameters[0] ? run_parameters[0] : "-g gene_id -s 0 -Q 20 -T 2 -B -d 50 -D 1000 -C --fracOverlap 0 --minOverlap 1"
if (sense_antisense == "Yes"){
   map = [:]
   map["run_name"] = "gene_id_forward_expression"
   map["run_parameters"] = templateRunParams.replaceAll("transcript_id","gene_id").replaceAll("-s 0","-s 1").replaceAll("-s 2","-s 1")
   run_params.push(map)
   map = [:]
   map["run_name"] = "gene_id_reverse_expression"
   map["run_parameters"] = templateRunParams.replaceAll("transcript_id","gene_id").replaceAll("-s 0","-s 2").replaceAll("-s 1","-s 2")
   run_params.push(map)
   map = [:]
   map["run_name"] = "transcript_id_forward_expression"
   map["run_parameters"] = templateRunParams.replaceAll("gene_id","transcript_id").replaceAll("-s 0","-s 1").replaceAll("-s 2","-s 1")
   run_params.push(map)
   map = [:]
   map["run_name"] = "transcript_id_reverse_expression"
   map["run_parameters"] = templateRunParams.replaceAll("gene_id","transcript_id").replaceAll("-s 0","-s 2").replaceAll("-s 1","-s 2")
   run_params.push(map)
}
"""
"""

}

//* params.gtf =  ""  //* @input


process Bam_Quantify_Module_HISAT2_featureCounts {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "featureCounts_after_hisat2/$filename"}
input:
 tuple val(name), file(bam)
 val paired
 each run_params
 path gtf
 path saf

output:
 path "*"  ,emit:g280_1_outputFileTSV00_g280_2 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/subread:1.6.4--h84994c4_1" : "quay.io/viascientific/subread:1.6.4--h84994c4_1" }"

script:
pairText = ""
if (paired == "pair"){
    pairText = "-p"
}

run_name = run_params["run_name"] 
run_parameters = run_params["run_parameters"] 
// The default annotation file is the GTF file. However, if a SAF file is provided, it will be used as the annotation file instead.
annotationText = saf.name.startsWith('NO_FILE') ? "-a ${gtf} -F GTF" : "-a ${saf} -F SAF"


"""
featureCounts ${pairText} ${run_parameters} ${annotationText} -o ${name}@${run_name}@fCounts.txt ${bam}
## remove first line
sed -i '1d' ${name}@${run_name}@fCounts.txt

"""
}

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_HISAT2_featureCounts_summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_featureCounts.tsv$/) "featureCounts_after_hisat2_summary/$filename"}
publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*_featureCounts.sum.tsv$/) "featureCounts_after_hisat2_details/$filename"}
input:
 path featureCountsOut

output:
 path "*_featureCounts.tsv"  ,emit:g280_2_outputFile00_g306_42 
 path "*_featureCounts.sum.tsv"  ,emit:g280_2_outFileTSV11 

script:
"""
#!/usr/bin/env perl

# Step 1: Merge count files
my %tf = ( expected_count => 6 );
my @run_name=();
chomp(my \$contents = `ls *@fCounts.txt`);
my @files = split(/[\\n]+/, \$contents);
foreach my \$file (@files){
    \$file=~/(.*)\\@(.*)\\@fCounts\\.txt/;
    my \$runname = \$2;
    push(@run_name, \$runname) unless grep{\$_ eq \$runname} @run_name;
}


my @expectedCount_ar = ("expected_count");
for(\$l = 0; \$l <= \$#run_name; \$l++) {
    my \$runName = \$run_name[\$l];
    for(\$ll = 0; \$ll <= \$#expectedCount_ar; \$ll++) {
        my \$expectedCount = \$expectedCount_ar[\$ll];
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        chomp(my \$contents = `ls *\\@\${runName}\\@fCounts.txt`);
        my @files = split(/[\\n]+/, \$contents);
        foreach my \$file (@files){
        \$i++;
        \$file=~/(.*)\\@\${runName}\\@fCounts\\.txt/;
        my \$libname = \$1; 
        \$a[\$i]=\$libname;
        open IN, \$file;
            \$_=<IN>;
            while(<IN>){
                my @v=split; 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$expectedCount}];
                \$c{\$v[0]}=\$v[5]; #length column
            }
            close IN;
        }
        my \$outfile="\$runName"."_featureCounts.tsv";
        open OUT, ">\$outfile";
        if (\$runName eq "transcript_id") {
            print OUT "transcript\tlength";
        } else {
            print OUT "gene\tlength";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\t\$a[\$j]";
        }
        print OUT "\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\t\$b{\$key}{\$j}";
            }
            print OUT "\n";
        }
        close OUT;
         
    }
}


	

# Step 2: Merge summary files
for(\$l = 0; \$l <= \$#run_name; \$l++) {
    my \$runName = \$run_name[\$l];
    my @a=();
    my %b=();
    my \$i=0;
    chomp(my \$contents = `ls *\\@\${runName}\\@fCounts.txt.summary`);
    my @files = split(/[\\n]+/, \$contents);
    foreach my \$file (@files){
        \$i++;
        \$file=~/(.*)\\@\${runName}\\@fCounts\\.txt\\.summary/;
        my \$libname = \$1; 
        \$a[\$i]=\$libname;
        open IN, \$file;
        \$_=<IN>;
        while(<IN>){
            my @v=split; 
            \$b{\$v[0]}{\$i}=\$v[1];
        }
        close IN;
    }
    my \$outfile="\$runName"."_featureCounts.sum.tsv";
    open OUT, ">\$outfile";
    print OUT "criteria";
    for(my \$j=1;\$j<=\$i;\$j++) {
        print OUT "\t\$a[\$j]";
    }
    print OUT "\n";
    
    foreach my \$key (keys %b) {
        print OUT "\$key";
        for(my \$j=1;\$j<=\$i;\$j++){
            print OUT "\t\$b{\$key}{\$j}";
        }
        print OUT "\n";
    }
    close OUT;
}

"""
}

//* params.salmon_index =  ""  //* @input
//* params.genome_sizes =  ""  //* @input
//* params.gtf =  ""  //* @input
//* @style @multicolumn:{fragment_length,standard_deviation} @condition:{single_or_paired_end_reads="single", fragment_length,standard_deviation}, {single_or_paired_end_reads="pair"}


//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 20 
}
//* platform
//* platform
//* autofill


process Bam_Quantify_Module_HISAT2_salmon_bam_quant {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /salmon_${name}$/) "salmon_bam_count_hisat2/$filename"}
input:
 val mate
 path gtf
 path genome

output:
 path "salmon_${name}"  ,emit:g280_9_outputDir00_g280_14 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/salmon:1.0" : "quay.io/viascientific/salmon:1.0" }"

when:
runSalmonBamCount == "yes"

script:
salmon_parameters = params.Bam_Quantify_Module_HISAT2_salmon_bam_quant.salmon_parameters
libType = params.Bam_Quantify_Module_HISAT2_salmon_bam_quant.libType
//. strandedness = meta.single_end ? 'U' : 'IU'
//     if (meta.strandedness == 'forward') {
//         strandedness = meta.single_end ? 'SF' : 'ISF'
//     } else if (meta.strandedness == 'reverse') {
//         strandedness = meta.single_end ? 'SR' : 'ISR'
"""
# filter_gtf_for_genes_in_genome.py --gtf ${gtf} --fasta ${genome} -o genome_filtered_genes.gtf
gffread -F -w transcripts_raw.fa -g ${genome} ${gtf}
cut -d ' ' -f1 transcripts_raw.fa > transcripts.fa
salmon quant -t transcripts.fa --threads $task.cpus --libType=$libType -a $bam  $salmon_parameters  -o salmon_${name} 2> ${name}_error.log



if [ -f salmon_${name}/quant.sf ]; then
  mv salmon_${name}/quant.sf  salmon_${name}/abundance_isoforms.tsv
fi


"""

}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_HISAT2_Salmon_transcript_to_gene_count {

input:
 path outDir
 path gtf

output:
 path newoutDir  ,emit:g280_14_outputDir00_g280_15 

script:
newoutDir = "genes_" + outDir
"""
#!/usr/bin/env perl
use strict;
use Getopt::Long;
use IO::File;
use Data::Dumper;

my \$gtf_file = "${gtf}";
my \$transcript_matrix_in = "${outDir}/abundance_isoforms.tsv";
my \$transcript_matrix_out = "${outDir}/abundance_genes.tsv";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
  } 
}


# print Dumper \\%all_genes;

#Parse the salmon input file, determine gene IDs for each transcript, and calculate sum TPM values
my %gene_exp;
my %gene_length;
my %samples;
my \$ki_fh = IO::File->new(\$transcript_matrix_in, 'r');
my \$header = '';
my \$h = 0;
while (my \$ki_line = \$ki_fh->getline) {
  \$h++;
  chomp(\$ki_line);
  my @ki_entry = split("\\t", \$ki_line);
  my \$s = 0;
  if (\$h == 1){
    \$header = \$ki_line;
    my \$first_col = shift @ki_entry;
    my \$second_col = shift @ki_entry;
    foreach my \$sample (@ki_entry){
      \$s++;
      \$samples{\$s}{name} = \$sample;
    }
    next;
  }
  my \$trans_id = shift @ki_entry;
  my \$length = shift @ki_entry;
  my \$gene_id;
  if (\$all_genes{\$trans_id}){
    \$gene_id = \$all_genes{\$trans_id};
  }elsif(\$trans_id =~ /ERCC/){
    \$gene_id = \$trans_id;
  }else{
    print "\\n\\nCould not identify gene id from trans id: \$trans_id\\n\\n";
  }

  \$s = 0;
  foreach my \$value (@ki_entry){
    \$s++;
    \$gene_exp{\$gene_id}{\$s} += \$value;
  }
  if (\$gene_length{\$gene_id}){
    \$gene_length{\$gene_id} = \$length if (\$length > \$gene_length{\$gene_id});
  }else{
    \$gene_length{\$gene_id} = \$length;
  }

}
\$ki_fh->close;

my \$ko_fh = IO::File->new(\$transcript_matrix_out, 'w');
unless (\$ko_fh) { die('Failed to open file: '. \$transcript_matrix_out); }

print \$ko_fh "\$header\\n";
foreach my \$gene_id (sort {\$a cmp \$b} keys %gene_exp){
  print \$ko_fh "\$gene_id\\t\$gene_length{\$gene_id}\\t";
  my @vals;
  foreach my \$s (sort {\$a <=> \$b} keys %samples){
     push(@vals, \$gene_exp{\$gene_id}{\$s});
  }
  my \$val_string = join("\\t", @vals);
  print \$ko_fh "\$val_string\\n";
}


\$ko_fh->close;
if (checkFile("${outDir}")){
	rename ("${outDir}", "${newoutDir}");
}

sub checkFile {
    my (\$file) = @_;
    print "\$file\\n";
    return 1 if ( -e \$file );
    return 0;
}

"""
}

//* params.gtf =  ""  //* @input

//* autofill
//* platform
//* platform
//* autofill

process Bam_Quantify_Module_HISAT2_Salmon_Summary {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*.tsv$/) "salmon_bam_count_hisat2_summary/$filename"}
input:
 path salmonOut
 path gtf

output:
 path "*.tsv"  ,emit:g280_15_outputFile00 

disk 1000.GB 

script:
"""
#!/usr/bin/env perl
use Data::Dumper;
use strict;

### Parse gtf file
my \$gtf_file = "${gtf}";
open(IN, "<\$gtf_file") or die "Can't open \$gtf_file.\\n";
my %all_genes; # save gene_id of transcript_id
my %all_trans; # map transcript_id of genes
while(<IN>){
  next if(/^##/); #ignore header
  chomp;
  my %attribs = ();
  my (\$chr, \$source, \$type, \$start, \$end, \$score,
    \$strand, \$phase, \$attributes) = split("\\t");
  my @add_attributes = split(";", \$attributes);
  # store ids and additional information in second hash
  foreach my \$attr ( @add_attributes ) {
     next unless \$attr =~ /^\\s*(.+)\\s(.+)\$/;
     my \$c_type  = \$1;
     my \$c_value = \$2;
     \$c_value =~ s/\\"//g;
     if(\$c_type  && \$c_value){
       if(!exists(\$attribs{\$c_type})){
         \$attribs{\$c_type} = [];
       }
       push(@{ \$attribs{\$c_type} }, \$c_value);
     }
  }
  #work with the information from the two hashes...
  if(exists(\$attribs{'transcript_id'}->[0]) && exists(\$attribs{'gene_id'}->[0])){
    if(!exists(\$all_genes{\$attribs{'transcript_id'}->[0]})){
        \$all_genes{\$attribs{'transcript_id'}->[0]} = \$attribs{'gene_id'}->[0];
    }
    if(!exists(\$all_trans{\$attribs{'gene_id'}->[0]})){
        \$all_trans{\$attribs{'gene_id'}->[0]} = \$attribs{'transcript_id'}->[0];
    } else {
    	if (index(\$all_trans{\$attribs{'gene_id'}->[0]}, \$attribs{'transcript_id'}->[0]) == -1) {
			\$all_trans{\$attribs{'gene_id'}->[0]} = \$all_trans{\$attribs{'gene_id'}->[0]} . "," .\$attribs{'transcript_id'}->[0];
		}
    	
    }
  } 
}


print Dumper \\%all_trans;



#### Create summary table

my %tf = (
        expected_count => 4,
        tpm => 3
    );

my \$indir = \$ENV{'PWD'};
my \$outdir = \$ENV{'PWD'};

my @gene_iso_ar = ("genes","isoforms");
my @tpm_fpkm_expectedCount_ar = ("expected_count", "tpm");
for(my \$l = 0; \$l <= \$#gene_iso_ar; \$l++) {
    my \$gene_iso = \$gene_iso_ar[\$l];
    for(my \$ll = 0; \$ll <= \$#tpm_fpkm_expectedCount_ar; \$ll++) {
        my \$tpm_fpkm_expectedCount = \$tpm_fpkm_expectedCount_ar[\$ll];

        opendir D, \$indir or die "Could not open \$indir\\n";
        my @alndirs = sort { \$a cmp \$b } grep /^genes_salmon_/, readdir(D);
        closedir D;
    
        my @a=();
        my %b=();
        my %c=();
        my \$i=0;
        foreach my \$d (@alndirs){ 
            my \$dir = "\${indir}/\$d";
            print \$d."\\n";
            my \$libname=\$d;
            \$libname=~s/genes_salmon_//;
            \$i++;
            \$a[\$i]=\$libname;
            open IN,"\${dir}/abundance_\${gene_iso}.tsv";
            \$_=<IN>;
            while(<IN>)
            {
                my @v=split; 
                # \$v[0] -> transcript_id
                # \$all_genes{\$v[0]} -> \$gene_id
                if (\$gene_iso eq "isoforms"){
                	\$c{\$v[0]}=\$all_genes{\$v[0]};
                } elsif (\$gene_iso eq "genes"){
                	\$c{\$v[0]}=\$all_trans{\$v[0]};
                } 
                \$b{\$v[0]}{\$i}=\$v[\$tf{\$tpm_fpkm_expectedCount}];
                 
            }
            close IN;
        }
        my \$outfile="\${indir}/"."\$gene_iso"."_expression_"."\$tpm_fpkm_expectedCount".".tsv";
        open OUT, ">\$outfile";
        if (\$gene_iso ne "isoforms") {
            print OUT "gene\\ttranscript";
        } else {
            print OUT "transcript\\tgene";
        }
    
        for(my \$j=1;\$j<=\$i;\$j++) {
            print OUT "\\t\$a[\$j]";
        }
        print OUT "\\n";
    
        foreach my \$key (keys %b) {
            print OUT "\$key\\t\$c{\$key}";
            for(my \$j=1;\$j<=\$i;\$j++){
                print OUT "\\t\$b{\$key}{\$j}";
            }
            print OUT "\\n";
        }
        close OUT;
    }
}

"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g292_24_outputFile00_g292_37 
 val "_des"  ,emit:g292_24_postfix10_g292_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g292_24_outputFile21_g292_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_RSEM_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_RSEM_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_RSEM_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_RSEM_Prepare_DESeq2.include_pca

filter_type = params.DE_module_RSEM_Prepare_DESeq2.filter_type
min_count = params.DE_module_RSEM_Prepare_DESeq2.min_count
min_samples = params.DE_module_RSEM_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_RSEM_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_RSEM_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_RSEM_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_RSEM_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_RSEM_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_RSEM_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_RSEM_Prepare_DESeq2.transformation
pca_color = params.DE_module_RSEM_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_RSEM_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_RSEM_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_RSEM_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_RSEM_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_RSEM_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_RSEM_Prepare_DESeq2.input_mode
design = params.DE_module_RSEM_Prepare_DESeq2.design
fitType = params.DE_module_RSEM_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_RSEM_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_RSEM_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_RSEM_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_RSEM_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_RSEM_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_RSEM_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_RSEM_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_RSEM_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_RSEM_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_RSEM_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_RSEM_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_RSEM_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_RSEM_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_RSEM_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_RSEM_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_RSEM_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_RSEM_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g292_33_outputFile01_g292_37 
 path "GSEA"  ,emit:g292_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_RSEM_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_RSEM_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_RSEM_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_RSEM_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_RSEM_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_RSEM_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_RSEM_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_RSEM_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_RSEM_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_RSEM_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_RSEM_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_RSEM/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g292_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g292_42_outputFile00_g292_39 
 val "_lv"  ,emit:g292_42_postfix10_g292_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g292_42_outputFile21_g292_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_RSEM_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_RSEM_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_RSEM_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_RSEM_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_RSEM_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_RSEM_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_RSEM_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_RSEM_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_RSEM_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_RSEM_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_RSEM_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_RSEM_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_RSEM_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_RSEM_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_RSEM_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_RSEM_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_RSEM_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_RSEM_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_RSEM_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_RSEM_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_RSEM_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_RSEM_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_RSEM_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_RSEM_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_RSEM_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_RSEM_Prepare_LimmaVoom.doWeighting
p = params.DE_module_RSEM_Prepare_LimmaVoom.p
include_volcano = params.DE_module_RSEM_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_RSEM_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_RSEM_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_RSEM_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_RSEM_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_RSEM_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_RSEM_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_RSEM_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_RSEM_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_RSEM_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_RSEM_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_RSEM_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_RSEM_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_RSEM_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g292_41_outputFile01_g292_39 
 path "GSEA"  ,emit:g292_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_RSEM_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_RSEM_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_RSEM/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g292_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g302_24_outputFile00_g302_37 
 val "_des"  ,emit:g302_24_postfix10_g302_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g302_24_outputFile21_g302_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_STAR_Salmon_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_pca

filter_type = params.DE_module_STAR_Salmon_Prepare_DESeq2.filter_type
min_count = params.DE_module_STAR_Salmon_Prepare_DESeq2.min_count
min_samples = params.DE_module_STAR_Salmon_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_STAR_Salmon_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_STAR_Salmon_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_STAR_Salmon_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_STAR_Salmon_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_STAR_Salmon_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_STAR_Salmon_Prepare_DESeq2.transformation
pca_color = params.DE_module_STAR_Salmon_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_STAR_Salmon_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_STAR_Salmon_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_STAR_Salmon_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_STAR_Salmon_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_STAR_Salmon_Prepare_DESeq2.input_mode
design = params.DE_module_STAR_Salmon_Prepare_DESeq2.design
fitType = params.DE_module_STAR_Salmon_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_STAR_Salmon_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_STAR_Salmon_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_STAR_Salmon_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_STAR_Salmon_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_STAR_Salmon_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_STAR_Salmon_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_STAR_Salmon_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_STAR_Salmon_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_STAR_Salmon_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_STAR_Salmon_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_STAR_Salmon_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g302_33_outputFile01_g302_37 
 path "GSEA"  ,emit:g302_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_STAR_Salmon/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g302_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g302_42_outputFile00_g302_39 
 val "_lv"  ,emit:g302_42_postfix10_g302_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g302_42_outputFile21_g302_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.doWeighting
p = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.p
include_volcano = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_STAR_Salmon_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g302_41_outputFile01_g302_39 
 path "GSEA"  ,emit:g302_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_Salmon_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_STAR_Salmon/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g302_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g303_24_outputFile00_g303_37 
 val "_des"  ,emit:g303_24_postfix10_g303_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g303_24_outputFile21_g303_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_Kallisto_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_Kallisto_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_Kallisto_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_Kallisto_Prepare_DESeq2.include_pca

filter_type = params.DE_module_Kallisto_Prepare_DESeq2.filter_type
min_count = params.DE_module_Kallisto_Prepare_DESeq2.min_count
min_samples = params.DE_module_Kallisto_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_Kallisto_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_Kallisto_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_Kallisto_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_Kallisto_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_Kallisto_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_Kallisto_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_Kallisto_Prepare_DESeq2.transformation
pca_color = params.DE_module_Kallisto_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_Kallisto_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_Kallisto_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_Kallisto_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_Kallisto_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_Kallisto_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_Kallisto_Prepare_DESeq2.input_mode
design = params.DE_module_Kallisto_Prepare_DESeq2.design
fitType = params.DE_module_Kallisto_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_Kallisto_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_Kallisto_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_Kallisto_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_Kallisto_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_Kallisto_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_Kallisto_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_Kallisto_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_Kallisto_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_Kallisto_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_Kallisto_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_Kallisto_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_Kallisto_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_Kallisto_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_Kallisto_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_Kallisto_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_Kallisto_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_Kallisto_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g303_33_outputFile01_g303_37 
 path "GSEA"  ,emit:g303_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_Kallisto_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_Kallisto/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g303_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g303_42_outputFile00_g303_39 
 val "_lv"  ,emit:g303_42_postfix10_g303_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g303_42_outputFile21_g303_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_Kallisto_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_Kallisto_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_Kallisto_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_Kallisto_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_Kallisto_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_Kallisto_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_Kallisto_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_Kallisto_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_Kallisto_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_Kallisto_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_Kallisto_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_Kallisto_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_Kallisto_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_Kallisto_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_Kallisto_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_Kallisto_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_Kallisto_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_Kallisto_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_Kallisto_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_Kallisto_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_Kallisto_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_Kallisto_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_Kallisto_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_Kallisto_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_Kallisto_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_Kallisto_Prepare_LimmaVoom.doWeighting
p = params.DE_module_Kallisto_Prepare_LimmaVoom.p
include_volcano = params.DE_module_Kallisto_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_Kallisto_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_Kallisto_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_Kallisto_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_Kallisto_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_Kallisto_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_Kallisto_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_Kallisto_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_Kallisto_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_Kallisto_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_Kallisto_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_Kallisto_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_Kallisto_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_Kallisto_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g303_41_outputFile01_g303_39 
 path "GSEA"  ,emit:g303_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_Kallisto_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_Kallisto_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_Kallisto/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g303_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g304_24_outputFile00_g304_37 
 val "_des"  ,emit:g304_24_postfix10_g304_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g304_24_outputFile21_g304_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_Salmon_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_Salmon_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_Salmon_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_Salmon_Prepare_DESeq2.include_pca

filter_type = params.DE_module_Salmon_Prepare_DESeq2.filter_type
min_count = params.DE_module_Salmon_Prepare_DESeq2.min_count
min_samples = params.DE_module_Salmon_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_Salmon_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_Salmon_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_Salmon_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_Salmon_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_Salmon_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_Salmon_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_Salmon_Prepare_DESeq2.transformation
pca_color = params.DE_module_Salmon_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_Salmon_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_Salmon_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_Salmon_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_Salmon_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_Salmon_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_Salmon_Prepare_DESeq2.input_mode
design = params.DE_module_Salmon_Prepare_DESeq2.design
fitType = params.DE_module_Salmon_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_Salmon_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_Salmon_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_Salmon_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_Salmon_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_Salmon_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_Salmon_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_Salmon_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_Salmon_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_Salmon_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_Salmon_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_Salmon_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_Salmon_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_Salmon_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_Salmon_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_Salmon_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_Salmon_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_Salmon_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g304_33_outputFile01_g304_37 
 path "GSEA"  ,emit:g304_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_Salmon_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_Salmon_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_Salmon_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_Salmon_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_Salmon_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_Salmon_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_Salmon_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_Salmon_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_Salmon_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_Salmon_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_Salmon_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_Salmon/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g304_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g304_42_outputFile00_g304_39 
 val "_lv"  ,emit:g304_42_postfix10_g304_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g304_42_outputFile21_g304_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_Salmon_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_Salmon_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_Salmon_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_Salmon_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_Salmon_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_Salmon_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_Salmon_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_Salmon_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_Salmon_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_Salmon_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_Salmon_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_Salmon_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_Salmon_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_Salmon_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_Salmon_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_Salmon_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_Salmon_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_Salmon_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_Salmon_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_Salmon_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_Salmon_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_Salmon_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_Salmon_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_Salmon_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_Salmon_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_Salmon_Prepare_LimmaVoom.doWeighting
p = params.DE_module_Salmon_Prepare_LimmaVoom.p
include_volcano = params.DE_module_Salmon_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_Salmon_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_Salmon_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_Salmon_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_Salmon_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_Salmon_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_Salmon_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_Salmon_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_Salmon_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_Salmon_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_Salmon_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_Salmon_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_Salmon_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_Salmon_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g304_41_outputFile01_g304_39 
 path "GSEA"  ,emit:g304_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_Salmon_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_Salmon_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_Salmon/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g304_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g305_24_outputFile00_g305_37 
 val "_des"  ,emit:g305_24_postfix10_g305_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g305_24_outputFile21_g305_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_STAR_featurecounts_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_pca

filter_type = params.DE_module_STAR_featurecounts_Prepare_DESeq2.filter_type
min_count = params.DE_module_STAR_featurecounts_Prepare_DESeq2.min_count
min_samples = params.DE_module_STAR_featurecounts_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_STAR_featurecounts_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_STAR_featurecounts_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_STAR_featurecounts_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_STAR_featurecounts_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_STAR_featurecounts_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_STAR_featurecounts_Prepare_DESeq2.transformation
pca_color = params.DE_module_STAR_featurecounts_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_STAR_featurecounts_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_STAR_featurecounts_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_STAR_featurecounts_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_STAR_featurecounts_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_STAR_featurecounts_Prepare_DESeq2.input_mode
design = params.DE_module_STAR_featurecounts_Prepare_DESeq2.design
fitType = params.DE_module_STAR_featurecounts_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_STAR_featurecounts_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_STAR_featurecounts_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_STAR_featurecounts_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_STAR_featurecounts_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_STAR_featurecounts_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_STAR_featurecounts_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_STAR_featurecounts_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_STAR_featurecounts_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_STAR_featurecounts_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_STAR_featurecounts_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_STAR_featurecounts_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g305_33_outputFile01_g305_37 
 path "GSEA"  ,emit:g305_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_STAR_featurecounts/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g305_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g305_42_outputFile00_g305_39 
 val "_lv"  ,emit:g305_42_postfix10_g305_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g305_42_outputFile21_g305_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.doWeighting
p = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.p
include_volcano = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_STAR_featurecounts_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g305_41_outputFile01_g305_39 
 path "GSEA"  ,emit:g305_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_STAR_featurecounts_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_STAR_featurecounts/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g305_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_Prepare_DESeq2 {

input:
 path counts
 path groups_file
 path compare_file
 val run_DESeq2

output:
 path "DE_reports"  ,emit:g306_24_outputFile00_g306_37 
 val "_des"  ,emit:g306_24_postfix10_g306_33 
 path "DE_reports/outputs/*_all_deseq2_results.tsv"  ,emit:g306_24_outputFile21_g306_33 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"
stageOutMode 'copy'

when:
run_DESeq2 == 'yes'

script:

feature_type = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_distribution
include_all2all = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_all2all
include_pca = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_pca

filter_type = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.filter_type
min_count = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.min_count
min_samples = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.min_samples
min_counts_per_sample = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.min_counts_per_sample
excluded_events = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.excluded_events

include_batch_correction = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_batch_correction
batch_correction_column = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.batch_correction_column
batch_correction_group_column = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.batch_normalization_algorithm

transformation = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.transformation
pca_color = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.pca_color
pca_shape = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.pca_shape
pca_fill = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.pca_fill
pca_transparency = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.pca_transparency
pca_label = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.pca_label

include_deseq2 = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_deseq2
input_mode = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.input_mode
design = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.design
fitType = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.fitType
use_batch_corrected_in_DE = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.use_batch_corrected_in_DE
apply_shrinkage = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.apply_shrinkage
shrinkage_type = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.shrinkage_type
include_volcano = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_volcano
include_ma = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_ma
include_heatmap = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_heatmap

padj_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.fc_significance_cutoff
padj_floor = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.padj_floor
fc_ceiling = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.fc_ceiling

convert_names = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.convert_names
count_file_names = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.count_file_names
converted_name = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.converted_name
num_labeled = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.num_labeled
highlighted_genes = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.highlighted_genes
include_volcano_highlighted = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_volcano_highlighted
include_ma_highlighted = params.DE_module_HISAT2_featurecounts_Prepare_DESeq2.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm, use_batch_corrected_in_DE},{include_batch_correction="false"},{include_deseq2="true", design, fitType, apply_shrinkage, shrinkage_type, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_deseq2="false"},{apply_shrinkage="true", shrinkage_type},{apply_shrinkage="false"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples, min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{design, fitType, use_batch_corrected_in_DE, apply_shrinkage, shrinkage_type},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_deseq2 = include_deseq2 == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
apply_shrinkage = apply_shrinkage == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir reports
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_DESeq2.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-DESeq2 ${include_deseq2} --input-mode ${input_mode} --design '${design}' --fitType ${fitType} --use-batch-correction-in-DE ${use_batch_corrected_in_DE} --apply-shrinkage ${apply_shrinkage} --shrinkage-type ${shrinkage_type} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --converted-names ${converted_name} --org-db ${orgDB} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${task.cpus}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2 {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g306_33_outputFile01_g306_37 
 path "GSEA"  ,emit:g306_33_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.event_column
fold_change_column = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.local_species
H = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.H
C1 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C1
C2 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C2
C2_CGP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C2_CGP
C2_CP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C2_CP
C3_MIR = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C3_MIR
C3_TFT = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C3_TFT
C4 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C4
C4_CGN = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C4_CGN
C4_CM = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C4_CM
C5 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5
C5_GO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5_GO
C5_GO_BP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5_GO_BP
C5_GO_CC = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5_GO_CC
C5_GO_MF = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5_GO_MF
C5_HPO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C5_HPO
C6 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C6
C7 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C7
C8 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.C8
MH = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.MH
M1 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M1
M2 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M2
M2_CGP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M2_CGP
M2_CP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M2_CP
M3_GTRD = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M3_GTRD
M3_miRDB = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M3_miRDB
M5 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5
M5_GO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5_GO
M5_GO_BP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5_GO_BP
M5_GO_CC = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5_GO_CC
M5_GO_MF = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5_GO_MF
M5_MPT = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M5_MPT
M8 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.M8

minSize = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.minSize
maxSize = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.maxSize

nes_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.padj_significance_cutoff

seed = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_DESeq2_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "DESeq2_HISAT2_featurecounts/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g306_37_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_Prepare_LimmaVoom {

input:
 path counts
 path groups_file
 path compare_file
 val run_limmaVoom

output:
 path "DE_reports"  ,emit:g306_42_outputFile00_g306_39 
 val "_lv"  ,emit:g306_42_postfix10_g306_41 
 path "DE_reports/outputs/*_all_limmaVoom_results.tsv"  ,emit:g306_42_outputFile21_g306_41 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:4.0" : "quay.io/viascientific/de_module:4.0" }"

when:
run_limmaVoom == 'yes'

script:

feature_type = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.feature_type

countsFile = ""
listOfFiles = counts.toString().split(" ")
if (listOfFiles.size() > 1){
	countsFile = listOfFiles[0]
	for(item in listOfFiles){
    	if (feature_type.equals('gene') && item.startsWith("gene") && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;
    	} else if (feature_type.equals('transcript') && (item.startsWith("isoforms") || item.startsWith("transcript")) && item.toLowerCase().indexOf("tpm") < 0) {
    		countsFile = item
    		break;	
    	}
	}
} else {
	countsFile = counts
}

if (params.genome_build.startsWith("mousetest_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("human_")) {
	orgDB = 'org.Hs.eg.db'
} else if (params.genome_build.startsWith("mouse_")) {
	orgDB = 'org.Mm.eg.db'
} else if (params.genome_build.startsWith("rat_")) {
	orgDB = 'org.Rn.eg.db'
} else if (params.genome_build.startsWith("zebrafish_")) {
	orgDB = 'org.Dr.eg.db'
} else if (params.genome_build.startsWith("c_elegans_")) {
	orgDB = 'org.Ce.eg.db'
} else if (params.genome_build.startsWith("d_melanogaster_")) {
	orgDB = 'org.Dm.eg.db'
} else if (params.genome_build.startsWith("s_cerevisiae_")) {
	orgDB = 'org.Sc.sgd.db'
} else if (params.genome_build.startsWith("s_pombe_")) {
	orgDB = 'NA'
} else if (params.genome_build.startsWith("e_coli_")) {
	orgDB = 'org.EcK12.eg.db'
} else if (params.genome_build.startsWith("dog_")) {
	orgDB = 'org.Cf.eg.db'
} else if (params.genome_build == "custom"){
	orgDB = 'NA'
} else {
	orgDB = 'NA'
}

include_distribution = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_distribution
include_all2all = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_all2all
include_pca = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_pca

filter_type = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.filter_type
min_count = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.min_count
min_samples = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.min_samples
min_counts_per_sample = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.min_counts_per_sample
excluded_events = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.excluded_events

include_batch_correction = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_batch_correction
batch_correction_column = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.batch_correction_column
batch_correction_group_column = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.batch_correction_group_column
batch_normalization_algorithm = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.batch_normalization_algorithm

transformation = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.transformation
pca_color = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.pca_color
pca_shape = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.pca_shape
pca_fill = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.pca_fill
pca_transparency = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.pca_transparency
pca_label = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.pca_label

include_limma = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_limma
use_batch_corrected_in_DE = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.use_batch_corrected_in_DE
normalization_method = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.normalization_method
logratioTrim = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.logratioTrim
sumTrim = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.sumTrim
Acutoff = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.Acutoff
doWeighting = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.doWeighting
p = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.p
include_volcano = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_volcano
include_ma = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_ma
include_heatmap = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_heatmap

padj_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.padj_significance_cutoff
fc_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.fc_significance_cutoff
padj_floor = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.padj_floor
fc_ceiling = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.fc_ceiling

convert_names = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.convert_names
count_file_names = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.count_file_names
converted_name = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.converted_name
num_labeled = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.num_labeled
highlighted_genes = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.highlighted_genes
include_volcano_highlighted = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_volcano_highlighted
include_ma_highlighted = params.DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.include_ma_highlighted

//* @style @condition:{convert_names="true", count_file_names, converted_name},{convert_names="false"},{include_batch_correction="true", batch_correction_column, batch_correction_group_column, batch_normalization_algorithm,use_batch_corrected_in_DE},{include_batch_correction="false"},{include_limma="true", normalization_method, logratioTrim, sumTrim, doWeighting, Acutoff, include_volcano, include_ma, include_heatmap, padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling, convert_names, count_file_names, converted_name, num_labeled, highlighted_genes},{include_limma="false"},{normalization_method="TMM", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="TMMwsp", logratioTrim, sumTrim, doWeighting, Acutoff},{normalization_method="RLE"},{normalization_method="upperquartile", p},{normalization_method="none"},{include_pca="true", transformation, pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_pca="false"} @multicolumn:{include_distribution, include_all2all, include_pca},{filter_type, min_count, min_samples,min_counts_per_sample},{include_batch_correction, batch_correction_column, batch_correction_group_column, batch_normalization_algorithm},{pca_color, pca_shape, pca_fill, pca_transparency, pca_label},{include_limma, use_batch_corrected_in_DE},{normalization_method,logratioTrim,sumTrim,doWeighting,Acutoff,p},{padj_significance_cutoff, fc_significance_cutoff, padj_floor, fc_ceiling},{convert_names, count_file_names, converted_name},{include_volcano, include_ma, include_heatmap}{include_volcano_highlighted,include_ma_highlighted} 

include_distribution = include_distribution == 'true' ? 'TRUE' : 'FALSE'
include_all2all = include_all2all == 'true' ? 'TRUE' : 'FALSE'
include_pca = include_pca == 'true' ? 'TRUE' : 'FALSE'
include_batch_correction = include_batch_correction == 'true' ? 'TRUE' : 'FALSE'
include_limma = include_limma == 'true' ? 'TRUE' : 'FALSE'
use_batch_corrected_in_DE = use_batch_corrected_in_DE  == 'true' ? 'TRUE' : 'FALSE'
convert_names = convert_names == 'true' ? 'TRUE' : 'FALSE'
include_ma = include_ma == 'true' ? 'TRUE' : 'FALSE'
include_volcano = include_volcano == 'true' ? 'TRUE' : 'FALSE'
include_heatmap = include_heatmap == 'true' ? 'TRUE' : 'FALSE'

doWeighting = doWeighting == 'true' ? 'TRUE' : 'FALSE'
TMM_args = normalization_method.equals('TMM') || normalization_method.equals('TMMwsp') ? '--logratio-trim ' + logratioTrim + ' --sum-trim ' + sumTrim + ' --do-weighting ' + doWeighting + ' --A-cutoff="' + Acutoff + '"' : ''
upperquartile_args = normalization_method.equals('upperquartile') ? '--p ' + p : ''

excluded_events = excluded_events.replace("\n", " ").replace(',', ' ')

pca_color_arg = pca_color.equals('') ? '' : '--pca-color ' + pca_color
pca_shape_arg = pca_shape.equals('') ? '' : '--pca-shape ' + pca_shape
pca_fill_arg = pca_fill.equals('') ? '' : '--pca-fill ' + pca_fill
pca_transparency_arg = pca_transparency.equals('') ? '' : '--pca-transparency ' + pca_transparency
pca_label_arg = pca_label.equals('') ? '' : '--pca-label ' + pca_label

highlighted_genes = highlighted_genes.replace("\n", " ").replace(',', ' ')

excluded_events_arg = excluded_events.equals('') ? '' : '--excluded-events ' + excluded_events
highlighted_genes_arg = highlighted_genes.equals('') ? '' : '--highlighted-genes ' + highlighted_genes
include_ma_highlighted = include_ma_highlighted == 'true' ? 'TRUE' : 'FALSE'
include_volcano_highlighted = include_volcano_highlighted == 'true' ? 'TRUE' : 'FALSE'

threads = task.cpus

"""
mkdir inputs
mkdir outputs
cp ${groups_file} inputs/${groups_file}
cp ${compare_file} inputs/${compare_file}
cp ${countsFile} inputs/${countsFile}
cp inputs/${groups_file} inputs/.de_metadata.txt
cp inputs/${compare_file} inputs/.comparisons.tsv

prepare_limmaVoom.py \
--counts inputs/${countsFile} --groups inputs/${groups_file} --comparisons inputs/${compare_file} --feature-type ${feature_type} \
--include-distribution ${include_distribution} --include-all2all ${include_all2all} --include-pca ${include_pca} \
--filter-type ${filter_type} --min-counts-per-event ${min_count} --min-samples-per-event ${min_samples} --min-counts-per-sample ${min_counts_per_sample} \
--transformation ${transformation} ${pca_color_arg} ${pca_shape_arg} ${pca_fill_arg} ${pca_transparency_arg} ${pca_label_arg} \
--include-batch-correction ${include_batch_correction} --batch-correction-column ${batch_correction_column} --batch-correction-group-column ${batch_correction_group_column} --batch-normalization-algorithm ${batch_normalization_algorithm} \
--include-limma ${include_limma} \
--use-batch-correction-in-DE ${use_batch_corrected_in_DE} --normalization-method ${normalization_method} ${TMM_args} ${upperquartile_args} \
--include-volcano ${include_volcano} --include-ma ${include_ma} --include-heatmap ${include_heatmap} \
--padj-significance-cutoff ${padj_significance_cutoff} --fc-significance-cutoff ${fc_significance_cutoff} --padj-floor ${padj_floor} --fc-ceiling ${fc_ceiling} \
--convert-names ${convert_names} --count-file-names ${count_file_names} --org-db ${orgDB} --converted-names ${converted_name} --num-labeled ${num_labeled} \
${highlighted_genes_arg} --include-volcano-highlighted ${include_volcano_highlighted} --include-ma-highlighted ${include_ma_highlighted} \
${excluded_events_arg} \
--threads ${threads}

mkdir DE_reports
mv *.Rmd DE_reports
mv *.html DE_reports
mv inputs DE_reports/
mv outputs DE_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 5
    $MEMORY = 30 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom {

input:
 val postfix
 path input
 val run_GSEA

output:
 path "GSEA_reports"  ,emit:g306_41_outputFile01_g306_39 
 path "GSEA"  ,emit:g306_41_outputFile11 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/gsea_module:2.0.0" : "quay.io/viascientific/gsea_module:2.0.0" }"


// SET second output to "{GSEA,outputs}" when launched apps can reach parent directory

when:
run_GSEA == 'yes'

script:

if (postfix.equals(" ")) {
	postfix = ''
}

event_column = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.event_column
fold_change_column = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.fold_change_column

if (params.genome_build.startsWith("human_")) {
	species = 'human'
} else if (params.genome_build.startsWith("mouse_")) {
	species = 'mouse'
} else {
	species = 'NA'
}

local_species = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.local_species
H = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.H
C1 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C1
C2 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C2
C2_CGP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C2_CGP
C2_CP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C2_CP
C3_MIR = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C3_MIR
C3_TFT = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C3_TFT
C4 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C4
C4_CGN = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C4_CGN
C4_CM = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C4_CM
C5 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5
C5_GO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO
C5_GO_BP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_BP
C5_GO_CC = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_CC
C5_GO_MF = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5_GO_MF
C5_HPO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C5_HPO
C6 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C6
C7 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C7
C8 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.C8
MH = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.MH
M1 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M1
M2 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M2
M2_CGP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M2_CGP
M2_CP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M2_CP
M3_GTRD = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M3_GTRD
M3_miRDB = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M3_miRDB
M5 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5
M5_GO = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO
M5_GO_BP = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_BP
M5_GO_CC = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_CC
M5_GO_MF = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5_GO_MF
M5_MPT = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M5_MPT
M8 = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.M8

minSize = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.minSize
maxSize = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.maxSize

nes_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.nes_significance_cutoff
padj_significance_cutoff = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.padj_significance_cutoff

seed = params.DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.seed

//* @style @condition:{local_species="human",H,C1,C2,C2_CGP,C2_CP,C3_MIR,C3_TFT,C4,C4_CGN,C4_CM,C5,C5_GO,C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO,C6,C7,C8},{local_species="mouse",MH,M1,M2,M2_CGP,M2_CP,M3_GTRD,M3_miRDB,M5,M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF,M5_MPT,M8} @multicolumn:{event_column, fold_change_column}, {gmt_list, minSize, maxSize},{H,C1,C2,C2_CGP}, {C2_CP,C3_MIR,C3_TFT,C4},{C4_CGN,C4_CM, C5,C5_GO},{C5_GO_BP,C5_GO_CC,C5_GO_MF,C5_HPO},{C6,C7,C8},{MH,M1,M2,M2_CGP},{M2_CP,M3_GTRD,M3_miRDB,M5},{M5_GO,M5_GO_BP,M5_GO_CC,M5_GO_MF},{M5_MPT,M8},{nes_significance_cutoff, padj_significance_cutoff}

H        = H        == 'true' && species == 'human' ? ' h.all.v2023.2.Hs.symbols.gmt'    : ''
C1       = C1       == 'true' && species == 'human' ? ' c1.all.v2023.2.Hs.symbols.gmt'   : ''
C2       = C2       == 'true' && species == 'human' ? ' c2.all.v2023.2.Hs.symbols.gmt'   : ''
C2_CGP   = C2_CGP   == 'true' && species == 'human' ? ' c2.cgp.v2023.2.Hs.symbols.gmt'   : ''
C2_CP    = C2_CP    == 'true' && species == 'human' ? ' c2.cp.v2023.2.Hs.symbols.gmt'    : ''
C3_MIR   = C3_MIR   == 'true' && species == 'human' ? ' c3.mir.v2023.2.Hs.symbols.gmt'   : ''
C3_TFT   = C3_TFT   == 'true' && species == 'human' ? ' c3.tft.v2023.2.Hs.symbols.gmt'   : ''
C4       = C4       == 'true' && species == 'human' ? ' c4.all.v2023.2.Hs.symbols.gmt'   : ''
C4_CGN   = C4_CGN   == 'true' && species == 'human' ? ' c4.cgn.v2023.2.Hs.symbols.gmt'   : ''
C4_CM    = C4_CM    == 'true' && species == 'human' ? ' c4.cm.v2023.2.Hs.symbols.gmt'    : ''
C5       = C5       == 'true' && species == 'human' ? ' c5.all.v2023.2.Hs.symbols.gmt'   : ''
C5_GO    = C5_GO    == 'true' && species == 'human' ? ' c5.go.v2023.2.Hs.symbols.gmt'    : ''
C5_GO_BP = C5_GO_BP == 'true' && species == 'human' ? ' c5.go.bp.v2023.2.Hs.symbols.gmt' : ''
C5_GO_CC = C5_GO_CC == 'true' && species == 'human' ? ' c5.go.cc.v2023.2.Hs.symbols.gmt' : ''
C5_GO_MF = C5_GO_MF == 'true' && species == 'human' ? ' c5.go.mf.v2023.2.Hs.symbols.gmt' : ''
C5_HPO   = C5_HPO   == 'true' && species == 'human' ? ' c5.hpo.v2023.2.Hs.symbols.gmt'   : ''
C6       = C6       == 'true' && species == 'human' ? ' c6.all.v2023.2.Hs.symbols.gmt'   : ''
C7       = C7       == 'true' && species == 'human' ? ' c7.all.v2023.2.Hs.symbols.gmt'   : ''
C8       = C8       == 'true' && species == 'human' ? ' c8.all.v2023.2.Hs.symbols.gmt'   : ''
MH       = MH       == 'true' && species == 'mouse' ? ' mh.all.v2023.2.Mm.symbols.gmt'   : ''    
M1       = M1       == 'true' && species == 'mouse' ? ' m1.all.v2023.2.Mm.symbols.gmt'   : ''    
M2       = M2       == 'true' && species == 'mouse' ? ' m2.all.v2023.2.Mm.symbols.gmt'   : ''    
M2_CGP   = M2_CGP   == 'true' && species == 'mouse' ? ' m2.cgp.v2023.2.Mm.symbols.gmt'   : ''
M2_CP    = M2_CP    == 'true' && species == 'mouse' ? ' m2.cp.v2023.2.Mm.symbols.gmt'    : '' 
M3_GTRD  = M3_GTRD  == 'true' && species == 'mouse' ? ' m3.gtrd.v2023.2.Mm.symbols.gmt'  : ''
M3_miRDB = M3_miRDB == 'true' && species == 'mouse' ? ' m3.mirdb.v2023.2.Mm.symbols.gmt' : ''
M5       = M5       == 'true' && species == 'mouse' ? ' m5.all.v2023.2.Mm.symbols.gmt'   : ''    
M5_GO    = M5_GO    == 'true' && species == 'mouse' ? ' m5.go.v2023.2.Mm.symbols.gmt'    : '' 
M5_GO_BP = M5_GO_BP == 'true' && species == 'mouse' ? ' m5.go.bp.v2023.2.Mm.symbols.gmt' : ''
M5_GO_CC = M5_GO_CC == 'true' && species == 'mouse' ? ' m5.go.cc.v2023.2.Mm.symbols.gmt' : ''
M5_GO_MF = M5_GO_MF == 'true' && species == 'mouse' ? ' m5.go.mf.v2023.2.Mm.symbols.gmt' : ''
M5_MPT   = M5_MPT   == 'true' && species == 'mouse' ? ' m5.mpt.v2023.2.Mm.symbols.gmt'   : ''
M8       = M8       == 'true' && species == 'mouse' ? ' m8.all.v2023.2.Mm.symbols.gmt'   : ''

gmt_list = H + C1 + C2 + C2_CGP + C2_CP + C3_MIR + C3_TFT + C4 + C4_CGN + C4_CM + C5 + C5_GO + C5_GO_BP + C5_GO_CC + C5_GO_MF + C5_HPO + C6 + C7 + C8 + MH + M1 + M2 + M2_CGP + M2_CP + M3_GTRD + M3_miRDB + M5 + M5_GO + M5_GO_BP + M5_GO_CC + M5_GO_MF + M5_MPT + M8

if (gmt_list.equals("")){
	gmt_list = 'h.all.v2023.2.Hs.symbols.gmt'
}

"""
prepare_GSEA.py \
--input ${input} --species ${species} --event-column ${event_column} --fold-change-column ${fold_change_column} \
--GMT-key /data/gmt_key.txt --GMT-source /data --GMT-list ${gmt_list} --minSize ${minSize} --maxSize ${maxSize} \
--NES ${nes_significance_cutoff} --pvalue ${padj_significance_cutoff} \
--seed ${seed} --threads ${task.cpus} --postfix '_gsea${postfix}'

cp -R outputs GSEA/

mkdir GSEA_reports
cp -R GSEA GSEA_reports/
"""

}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 1
    $MEMORY = 4 
}
//* platform
//* platform
//* autofill

process DE_module_HISAT2_featurecounts_LimmaVoom_Analysis {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /(.*.Rmd|.*.html|inputs|outputs|GSEA)$/) "limmaVoom_HISAT2_featurecounts/$filename"}
input:
 path DE_reports
 path GSEA_reports

output:
 path "{*.Rmd,*.html,inputs,outputs,GSEA}"  ,emit:g306_39_outputDir00 

container "${ params.IMAGE_BASE ? "${params.IMAGE_BASE}/de_module:2.1.0" : "quay.io/viascientific/de_module:2.1.0" }"

script:
"""
mv DE_reports/* .

if [ -d "GSEA_reports" ]; then
    mv GSEA_reports/* .
fi
"""
}


workflow {

g_230_0_g_347= g_230_0_g_347.ifEmpty(ch_empty_file_1) 
g_348_1_g_347= g_348_1_g_347.ifEmpty(ch_empty_file_2) 


if (!(params.bam_files)){
g_230_0_g_347.set{g_347_reads01_g257_28}
(g_347_reads00_g257_18) = [g_347_reads01_g257_28]
g_349_2_g_347.set{g_347_mate10_g257_28}
(g_347_mate10_g257_31,g_347_mate11_g257_23,g_347_mate11_g257_18,g_347_mate11_g257_19,g_347_mate11_g257_20,g_347_mate11_g257_11,g_347_mate11_g257_24,g_347_mate11_g257_21,g_347_mate11_g257_16,g_347_mate11_g256_46,g_347_mate11_g256_26,g_347_mate11_g256_30,g_347_mate10_g250_26,g_347_mate10_g249_14,g_347_mate10_g264_31,g_347_mate11_g264_30,g_347_mate10_g248_36,g_347_mate10_g268_44,g_347_mate10_g274_131,g_347_mate12_g274_134,g_347_mate11_g274_82,g_347_mate10_g255_131,g_347_mate12_g255_134,g_347_mate11_g255_82,g_347_mate10_g253_131,g_347_mate12_g253_134,g_347_mate11_g253_82,g_347_mate10_g252_131,g_347_mate12_g252_134,g_347_mate11_g252_82,g_347_mate10_g251_131,g_347_mate12_g251_134,g_347_mate11_g251_82,g_347_mate11_g280_1,g_347_mate10_g280_9,g_347_mate11_g276_1,g_347_mate10_g276_9) = [g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28]
} else {

bamtofastq_samtools_fastq( ( params.reads ? g_230_0_g_347 : g_230_0_g_347.first() ) , ( params.bam_files ? g_348_1_g_347 : g_348_1_g_347.first() ) ,g_349_2_g_347)
g_347_reads01_g257_28 = bamtofastq_samtools_fastq.out.g_347_reads01_g257_28
(g_347_reads00_g257_18) = [g_347_reads01_g257_28]
g_347_mate10_g257_28 = bamtofastq_samtools_fastq.out.g_347_mate10_g257_28.first()
(g_347_mate10_g257_31,g_347_mate11_g257_23,g_347_mate11_g257_18,g_347_mate11_g257_19,g_347_mate11_g257_20,g_347_mate11_g257_11,g_347_mate11_g257_24,g_347_mate11_g257_21,g_347_mate11_g257_16,g_347_mate11_g256_46,g_347_mate11_g256_26,g_347_mate11_g256_30,g_347_mate10_g250_26,g_347_mate10_g249_14,g_347_mate10_g264_31,g_347_mate11_g264_30,g_347_mate10_g248_36,g_347_mate10_g268_44,g_347_mate10_g274_131,g_347_mate12_g274_134,g_347_mate11_g274_82,g_347_mate10_g255_131,g_347_mate12_g255_134,g_347_mate11_g255_82,g_347_mate10_g253_131,g_347_mate12_g253_134,g_347_mate11_g253_82,g_347_mate10_g252_131,g_347_mate12_g252_134,g_347_mate11_g252_82,g_347_mate10_g251_131,g_347_mate12_g251_134,g_347_mate11_g251_82,g_347_mate11_g280_1,g_347_mate10_g280_9,g_347_mate11_g276_1,g_347_mate10_g276_9) = [g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28,g_347_mate10_g257_28]
}


Check_and_Build_Module_Check_Genome_GTF()
g245_21_genome00_g245_58 = Check_and_Build_Module_Check_Genome_GTF.out.g245_21_genome00_g245_58
g245_21_gtfFile10_g245_57 = Check_and_Build_Module_Check_Genome_GTF.out.g245_21_gtfFile10_g245_57


if (!(params.replace_geneID_with_geneName == "yes")){
g245_21_gtfFile10_g245_57.set{g245_57_gtfFile01_g245_58}
} else {

Check_and_Build_Module_convert_gtf_attributes(g245_21_gtfFile10_g245_57)
g245_57_gtfFile01_g245_58 = Check_and_Build_Module_convert_gtf_attributes.out.g245_57_gtfFile01_g245_58
}



if (!(params.add_sequences_to_reference == "yes")){
g245_21_genome00_g245_58.set{g245_58_genome00_g245_52}
(g245_58_genome01_g245_54) = [g245_58_genome00_g245_52]
g245_57_gtfFile01_g245_58.set{g245_58_gtfFile10_g245_53}
(g245_58_gtfFile10_g245_54) = [g245_58_gtfFile10_g245_53]
} else {

Check_and_Build_Module_Add_custom_seq_to_genome_gtf(g245_21_genome00_g245_58,g245_57_gtfFile01_g245_58,g_367_2_g245_58,g_368_3_g245_58)
g245_58_genome00_g245_52 = Check_and_Build_Module_Add_custom_seq_to_genome_gtf.out.g245_58_genome00_g245_52
(g245_58_genome01_g245_54) = [g245_58_genome00_g245_52]
g245_58_gtfFile10_g245_53 = Check_and_Build_Module_Add_custom_seq_to_genome_gtf.out.g245_58_gtfFile10_g245_53
(g245_58_gtfFile10_g245_54) = [g245_58_gtfFile10_g245_53]
}


Check_and_Build_Module_Check_BED12(g245_58_gtfFile10_g245_53)
g245_53_bed03_g245_54 = Check_and_Build_Module_Check_BED12.out.g245_53_bed03_g245_54


Check_and_Build_Module_Check_chrom_sizes_and_index(g245_58_genome00_g245_52)
g245_52_genomeSizes02_g245_54 = Check_and_Build_Module_Check_chrom_sizes_and_index.out.g245_52_genomeSizes02_g245_54

g245_58_gtfFile10_g245_54= g245_58_gtfFile10_g245_54.ifEmpty(ch_empty_file_1) 
g245_58_genome01_g245_54= g245_58_genome01_g245_54.ifEmpty(ch_empty_file_2) 
g245_52_genomeSizes02_g245_54= g245_52_genomeSizes02_g245_54.ifEmpty(ch_empty_file_3) 
g245_53_bed03_g245_54= g245_53_bed03_g245_54.ifEmpty(ch_empty_file_4) 


Check_and_Build_Module_check_files(g245_58_gtfFile10_g245_54,g245_58_genome01_g245_54,g245_52_genomeSizes02_g245_54,g245_53_bed03_g245_54)
g245_54_gtfFile01_g256_47 = Check_and_Build_Module_check_files.out.g245_54_gtfFile01_g256_47
(g245_54_gtfFile01_g250_31,g245_54_gtfFile01_g249_16,g245_54_gtfFile01_g264_21,g245_54_gtfFile01_g248_32,g245_54_gtfFile03_g248_36,g245_54_gtfFile01_g248_38,g245_54_gtfFile01_g248_39,g245_54_gtfFile01_g268_42,g245_54_gtfFile03_g268_44,g245_54_gtfFile01_g268_48,g245_54_gtfFile01_g268_47,g245_54_gtfFile03_g280_1,g245_54_gtfFile01_g280_9,g245_54_gtfFile01_g280_14,g245_54_gtfFile01_g280_15,g245_54_gtfFile03_g276_1,g245_54_gtfFile01_g276_9,g245_54_gtfFile01_g276_14,g245_54_gtfFile01_g276_15) = [g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47,g245_54_gtfFile01_g256_47]
g245_54_genome10_g256_47 = Check_and_Build_Module_check_files.out.g245_54_genome10_g256_47
(g245_54_genome10_g250_31,g245_54_genome10_g249_16,g245_54_genome10_g264_21,g245_54_genome10_g248_32,g245_54_genome15_g248_36,g245_54_genome10_g268_42,g245_54_genome15_g268_44,g245_54_genome12_g280_9,g245_54_genome12_g276_9) = [g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47,g245_54_genome10_g256_47]
g245_54_genomeSizes24_g248_36 = Check_and_Build_Module_check_files.out.g245_54_genomeSizes24_g248_36
(g245_54_genomeSizes24_g268_44,g245_54_genomeSizes22_g274_131,g245_54_genomeSizes21_g274_142,g245_54_genomeSizes22_g255_131,g245_54_genomeSizes21_g255_142,g245_54_genomeSizes22_g253_131,g245_54_genomeSizes21_g253_142,g245_54_genomeSizes22_g252_131,g245_54_genomeSizes21_g252_142,g245_54_genomeSizes22_g251_131,g245_54_genomeSizes21_g251_142) = [g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genomeSizes24_g248_36]
g245_54_bed31_g274_134 = Check_and_Build_Module_check_files.out.g245_54_bed31_g274_134
(g245_54_bed31_g255_134,g245_54_bed31_g253_134,g245_54_bed31_g252_134,g245_54_bed31_g251_134) = [g245_54_bed31_g274_134,g245_54_bed31_g274_134,g245_54_bed31_g274_134,g245_54_bed31_g274_134]


Kallisto_module_Check_Build_Kallisto_Index(g245_54_genome10_g248_32,g245_54_gtfFile01_g248_32)
g248_32_kallisto_index00_g248_31 = Kallisto_module_Check_Build_Kallisto_Index.out.g248_32_kallisto_index00_g248_31

g248_32_kallisto_index00_g248_31= g248_32_kallisto_index00_g248_31.ifEmpty(ch_empty_file_1) 


if (!((params.run_Kallisto && (params.run_Kallisto == "yes")) || !params.run_Kallisto)){
g248_32_kallisto_index00_g248_31.set{g248_31_kallisto_index02_g248_36}
} else {

Kallisto_module_check_kallisto_files(g248_32_kallisto_index00_g248_31)
g248_31_kallisto_index02_g248_36 = Kallisto_module_check_kallisto_files.out.g248_31_kallisto_index02_g248_36
}


HISAT2_Module_Check_Build_Hisat2_Index(g245_54_genome10_g249_16,g245_54_gtfFile01_g249_16)
g249_16_hisat2Index00_g249_15 = HISAT2_Module_Check_Build_Hisat2_Index.out.g249_16_hisat2Index00_g249_15

g249_16_hisat2Index00_g249_15= g249_16_hisat2Index00_g249_15.ifEmpty(ch_empty_file_1) 


if (!((params.run_HISAT2 && (params.run_HISAT2 == "yes")) || !params.run_HISAT2)){
g249_16_hisat2Index00_g249_15.set{g249_15_hisat2Index02_g249_14}
} else {

HISAT2_Module_check_Hisat2_files(g249_16_hisat2Index00_g249_15)
g249_15_hisat2Index02_g249_14 = HISAT2_Module_check_Hisat2_files.out.g249_15_hisat2Index02_g249_14
}


RSEM_module_Check_Build_Rsem_Index(g245_54_genome10_g250_31,g245_54_gtfFile01_g250_31)
g250_31_rsemIndex00_g250_32 = RSEM_module_Check_Build_Rsem_Index.out.g250_31_rsemIndex00_g250_32

g250_31_rsemIndex00_g250_32= g250_31_rsemIndex00_g250_32.ifEmpty(ch_empty_file_1) 


if (!((params.run_RSEM && (params.run_RSEM == "yes")) || !params.run_RSEM)){
g250_31_rsemIndex00_g250_32.set{g250_32_rsemIndex02_g250_26}
} else {

RSEM_module_check_RSEM_files(g250_31_rsemIndex00_g250_32)
g250_32_rsemIndex02_g250_26 = RSEM_module_check_RSEM_files.out.g250_32_rsemIndex02_g250_26
}


Sequential_Mapping_Module_Download_build_sequential_mapping_indexes(g245_54_genome10_g256_47,g245_54_gtfFile01_g256_47)
g256_47_commondb00_g256_43 = Sequential_Mapping_Module_Download_build_sequential_mapping_indexes.out.g256_47_commondb00_g256_43
g256_47_bowtieIndex11_g256_43 = Sequential_Mapping_Module_Download_build_sequential_mapping_indexes.out.g256_47_bowtieIndex11_g256_43
g256_47_bowtie2index22_g256_43 = Sequential_Mapping_Module_Download_build_sequential_mapping_indexes.out.g256_47_bowtie2index22_g256_43
g256_47_starIndex33_g256_43 = Sequential_Mapping_Module_Download_build_sequential_mapping_indexes.out.g256_47_starIndex33_g256_43

g256_47_commondb00_g256_43= g256_47_commondb00_g256_43.ifEmpty(ch_empty_file_1) 
g256_47_bowtieIndex11_g256_43= g256_47_bowtieIndex11_g256_43.ifEmpty(ch_empty_file_2) 
g256_47_bowtie2index22_g256_43= g256_47_bowtie2index22_g256_43.ifEmpty(ch_empty_file_3) 
g256_47_starIndex33_g256_43= g256_47_starIndex33_g256_43.ifEmpty(ch_empty_file_4) 


if (!(params.run_Sequential_Mapping  == "yes")){
g256_47_commondb00_g256_43.set{g256_43_commondb02_g256_46}
(g256_43_commondb05_g256_44,g256_43_commondb05_g256_45) = [g256_43_commondb02_g256_46,g256_43_commondb02_g256_46]
g256_47_bowtieIndex11_g256_43.set{g256_43_bowtieIndex13_g256_46}
(g256_43_bowtieIndex12_g256_44,g256_43_bowtieIndex12_g256_45) = [g256_43_bowtieIndex13_g256_46,g256_43_bowtieIndex13_g256_46]
g256_47_bowtie2index22_g256_43.set{g256_43_bowtie2index24_g256_46}
(g256_43_bowtie2index23_g256_44,g256_43_bowtie2index23_g256_45) = [g256_43_bowtie2index24_g256_46,g256_43_bowtie2index24_g256_46]
g256_47_starIndex33_g256_43.set{g256_43_starIndex35_g256_46}
(g256_43_starIndex34_g256_44,g256_43_starIndex34_g256_45) = [g256_43_starIndex35_g256_46,g256_43_starIndex35_g256_46]
} else {

Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes(g256_47_commondb00_g256_43,g256_47_bowtieIndex11_g256_43,g256_47_bowtie2index22_g256_43,g256_47_starIndex33_g256_43)
g256_43_commondb02_g256_46 = Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes.out.g256_43_commondb02_g256_46
(g256_43_commondb05_g256_44,g256_43_commondb05_g256_45) = [g256_43_commondb02_g256_46,g256_43_commondb02_g256_46]
g256_43_bowtieIndex13_g256_46 = Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes.out.g256_43_bowtieIndex13_g256_46
(g256_43_bowtieIndex12_g256_44,g256_43_bowtieIndex12_g256_45) = [g256_43_bowtieIndex13_g256_46,g256_43_bowtieIndex13_g256_46]
g256_43_bowtie2index24_g256_46 = Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes.out.g256_43_bowtie2index24_g256_46
(g256_43_bowtie2index23_g256_44,g256_43_bowtie2index23_g256_45) = [g256_43_bowtie2index24_g256_46,g256_43_bowtie2index24_g256_46]
g256_43_starIndex35_g256_46 = Sequential_Mapping_Module_Check_Sequential_Mapping_Indexes.out.g256_43_starIndex35_g256_46
(g256_43_starIndex34_g256_44,g256_43_starIndex34_g256_45) = [g256_43_starIndex35_g256_46,g256_43_starIndex35_g256_46]
}


if (!((params.run_Adapter_Removal && (params.run_Adapter_Removal == "yes")) || !params.run_Adapter_Removal)){
g_347_reads00_g257_18.set{g257_18_reads01_g257_31}
(g257_18_reads00_g257_23) = [g257_18_reads01_g257_31]
g257_18_log_file10_g257_11 = Channel.empty()
} else {

Adapter_Trimmer_Quality_Module_Adapter_Removal(g_347_reads00_g257_18,g_347_mate11_g257_18)
g257_18_reads01_g257_31 = Adapter_Trimmer_Quality_Module_Adapter_Removal.out.g257_18_reads01_g257_31
(g257_18_reads00_g257_23) = [g257_18_reads01_g257_31]
g257_18_log_file10_g257_11 = Adapter_Trimmer_Quality_Module_Adapter_Removal.out.g257_18_log_file10_g257_11
}


Adapter_Trimmer_Quality_Module_Adapter_Removal_Summary(g257_18_log_file10_g257_11.collect(),g_347_mate11_g257_11)
g257_11_outputFileTSV05_g_198 = Adapter_Trimmer_Quality_Module_Adapter_Removal_Summary.out.g257_11_outputFileTSV05_g_198
g257_11_outputFile11 = Adapter_Trimmer_Quality_Module_Adapter_Removal_Summary.out.g257_11_outputFile11


if (!(params.run_UMIextract == "yes")){
g257_18_reads00_g257_23.set{g257_23_reads00_g257_19}
g257_23_log_file10_g257_24 = Channel.empty()
} else {

Adapter_Trimmer_Quality_Module_UMIextract(g257_18_reads00_g257_23,g_347_mate11_g257_23)
g257_23_reads00_g257_19 = Adapter_Trimmer_Quality_Module_UMIextract.out.g257_23_reads00_g257_19
g257_23_log_file10_g257_24 = Adapter_Trimmer_Quality_Module_UMIextract.out.g257_23_log_file10_g257_24
}


if (!((params.run_Trimmer && (params.run_Trimmer == "yes")) || !params.run_Trimmer)){
g257_23_reads00_g257_19.set{g257_19_reads00_g257_20}
g257_19_log_file10_g257_21 = Channel.empty()
} else {

Adapter_Trimmer_Quality_Module_Trimmer(g257_23_reads00_g257_19,g_347_mate11_g257_19)
g257_19_reads00_g257_20 = Adapter_Trimmer_Quality_Module_Trimmer.out.g257_19_reads00_g257_20
g257_19_log_file10_g257_21 = Adapter_Trimmer_Quality_Module_Trimmer.out.g257_19_log_file10_g257_21
}


Adapter_Trimmer_Quality_Module_Trimmer_Removal_Summary(g257_19_log_file10_g257_21.collect(),g_347_mate11_g257_21)
g257_21_outputFileTSV06_g_198 = Adapter_Trimmer_Quality_Module_Trimmer_Removal_Summary.out.g257_21_outputFileTSV06_g_198


if (!((params.run_Quality_Filtering && (params.run_Quality_Filtering == "yes")) || !params.run_Quality_Filtering)){
g257_19_reads00_g257_20.set{g257_20_reads00_g256_46}
g257_20_log_file10_g257_16 = Channel.empty()
} else {

Adapter_Trimmer_Quality_Module_Quality_Filtering(g257_19_reads00_g257_20,g_347_mate11_g257_20)
g257_20_reads00_g256_46 = Adapter_Trimmer_Quality_Module_Quality_Filtering.out.g257_20_reads00_g256_46
g257_20_log_file10_g257_16 = Adapter_Trimmer_Quality_Module_Quality_Filtering.out.g257_20_log_file10_g257_16
}

g256_43_commondb02_g256_46= g256_43_commondb02_g256_46.ifEmpty(ch_empty_file_1) 
g256_43_bowtieIndex13_g256_46= g256_43_bowtieIndex13_g256_46.ifEmpty(ch_empty_file_2) 
g256_43_bowtie2index24_g256_46= g256_43_bowtie2index24_g256_46.ifEmpty(ch_empty_file_3) 
g256_43_starIndex35_g256_46= g256_43_starIndex35_g256_46.ifEmpty(ch_empty_file_4) 


if (!(params.run_Sequential_Mapping == "yes")){
g257_20_reads00_g256_46.set{g256_46_reads01_g250_26}
(g256_46_reads01_g249_14,g256_46_reads01_g264_31,g256_46_reads01_g248_36,g256_46_reads01_g268_44) = [g256_46_reads01_g250_26,g256_46_reads01_g250_26,g256_46_reads01_g250_26,g256_46_reads01_g250_26]
g256_46_bowfiles10_g256_26 = Channel.empty()
g256_46_bam_file20_g256_44 = Channel.empty()
g256_46_bam_file50_g256_45 = Channel.empty()
g256_46_bam_index31_g256_44 = Channel.empty()
g256_46_bam_index61_g256_45 = Channel.empty()
g256_46_filter42_g256_26 = Channel.empty()
g256_46_log_file70_g256_30 = Channel.empty()
g256_46_bigWig_file88 = Channel.empty()
g256_46_outputFile99 = Channel.empty()
} else {

Sequential_Mapping_Module_Sequential_Mapping(g257_20_reads00_g256_46,g_347_mate11_g256_46,g256_43_commondb02_g256_46,g256_43_bowtieIndex13_g256_46,g256_43_bowtie2index24_g256_46,g256_43_starIndex35_g256_46)
g256_46_reads01_g250_26 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_reads01_g250_26
(g256_46_reads01_g249_14,g256_46_reads01_g264_31,g256_46_reads01_g248_36,g256_46_reads01_g268_44) = [g256_46_reads01_g250_26,g256_46_reads01_g250_26,g256_46_reads01_g250_26,g256_46_reads01_g250_26]
g256_46_bowfiles10_g256_26 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bowfiles10_g256_26
g256_46_bam_file20_g256_44 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bam_file20_g256_44
g256_46_bam_index31_g256_44 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bam_index31_g256_44
g256_46_filter42_g256_26 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_filter42_g256_26
g256_46_bam_file50_g256_45 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bam_file50_g256_45
g256_46_bam_index61_g256_45 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bam_index61_g256_45
g256_46_log_file70_g256_30 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_log_file70_g256_30
g256_46_bigWig_file88 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_bigWig_file88
g256_46_outputFile99 = Sequential_Mapping_Module_Sequential_Mapping.out.g256_46_outputFile99
}


Sequential_Mapping_Module_Deduplication_Summary(g256_46_log_file70_g256_30.collect(),g_347_mate11_g256_30)
g256_30_outputFileTSV00 = Sequential_Mapping_Module_Deduplication_Summary.out.g256_30_outputFileTSV00


Sequential_Mapping_Module_Sequential_Mapping_Bam_Dedup_count(g256_46_bam_file50_g256_45.collect(),g256_46_bam_index61_g256_45.collect(),g256_43_bowtieIndex12_g256_45,g256_43_bowtie2index23_g256_45,g256_43_starIndex34_g256_45,g256_43_commondb05_g256_45)
g256_45_outputFileTSV00 = Sequential_Mapping_Module_Sequential_Mapping_Bam_Dedup_count.out.g256_45_outputFileTSV00


Sequential_Mapping_Module_Sequential_Mapping_Bam_count(g256_46_bam_file20_g256_44.collect(),g256_46_bam_index31_g256_44.collect(),g256_43_bowtieIndex12_g256_44,g256_43_bowtie2index23_g256_44,g256_43_starIndex34_g256_44,g256_43_commondb05_g256_44)
g256_44_outputFileTSV00 = Sequential_Mapping_Module_Sequential_Mapping_Bam_count.out.g256_44_outputFileTSV00


Sequential_Mapping_Module_Sequential_Mapping_Summary(g256_46_bowfiles10_g256_26,g_347_mate11_g256_26,g256_46_filter42_g256_26)
g256_26_outputFileTSV00_g256_13 = Sequential_Mapping_Module_Sequential_Mapping_Summary.out.g256_26_outputFileTSV00_g256_13
g256_26_name11_g256_13 = Sequential_Mapping_Module_Sequential_Mapping_Summary.out.g256_26_name11_g256_13


Sequential_Mapping_Module_Merge_TSV_Files(g256_26_outputFileTSV00_g256_13.collect(),g256_26_name11_g256_13.collect())
g256_13_outputFileTSV00_g256_14 = Sequential_Mapping_Module_Merge_TSV_Files.out.g256_13_outputFileTSV00_g256_14


Sequential_Mapping_Module_Sequential_Mapping_Short_Summary(g256_13_outputFileTSV00_g256_14)
g256_14_outputFileTSV01_g_198 = Sequential_Mapping_Module_Sequential_Mapping_Short_Summary.out.g256_14_outputFileTSV01_g_198
g256_14_outputFile11 = Sequential_Mapping_Module_Sequential_Mapping_Short_Summary.out.g256_14_outputFile11


Kallisto_module_kallisto_quant(g_347_mate10_g248_36,g256_46_reads01_g248_36,g248_31_kallisto_index02_g248_36,g245_54_gtfFile03_g248_36,g245_54_genomeSizes24_g248_36,g245_54_genome15_g248_36)
g248_36_outputDir00_g248_22 = Kallisto_module_kallisto_quant.out.g248_36_outputDir00_g248_22
(g248_36_outputDir00_g248_38,g248_36_outputDir013_g_177) = [g248_36_outputDir00_g248_22,g248_36_outputDir00_g248_22]
g248_36_bam_file11_g255_131 = Kallisto_module_kallisto_quant.out.g248_36_bam_file11_g255_131
(g248_36_bam_file10_g255_143,g248_36_bam_file10_g255_121) = [g248_36_bam_file11_g255_131,g248_36_bam_file11_g255_131]
g248_36_bam_bai22 = Kallisto_module_kallisto_quant.out.g248_36_bam_bai22


Kallisto_module_Kallisto_transcript_to_gene_count(g248_36_outputDir00_g248_38,g245_54_gtfFile01_g248_38)
g248_38_outputDir00_g248_39 = Kallisto_module_Kallisto_transcript_to_gene_count.out.g248_38_outputDir00_g248_39


Kallisto_module_Kallisto_Summary(g248_38_outputDir00_g248_39.collect(),g245_54_gtfFile01_g248_39)
g248_39_outputFile00_g303_42 = Kallisto_module_Kallisto_Summary.out.g248_39_outputFile00_g303_42
(g248_39_outputFile00_g303_24) = [g248_39_outputFile00_g303_42]


Kallisto_module_Kallisto_Alignment_Summary(g248_36_outputDir00_g248_22.collect())
g248_22_outFileTSV09_g_198 = Kallisto_module_Kallisto_Alignment_Summary.out.g248_22_outFileTSV09_g_198


BAM_Analysis_Module_Kallisto_Picard(g248_36_bam_file10_g255_121)
g255_121_outputFileOut00_g255_82 = BAM_Analysis_Module_Kallisto_Picard.out.g255_121_outputFileOut00_g255_82
g255_121_outputFilePdf12_g255_82 = BAM_Analysis_Module_Kallisto_Picard.out.g255_121_outputFilePdf12_g255_82


BAM_Analysis_Module_Kallisto_Picard_Summary(g255_121_outputFileOut00_g255_82.collect(),g_347_mate11_g255_82,g255_121_outputFilePdf12_g255_82.collect())
g255_82_outputFileTSV00 = BAM_Analysis_Module_Kallisto_Picard_Summary.out.g255_82_outputFileTSV00
g255_82_outputFilePdf11 = BAM_Analysis_Module_Kallisto_Picard_Summary.out.g255_82_outputFilePdf11


BAM_Analysis_Module_Kallisto_bam_sort_index(g248_36_bam_file10_g255_143)
g255_143_bam_bai00_g255_134 = BAM_Analysis_Module_Kallisto_bam_sort_index.out.g255_143_bam_bai00_g255_134
(g255_143_bam_bai00_g255_142) = [g255_143_bam_bai00_g255_134]


BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter(g255_143_bam_bai00_g255_142,g245_54_genomeSizes21_g255_142)
g255_142_outputFileBw00 = BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter.out.g255_142_outputFileBw00
g255_142_publishBw10_g255_145 = BAM_Analysis_Module_Kallisto_UCSC_BAM2BigWig_converter.out.g255_142_publishBw10_g255_145

g255_142_publishBw10_g255_145= g255_142_publishBw10_g255_145.ifEmpty(ch_empty_file_1) 


BAM_Analysis_Module_Kallisto_Genome_Browser(g255_142_publishBw10_g255_145.collect(),g_295_1_g255_145)
g255_145_bigWig_file00 = BAM_Analysis_Module_Kallisto_Genome_Browser.out.g255_145_bigWig_file00


BAM_Analysis_Module_Kallisto_RSeQC(g255_143_bam_bai00_g255_134,g245_54_bed31_g255_134,g_347_mate12_g255_134)
g255_134_outputFileOut014_g_177 = BAM_Analysis_Module_Kallisto_RSeQC.out.g255_134_outputFileOut014_g_177


BAM_Analysis_Module_Kallisto_IGV_BAM2TDF_converter(g_347_mate10_g255_131,g248_36_bam_file11_g255_131,g245_54_genomeSizes22_g255_131)
g255_131_outputFileOut00 = BAM_Analysis_Module_Kallisto_IGV_BAM2TDF_converter.out.g255_131_outputFileOut00


HISAT2_Module_Map_HISAT2(g_347_mate10_g249_14,g256_46_reads01_g249_14,g249_15_hisat2Index02_g249_14)
g249_14_mapped_reads00_g249_13 = HISAT2_Module_Map_HISAT2.out.g249_14_mapped_reads00_g249_13
g249_14_outputFileTxt10_g249_2 = HISAT2_Module_Map_HISAT2.out.g249_14_outputFileTxt10_g249_2
g249_14_outputFileOut22 = HISAT2_Module_Map_HISAT2.out.g249_14_outputFileOut22


HISAT2_Module_Merge_Bam(g249_14_mapped_reads00_g249_13.groupTuple())
g249_13_merged_bams00 = HISAT2_Module_Merge_Bam.out.g249_13_merged_bams00
g249_13_bam_index11 = HISAT2_Module_Merge_Bam.out.g249_13_bam_index11
g249_13_sorted_bam21_g252_131 = HISAT2_Module_Merge_Bam.out.g249_13_sorted_bam21_g252_131
(g249_13_sorted_bam20_g252_143,g249_13_sorted_bam20_g252_121,g249_13_sorted_bam20_g280_1) = [g249_13_sorted_bam21_g252_131,g249_13_sorted_bam21_g252_131,g249_13_sorted_bam21_g252_131]


BAM_Analysis_Module_HISAT2_Picard(g249_13_sorted_bam20_g252_121)
g252_121_outputFileOut00_g252_82 = BAM_Analysis_Module_HISAT2_Picard.out.g252_121_outputFileOut00_g252_82
g252_121_outputFilePdf12_g252_82 = BAM_Analysis_Module_HISAT2_Picard.out.g252_121_outputFilePdf12_g252_82


BAM_Analysis_Module_HISAT2_Picard_Summary(g252_121_outputFileOut00_g252_82.collect(),g_347_mate11_g252_82,g252_121_outputFilePdf12_g252_82.collect())
g252_82_outputFileTSV00 = BAM_Analysis_Module_HISAT2_Picard_Summary.out.g252_82_outputFileTSV00
g252_82_outputFilePdf11 = BAM_Analysis_Module_HISAT2_Picard_Summary.out.g252_82_outputFilePdf11


BAM_Analysis_Module_HISAT2_bam_sort_index(g249_13_sorted_bam20_g252_143)
g252_143_bam_bai00_g252_134 = BAM_Analysis_Module_HISAT2_bam_sort_index.out.g252_143_bam_bai00_g252_134
(g252_143_bam_bai00_g252_142) = [g252_143_bam_bai00_g252_134]


BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter(g252_143_bam_bai00_g252_142,g245_54_genomeSizes21_g252_142)
g252_142_outputFileBw00 = BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter.out.g252_142_outputFileBw00
g252_142_publishBw10_g252_145 = BAM_Analysis_Module_HISAT2_UCSC_BAM2BigWig_converter.out.g252_142_publishBw10_g252_145

g252_142_publishBw10_g252_145= g252_142_publishBw10_g252_145.ifEmpty(ch_empty_file_1) 


BAM_Analysis_Module_HISAT2_Genome_Browser(g252_142_publishBw10_g252_145.collect(),g_295_1_g252_145)
g252_145_bigWig_file00 = BAM_Analysis_Module_HISAT2_Genome_Browser.out.g252_145_bigWig_file00


BAM_Analysis_Module_HISAT2_RSeQC(g252_143_bam_bai00_g252_134,g245_54_bed31_g252_134,g_347_mate12_g252_134)
g252_134_outputFileOut09_g_177 = BAM_Analysis_Module_HISAT2_RSeQC.out.g252_134_outputFileOut09_g_177


BAM_Analysis_Module_HISAT2_IGV_BAM2TDF_converter(g_347_mate10_g252_131,g249_13_sorted_bam21_g252_131,g245_54_genomeSizes22_g252_131)
g252_131_outputFileOut00 = BAM_Analysis_Module_HISAT2_IGV_BAM2TDF_converter.out.g252_131_outputFileOut00


HISAT2_Module_HISAT2_Summary(g249_14_outputFileTxt10_g249_2.groupTuple())
g249_2_outputFile00_g249_10 = HISAT2_Module_HISAT2_Summary.out.g249_2_outputFile00_g249_10
g249_2_name11_g249_10 = HISAT2_Module_HISAT2_Summary.out.g249_2_name11_g249_10


HISAT2_Module_Merge_TSV_Files(g249_2_outputFile00_g249_10.collect(),g249_2_name11_g249_10.collect())
g249_10_outputFileTSV02_g_198 = HISAT2_Module_Merge_TSV_Files.out.g249_10_outputFileTSV02_g_198


RSEM_module_RSEM(g_347_mate10_g250_26,g256_46_reads01_g250_26,g250_32_rsemIndex02_g250_26)
g250_26_rsemOut00_g250_21 = RSEM_module_RSEM.out.g250_26_rsemOut00_g250_21
(g250_26_rsemOut00_g250_17,g250_26_rsemOut01_g_177) = [g250_26_rsemOut00_g250_21,g250_26_rsemOut00_g250_21]
g250_26_bam_file11_g251_131 = RSEM_module_RSEM.out.g250_26_bam_file11_g251_131
(g250_26_bam_file10_g251_143,g250_26_bam_file10_g251_121) = [g250_26_bam_file11_g251_131,g250_26_bam_file11_g251_131]


RSEM_module_RSEM_Alignment_Summary(g250_26_rsemOut00_g250_17.collect())
g250_17_outputFileTSV03_g_198 = RSEM_module_RSEM_Alignment_Summary.out.g250_17_outputFileTSV03_g_198


RSEM_module_RSEM_Count(g250_26_rsemOut00_g250_21.collect())
g250_21_outputFile00_g292_42 = RSEM_module_RSEM_Count.out.g250_21_outputFile00_g292_42
(g250_21_outputFile00_g292_24) = [g250_21_outputFile00_g292_42]


BAM_Analysis_Module_RSEM_Picard(g250_26_bam_file10_g251_121)
g251_121_outputFileOut00_g251_82 = BAM_Analysis_Module_RSEM_Picard.out.g251_121_outputFileOut00_g251_82
g251_121_outputFilePdf12_g251_82 = BAM_Analysis_Module_RSEM_Picard.out.g251_121_outputFilePdf12_g251_82


BAM_Analysis_Module_RSEM_Picard_Summary(g251_121_outputFileOut00_g251_82.collect(),g_347_mate11_g251_82,g251_121_outputFilePdf12_g251_82.collect())
g251_82_outputFileTSV00 = BAM_Analysis_Module_RSEM_Picard_Summary.out.g251_82_outputFileTSV00
g251_82_outputFilePdf11 = BAM_Analysis_Module_RSEM_Picard_Summary.out.g251_82_outputFilePdf11


BAM_Analysis_Module_RSEM_bam_sort_index(g250_26_bam_file10_g251_143)
g251_143_bam_bai00_g251_134 = BAM_Analysis_Module_RSEM_bam_sort_index.out.g251_143_bam_bai00_g251_134
(g251_143_bam_bai00_g251_142) = [g251_143_bam_bai00_g251_134]


BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter(g251_143_bam_bai00_g251_142,g245_54_genomeSizes21_g251_142)
g251_142_outputFileBw00 = BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter.out.g251_142_outputFileBw00
g251_142_publishBw10_g251_145 = BAM_Analysis_Module_RSEM_UCSC_BAM2BigWig_converter.out.g251_142_publishBw10_g251_145

g251_142_publishBw10_g251_145= g251_142_publishBw10_g251_145.ifEmpty(ch_empty_file_1) 


BAM_Analysis_Module_RSEM_Genome_Browser(g251_142_publishBw10_g251_145.collect(),g_295_1_g251_145)
g251_145_bigWig_file00 = BAM_Analysis_Module_RSEM_Genome_Browser.out.g251_145_bigWig_file00


BAM_Analysis_Module_RSEM_RSeQC(g251_143_bam_bai00_g251_134,g245_54_bed31_g251_134,g_347_mate12_g251_134)
g251_134_outputFileOut07_g_177 = BAM_Analysis_Module_RSEM_RSeQC.out.g251_134_outputFileOut07_g_177


BAM_Analysis_Module_RSEM_IGV_BAM2TDF_converter(g_347_mate10_g251_131,g250_26_bam_file11_g251_131,g245_54_genomeSizes22_g251_131)
g251_131_outputFileOut00 = BAM_Analysis_Module_RSEM_IGV_BAM2TDF_converter.out.g251_131_outputFileOut00


Adapter_Trimmer_Quality_Module_Quality_Filtering_Summary(g257_20_log_file10_g257_16.collect(),g_347_mate11_g257_16)
g257_16_outputFileTSV07_g_198 = Adapter_Trimmer_Quality_Module_Quality_Filtering_Summary.out.g257_16_outputFileTSV07_g_198


Adapter_Trimmer_Quality_Module_Umitools_Summary(g257_23_log_file10_g257_24.collect(),g_347_mate11_g257_24)
g257_24_outputFileTSV08_g_198 = Adapter_Trimmer_Quality_Module_Umitools_Summary.out.g257_24_outputFileTSV08_g_198


Adapter_Trimmer_Quality_Module_FastQC(g_347_mate10_g257_28,g_347_reads01_g257_28)
g257_28_FastQCout04_g_177 = Adapter_Trimmer_Quality_Module_FastQC.out.g257_28_FastQCout04_g_177


Adapter_Trimmer_Quality_Module_FastQC_after_Adapter_Removal(g_347_mate10_g257_31,g257_18_reads01_g257_31)
g257_31_FastQCout015_g_177 = Adapter_Trimmer_Quality_Module_FastQC_after_Adapter_Removal.out.g257_31_FastQCout015_g_177


STAR_Module_Check_Build_STAR_Index(g245_54_genome10_g264_21,g245_54_gtfFile01_g264_21)
g264_21_starIndex00_g264_26 = STAR_Module_Check_Build_STAR_Index.out.g264_21_starIndex00_g264_26

g264_21_starIndex00_g264_26= g264_21_starIndex00_g264_26.ifEmpty(ch_empty_file_1) 


if (!((params.run_STAR && (params.run_STAR == "yes")) || !params.run_STAR)){
g264_21_starIndex00_g264_26.set{g264_26_starIndex02_g264_31}
} else {

STAR_Module_check_STAR_files(g264_21_starIndex00_g264_26)
g264_26_starIndex02_g264_31 = STAR_Module_check_STAR_files.out.g264_26_starIndex02_g264_31
}


STAR_Module_Map_STAR(g_347_mate10_g264_31,g256_46_reads01_g264_31,g264_26_starIndex02_g264_31)
g264_31_outputFileOut00_g264_18 = STAR_Module_Map_STAR.out.g264_31_outputFileOut00_g264_18
g264_31_logOut11 = STAR_Module_Map_STAR.out.g264_31_logOut11
g264_31_mapped_reads20_g264_30 = STAR_Module_Map_STAR.out.g264_31_mapped_reads20_g264_30
g264_31_outputFileTab33 = STAR_Module_Map_STAR.out.g264_31_outputFileTab33
g264_31_progressOut44 = STAR_Module_Map_STAR.out.g264_31_progressOut44
g264_31_transcriptome_bam50_g264_15 = STAR_Module_Map_STAR.out.g264_31_transcriptome_bam50_g264_15
g264_31_logFinalOut62_g_177 = STAR_Module_Map_STAR.out.g264_31_logFinalOut62_g_177


STAR_Module_Merge_Bam_and_create_sense_antisense(g264_31_mapped_reads20_g264_30.groupTuple(),g_347_mate11_g264_30)
g264_30_bam_index00 = STAR_Module_Merge_Bam_and_create_sense_antisense.out.g264_30_bam_index00
g264_30_bamFile11_g253_131 = STAR_Module_Merge_Bam_and_create_sense_antisense.out.g264_30_bamFile11_g253_131
(g264_30_bamFile10_g253_143,g264_30_bamFile10_g253_121,g264_30_bamFile10_g276_1) = [g264_30_bamFile11_g253_131,g264_30_bamFile11_g253_131,g264_30_bamFile11_g253_131]


BAM_Analysis_Module_STAR_Picard(g264_30_bamFile10_g253_121)
g253_121_outputFileOut00_g253_82 = BAM_Analysis_Module_STAR_Picard.out.g253_121_outputFileOut00_g253_82
g253_121_outputFilePdf12_g253_82 = BAM_Analysis_Module_STAR_Picard.out.g253_121_outputFilePdf12_g253_82


BAM_Analysis_Module_STAR_Picard_Summary(g253_121_outputFileOut00_g253_82.collect(),g_347_mate11_g253_82,g253_121_outputFilePdf12_g253_82.collect())
g253_82_outputFileTSV00 = BAM_Analysis_Module_STAR_Picard_Summary.out.g253_82_outputFileTSV00
g253_82_outputFilePdf11 = BAM_Analysis_Module_STAR_Picard_Summary.out.g253_82_outputFilePdf11


BAM_Analysis_Module_STAR_bam_sort_index(g264_30_bamFile10_g253_143)
g253_143_bam_bai00_g253_134 = BAM_Analysis_Module_STAR_bam_sort_index.out.g253_143_bam_bai00_g253_134
(g253_143_bam_bai00_g253_142) = [g253_143_bam_bai00_g253_134]


BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter(g253_143_bam_bai00_g253_142,g245_54_genomeSizes21_g253_142)
g253_142_outputFileBw00 = BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter.out.g253_142_outputFileBw00
g253_142_publishBw10_g253_145 = BAM_Analysis_Module_STAR_UCSC_BAM2BigWig_converter.out.g253_142_publishBw10_g253_145

g253_142_publishBw10_g253_145= g253_142_publishBw10_g253_145.ifEmpty(ch_empty_file_1) 


BAM_Analysis_Module_STAR_Genome_Browser(g253_142_publishBw10_g253_145.collect(),g_295_1_g253_145)
g253_145_bigWig_file00 = BAM_Analysis_Module_STAR_Genome_Browser.out.g253_145_bigWig_file00


BAM_Analysis_Module_STAR_RSeQC(g253_143_bam_bai00_g253_134,g245_54_bed31_g253_134,g_347_mate12_g253_134)
g253_134_outputFileOut08_g_177 = BAM_Analysis_Module_STAR_RSeQC.out.g253_134_outputFileOut08_g_177


BAM_Analysis_Module_STAR_IGV_BAM2TDF_converter(g_347_mate10_g253_131,g264_30_bamFile11_g253_131,g245_54_genomeSizes22_g253_131)
g253_131_outputFileOut00 = BAM_Analysis_Module_STAR_IGV_BAM2TDF_converter.out.g253_131_outputFileOut00


STAR_Module_STAR_Summary(g264_31_outputFileOut00_g264_18.groupTuple())
g264_18_outputFile00_g264_11 = STAR_Module_STAR_Summary.out.g264_18_outputFile00_g264_11
g264_18_name11_g264_11 = STAR_Module_STAR_Summary.out.g264_18_name11_g264_11


STAR_Module_merge_tsv_files_with_same_header(g264_18_outputFile00_g264_11.collect(),g264_18_name11_g264_11.collect())
g264_11_outputFileTSV00_g_198 = STAR_Module_merge_tsv_files_with_same_header.out.g264_11_outputFileTSV00_g_198


STAR_Module_merge_transcriptome_bam(g264_31_transcriptome_bam50_g264_15.groupTuple())
g264_15_merged_bams00 = STAR_Module_merge_transcriptome_bam.out.g264_15_merged_bams00
g264_15_bam_index11 = STAR_Module_merge_transcriptome_bam.out.g264_15_bam_index11
g264_15_sorted_bam23_g276_9 = STAR_Module_merge_transcriptome_bam.out.g264_15_sorted_bam23_g276_9


Salmon_module_Check_Build_Salmon_Index(g245_54_genome10_g268_42,g245_54_gtfFile01_g268_42)
g268_42_salmon_index00_g268_43 = Salmon_module_Check_Build_Salmon_Index.out.g268_42_salmon_index00_g268_43

g268_42_salmon_index00_g268_43= g268_42_salmon_index00_g268_43.ifEmpty(ch_empty_file_1) 


if (!((params.run_Salmon && (params.run_Salmon == "yes")) || !params.run_Salmon)){
g268_42_salmon_index00_g268_43.set{g268_43_salmon_index02_g268_44}
} else {

Salmon_module_check_Salmon_files(g268_42_salmon_index00_g268_43)
g268_43_salmon_index02_g268_44 = Salmon_module_check_Salmon_files.out.g268_43_salmon_index02_g268_44
}


Salmon_module_salmon_quant(g_347_mate10_g268_44,g256_46_reads01_g268_44,g268_43_salmon_index02_g268_44,g245_54_gtfFile03_g268_44,g245_54_genomeSizes24_g268_44,g245_54_genome15_g268_44)
g268_44_outputDir00_g268_45 = Salmon_module_salmon_quant.out.g268_44_outputDir00_g268_45
(g268_44_outputDir00_g268_48,g268_44_outputDir016_g_177) = [g268_44_outputDir00_g268_45,g268_44_outputDir00_g268_45]
g268_44_bam_file11_g274_131 = Salmon_module_salmon_quant.out.g268_44_bam_file11_g274_131
(g268_44_bam_file10_g274_143,g268_44_bam_file10_g274_121) = [g268_44_bam_file11_g274_131,g268_44_bam_file11_g274_131]
g268_44_bam_bai22 = Salmon_module_salmon_quant.out.g268_44_bam_bai22


Salmon_module_Salmon_Alignment_Summary(g268_44_outputDir00_g268_45.collect())
g268_45_outFileTSV011_g_198 = Salmon_module_Salmon_Alignment_Summary.out.g268_45_outFileTSV011_g_198

g264_11_outputFileTSV00_g_198= g264_11_outputFileTSV00_g_198.ifEmpty(ch_empty_file_1) 
g256_14_outputFileTSV01_g_198= g256_14_outputFileTSV01_g_198.ifEmpty(ch_empty_file_2) 
g249_10_outputFileTSV02_g_198= g249_10_outputFileTSV02_g_198.ifEmpty(ch_empty_file_3) 
g250_17_outputFileTSV03_g_198= g250_17_outputFileTSV03_g_198.ifEmpty(ch_empty_file_4) 
g257_11_outputFileTSV05_g_198= g257_11_outputFileTSV05_g_198.ifEmpty(ch_empty_file_5) 
g257_21_outputFileTSV06_g_198= g257_21_outputFileTSV06_g_198.ifEmpty(ch_empty_file_6) 
g257_16_outputFileTSV07_g_198= g257_16_outputFileTSV07_g_198.ifEmpty(ch_empty_file_7) 
g257_24_outputFileTSV08_g_198= g257_24_outputFileTSV08_g_198.ifEmpty(ch_empty_file_8) 
g248_22_outFileTSV09_g_198= g248_22_outFileTSV09_g_198.ifEmpty(ch_empty_file_9) 
g268_45_outFileTSV011_g_198= g268_45_outFileTSV011_g_198.ifEmpty(ch_empty_file_10) 


Overall_Summary(g264_11_outputFileTSV00_g_198,g256_14_outputFileTSV01_g_198,g249_10_outputFileTSV02_g_198,g250_17_outputFileTSV03_g_198,g257_11_outputFileTSV05_g_198,g257_21_outputFileTSV06_g_198,g257_16_outputFileTSV07_g_198,g257_24_outputFileTSV08_g_198,g248_22_outFileTSV09_g_198,g268_45_outFileTSV011_g_198)
g_198_outputFileTSV00 = Overall_Summary.out.g_198_outputFileTSV00


Salmon_module_Salmon_transcript_to_gene_count(g268_44_outputDir00_g268_48,g245_54_gtfFile01_g268_48)
g268_48_outputDir00_g268_47 = Salmon_module_Salmon_transcript_to_gene_count.out.g268_48_outputDir00_g268_47


Salmon_module_Salmon_Summary(g268_48_outputDir00_g268_47.collect(),g245_54_gtfFile01_g268_47)
g268_47_outputFile00_g304_42 = Salmon_module_Salmon_Summary.out.g268_47_outputFile00_g304_42
(g268_47_outputFile00_g304_24) = [g268_47_outputFile00_g304_42]


BAM_Analysis_Module_Salmon_Picard(g268_44_bam_file10_g274_121)
g274_121_outputFileOut00_g274_82 = BAM_Analysis_Module_Salmon_Picard.out.g274_121_outputFileOut00_g274_82
g274_121_outputFilePdf12_g274_82 = BAM_Analysis_Module_Salmon_Picard.out.g274_121_outputFilePdf12_g274_82


BAM_Analysis_Module_Salmon_Picard_Summary(g274_121_outputFileOut00_g274_82.collect(),g_347_mate11_g274_82,g274_121_outputFilePdf12_g274_82.collect())
g274_82_outputFileTSV00 = BAM_Analysis_Module_Salmon_Picard_Summary.out.g274_82_outputFileTSV00
g274_82_outputFilePdf11 = BAM_Analysis_Module_Salmon_Picard_Summary.out.g274_82_outputFilePdf11


BAM_Analysis_Module_Salmon_IGV_BAM2TDF_converter(g_347_mate10_g274_131,g268_44_bam_file11_g274_131,g245_54_genomeSizes22_g274_131)
g274_131_outputFileOut00 = BAM_Analysis_Module_Salmon_IGV_BAM2TDF_converter.out.g274_131_outputFileOut00


BAM_Analysis_Module_Salmon_bam_sort_index(g268_44_bam_file10_g274_143)
g274_143_bam_bai00_g274_134 = BAM_Analysis_Module_Salmon_bam_sort_index.out.g274_143_bam_bai00_g274_134
(g274_143_bam_bai00_g274_142) = [g274_143_bam_bai00_g274_134]


BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter(g274_143_bam_bai00_g274_142,g245_54_genomeSizes21_g274_142)
g274_142_outputFileBw00 = BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter.out.g274_142_outputFileBw00
g274_142_publishBw10_g274_145 = BAM_Analysis_Module_Salmon_UCSC_BAM2BigWig_converter.out.g274_142_publishBw10_g274_145


BAM_Analysis_Module_Salmon_RSeQC(g274_143_bam_bai00_g274_134,g245_54_bed31_g274_134,g_347_mate12_g274_134)
g274_134_outputFileOut00 = BAM_Analysis_Module_Salmon_RSeQC.out.g274_134_outputFileOut00

g274_142_publishBw10_g274_145= g274_142_publishBw10_g274_145.ifEmpty(ch_empty_file_1) 


BAM_Analysis_Module_Salmon_Genome_Browser(g274_142_publishBw10_g274_145.collect(),g_295_1_g274_145)
g274_145_bigWig_file00 = BAM_Analysis_Module_Salmon_Genome_Browser.out.g274_145_bigWig_file00


Bam_Quantify_Module_STAR_featureCounts_Prep(g_179_0_g276_0)
g276_0_run_parameters02_g276_1 = Bam_Quantify_Module_STAR_featureCounts_Prep.out.g276_0_run_parameters02_g276_1



Bam_Quantify_Module_STAR_featureCounts(g264_30_bamFile10_g276_1,g_347_mate11_g276_1,g276_0_run_parameters02_g276_1,g245_54_gtfFile03_g276_1,g_402_4_g276_1)
g276_1_outputFileTSV00_g276_2 = Bam_Quantify_Module_STAR_featureCounts.out.g276_1_outputFileTSV00_g276_2


Bam_Quantify_Module_STAR_featureCounts_summary(g276_1_outputFileTSV00_g276_2.collect())
g276_2_outputFile00_g305_42 = Bam_Quantify_Module_STAR_featureCounts_summary.out.g276_2_outputFile00_g305_42
(g276_2_outputFile00_g305_24) = [g276_2_outputFile00_g305_42]
g276_2_outFileTSV11 = Bam_Quantify_Module_STAR_featureCounts_summary.out.g276_2_outFileTSV11


Bam_Quantify_Module_STAR_salmon_bam_quant(g_347_mate10_g276_9,g245_54_gtfFile01_g276_9,g245_54_genome12_g276_9,g264_15_sorted_bam23_g276_9,g_277_4_g276_9)
g276_9_outputDir00_g276_14 = Bam_Quantify_Module_STAR_salmon_bam_quant.out.g276_9_outputDir00_g276_14
(g276_9_outputDir017_g_177) = [g276_9_outputDir00_g276_14]


MultiQC(g250_26_rsemOut01_g_177.flatten().toList(),g264_31_logFinalOut62_g_177.flatten().toList(),g257_28_FastQCout04_g_177.flatten().toList(),g251_134_outputFileOut07_g_177.flatten().toList(),g253_134_outputFileOut08_g_177.flatten().toList(),g252_134_outputFileOut09_g_177.flatten().toList(),g248_36_outputDir013_g_177.flatten().toList(),g255_134_outputFileOut014_g_177.flatten().toList(),g257_31_FastQCout015_g_177.flatten().toList(),g268_44_outputDir016_g_177.flatten().toList(),g276_9_outputDir017_g_177.flatten().toList())
g_177_outputHTML00 = MultiQC.out.g_177_outputHTML00
g_177_outputDir11 = MultiQC.out.g_177_outputDir11


Bam_Quantify_Module_STAR_Salmon_transcript_to_gene_count(g276_9_outputDir00_g276_14,g245_54_gtfFile01_g276_14)
g276_14_outputDir00_g276_15 = Bam_Quantify_Module_STAR_Salmon_transcript_to_gene_count.out.g276_14_outputDir00_g276_15


Bam_Quantify_Module_STAR_Salmon_Summary(g276_14_outputDir00_g276_15.collect(),g245_54_gtfFile01_g276_15)
g276_15_outputFile00_g302_42 = Bam_Quantify_Module_STAR_Salmon_Summary.out.g276_15_outputFile00_g302_42
(g276_15_outputFile00_g302_24) = [g276_15_outputFile00_g302_42]


Bam_Quantify_Module_HISAT2_featureCounts_Prep(g_188_0_g280_0)
g280_0_run_parameters02_g280_1 = Bam_Quantify_Module_HISAT2_featureCounts_Prep.out.g280_0_run_parameters02_g280_1



Bam_Quantify_Module_HISAT2_featureCounts(g249_13_sorted_bam20_g280_1,g_347_mate11_g280_1,g280_0_run_parameters02_g280_1,g245_54_gtfFile03_g280_1,g_402_4_g280_1)
g280_1_outputFileTSV00_g280_2 = Bam_Quantify_Module_HISAT2_featureCounts.out.g280_1_outputFileTSV00_g280_2


Bam_Quantify_Module_HISAT2_featureCounts_summary(g280_1_outputFileTSV00_g280_2.collect())
g280_2_outputFile00_g306_42 = Bam_Quantify_Module_HISAT2_featureCounts_summary.out.g280_2_outputFile00_g306_42
(g280_2_outputFile00_g306_24) = [g280_2_outputFile00_g306_42]
g280_2_outFileTSV11 = Bam_Quantify_Module_HISAT2_featureCounts_summary.out.g280_2_outFileTSV11


Bam_Quantify_Module_HISAT2_salmon_bam_quant(g_347_mate10_g280_9,g245_54_gtfFile01_g280_9,g245_54_genome12_g280_9)
g280_9_outputDir00_g280_14 = Bam_Quantify_Module_HISAT2_salmon_bam_quant.out.g280_9_outputDir00_g280_14


Bam_Quantify_Module_HISAT2_Salmon_transcript_to_gene_count(g280_9_outputDir00_g280_14,g245_54_gtfFile01_g280_14)
g280_14_outputDir00_g280_15 = Bam_Quantify_Module_HISAT2_Salmon_transcript_to_gene_count.out.g280_14_outputDir00_g280_15


Bam_Quantify_Module_HISAT2_Salmon_Summary(g280_14_outputDir00_g280_15.collect(),g245_54_gtfFile01_g280_15)
g280_15_outputFile00 = Bam_Quantify_Module_HISAT2_Salmon_Summary.out.g280_15_outputFile00



DE_module_RSEM_Prepare_DESeq2(g250_21_outputFile00_g292_24,g_295_1_g292_24,g_294_2_g292_24,g_293_3_g292_24)
g292_24_outputFile00_g292_37 = DE_module_RSEM_Prepare_DESeq2.out.g292_24_outputFile00_g292_37
g292_24_postfix10_g292_33 = DE_module_RSEM_Prepare_DESeq2.out.g292_24_postfix10_g292_33
g292_24_outputFile21_g292_33 = DE_module_RSEM_Prepare_DESeq2.out.g292_24_outputFile21_g292_33

g292_24_postfix10_g292_33= g292_24_postfix10_g292_33.ifEmpty("") 


DE_module_RSEM_Prepare_GSEA_DESeq2(g292_24_postfix10_g292_33,g292_24_outputFile21_g292_33,g_375_2_g292_33)
g292_33_outputFile01_g292_37 = DE_module_RSEM_Prepare_GSEA_DESeq2.out.g292_33_outputFile01_g292_37
g292_33_outputFile11 = DE_module_RSEM_Prepare_GSEA_DESeq2.out.g292_33_outputFile11

g292_33_outputFile01_g292_37= g292_33_outputFile01_g292_37.ifEmpty(ch_empty_file_1) 


DE_module_RSEM_DESeq2_Analysis(g292_24_outputFile00_g292_37,g292_33_outputFile01_g292_37)
g292_37_outputDir00 = DE_module_RSEM_DESeq2_Analysis.out.g292_37_outputDir00



DE_module_RSEM_Prepare_LimmaVoom(g250_21_outputFile00_g292_42,g_295_1_g292_42,g_294_2_g292_42,g_356_3_g292_42)
g292_42_outputFile00_g292_39 = DE_module_RSEM_Prepare_LimmaVoom.out.g292_42_outputFile00_g292_39
g292_42_postfix10_g292_41 = DE_module_RSEM_Prepare_LimmaVoom.out.g292_42_postfix10_g292_41
g292_42_outputFile21_g292_41 = DE_module_RSEM_Prepare_LimmaVoom.out.g292_42_outputFile21_g292_41

g292_42_postfix10_g292_41= g292_42_postfix10_g292_41.ifEmpty("") 


DE_module_RSEM_Prepare_GSEA_LimmaVoom(g292_42_postfix10_g292_41,g292_42_outputFile21_g292_41,g_376_2_g292_41)
g292_41_outputFile01_g292_39 = DE_module_RSEM_Prepare_GSEA_LimmaVoom.out.g292_41_outputFile01_g292_39
g292_41_outputFile11 = DE_module_RSEM_Prepare_GSEA_LimmaVoom.out.g292_41_outputFile11

g292_41_outputFile01_g292_39= g292_41_outputFile01_g292_39.ifEmpty(ch_empty_file_1) 


DE_module_RSEM_LimmaVoom_Analysis(g292_42_outputFile00_g292_39,g292_41_outputFile01_g292_39)
g292_39_outputDir00 = DE_module_RSEM_LimmaVoom_Analysis.out.g292_39_outputDir00



DE_module_STAR_Salmon_Prepare_DESeq2(g276_15_outputFile00_g302_24,g_295_1_g302_24,g_294_2_g302_24,g_309_3_g302_24)
g302_24_outputFile00_g302_37 = DE_module_STAR_Salmon_Prepare_DESeq2.out.g302_24_outputFile00_g302_37
g302_24_postfix10_g302_33 = DE_module_STAR_Salmon_Prepare_DESeq2.out.g302_24_postfix10_g302_33
g302_24_outputFile21_g302_33 = DE_module_STAR_Salmon_Prepare_DESeq2.out.g302_24_outputFile21_g302_33

g302_24_postfix10_g302_33= g302_24_postfix10_g302_33.ifEmpty("") 


DE_module_STAR_Salmon_Prepare_GSEA_DESeq2(g302_24_postfix10_g302_33,g302_24_outputFile21_g302_33,g_393_2_g302_33)
g302_33_outputFile01_g302_37 = DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.out.g302_33_outputFile01_g302_37
g302_33_outputFile11 = DE_module_STAR_Salmon_Prepare_GSEA_DESeq2.out.g302_33_outputFile11

g302_33_outputFile01_g302_37= g302_33_outputFile01_g302_37.ifEmpty(ch_empty_file_1) 


DE_module_STAR_Salmon_DESeq2_Analysis(g302_24_outputFile00_g302_37,g302_33_outputFile01_g302_37)
g302_37_outputDir00 = DE_module_STAR_Salmon_DESeq2_Analysis.out.g302_37_outputDir00



DE_module_STAR_Salmon_Prepare_LimmaVoom(g276_15_outputFile00_g302_42,g_295_1_g302_42,g_294_2_g302_42,g_359_3_g302_42)
g302_42_outputFile00_g302_39 = DE_module_STAR_Salmon_Prepare_LimmaVoom.out.g302_42_outputFile00_g302_39
g302_42_postfix10_g302_41 = DE_module_STAR_Salmon_Prepare_LimmaVoom.out.g302_42_postfix10_g302_41
g302_42_outputFile21_g302_41 = DE_module_STAR_Salmon_Prepare_LimmaVoom.out.g302_42_outputFile21_g302_41

g302_42_postfix10_g302_41= g302_42_postfix10_g302_41.ifEmpty("") 


DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom(g302_42_postfix10_g302_41,g302_42_outputFile21_g302_41,g_394_2_g302_41)
g302_41_outputFile01_g302_39 = DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.out.g302_41_outputFile01_g302_39
g302_41_outputFile11 = DE_module_STAR_Salmon_Prepare_GSEA_LimmaVoom.out.g302_41_outputFile11

g302_41_outputFile01_g302_39= g302_41_outputFile01_g302_39.ifEmpty(ch_empty_file_1) 


DE_module_STAR_Salmon_LimmaVoom_Analysis(g302_42_outputFile00_g302_39,g302_41_outputFile01_g302_39)
g302_39_outputDir00 = DE_module_STAR_Salmon_LimmaVoom_Analysis.out.g302_39_outputDir00



DE_module_Kallisto_Prepare_DESeq2(g248_39_outputFile00_g303_24,g_295_1_g303_24,g_294_2_g303_24,g_310_3_g303_24)
g303_24_outputFile00_g303_37 = DE_module_Kallisto_Prepare_DESeq2.out.g303_24_outputFile00_g303_37
g303_24_postfix10_g303_33 = DE_module_Kallisto_Prepare_DESeq2.out.g303_24_postfix10_g303_33
g303_24_outputFile21_g303_33 = DE_module_Kallisto_Prepare_DESeq2.out.g303_24_outputFile21_g303_33

g303_24_postfix10_g303_33= g303_24_postfix10_g303_33.ifEmpty("") 


DE_module_Kallisto_Prepare_GSEA_DESeq2(g303_24_postfix10_g303_33,g303_24_outputFile21_g303_33,g_395_2_g303_33)
g303_33_outputFile01_g303_37 = DE_module_Kallisto_Prepare_GSEA_DESeq2.out.g303_33_outputFile01_g303_37
g303_33_outputFile11 = DE_module_Kallisto_Prepare_GSEA_DESeq2.out.g303_33_outputFile11

g303_33_outputFile01_g303_37= g303_33_outputFile01_g303_37.ifEmpty(ch_empty_file_1) 


DE_module_Kallisto_DESeq2_Analysis(g303_24_outputFile00_g303_37,g303_33_outputFile01_g303_37)
g303_37_outputDir00 = DE_module_Kallisto_DESeq2_Analysis.out.g303_37_outputDir00



DE_module_Kallisto_Prepare_LimmaVoom(g248_39_outputFile00_g303_42,g_295_1_g303_42,g_294_2_g303_42,g_360_3_g303_42)
g303_42_outputFile00_g303_39 = DE_module_Kallisto_Prepare_LimmaVoom.out.g303_42_outputFile00_g303_39
g303_42_postfix10_g303_41 = DE_module_Kallisto_Prepare_LimmaVoom.out.g303_42_postfix10_g303_41
g303_42_outputFile21_g303_41 = DE_module_Kallisto_Prepare_LimmaVoom.out.g303_42_outputFile21_g303_41

g303_42_postfix10_g303_41= g303_42_postfix10_g303_41.ifEmpty("") 


DE_module_Kallisto_Prepare_GSEA_LimmaVoom(g303_42_postfix10_g303_41,g303_42_outputFile21_g303_41,g_396_2_g303_41)
g303_41_outputFile01_g303_39 = DE_module_Kallisto_Prepare_GSEA_LimmaVoom.out.g303_41_outputFile01_g303_39
g303_41_outputFile11 = DE_module_Kallisto_Prepare_GSEA_LimmaVoom.out.g303_41_outputFile11

g303_41_outputFile01_g303_39= g303_41_outputFile01_g303_39.ifEmpty(ch_empty_file_1) 


DE_module_Kallisto_LimmaVoom_Analysis(g303_42_outputFile00_g303_39,g303_41_outputFile01_g303_39)
g303_39_outputDir00 = DE_module_Kallisto_LimmaVoom_Analysis.out.g303_39_outputDir00



DE_module_Salmon_Prepare_DESeq2(g268_47_outputFile00_g304_24,g_295_1_g304_24,g_294_2_g304_24,g_311_3_g304_24)
g304_24_outputFile00_g304_37 = DE_module_Salmon_Prepare_DESeq2.out.g304_24_outputFile00_g304_37
g304_24_postfix10_g304_33 = DE_module_Salmon_Prepare_DESeq2.out.g304_24_postfix10_g304_33
g304_24_outputFile21_g304_33 = DE_module_Salmon_Prepare_DESeq2.out.g304_24_outputFile21_g304_33

g304_24_postfix10_g304_33= g304_24_postfix10_g304_33.ifEmpty("") 


DE_module_Salmon_Prepare_GSEA_DESeq2(g304_24_postfix10_g304_33,g304_24_outputFile21_g304_33,g_397_2_g304_33)
g304_33_outputFile01_g304_37 = DE_module_Salmon_Prepare_GSEA_DESeq2.out.g304_33_outputFile01_g304_37
g304_33_outputFile11 = DE_module_Salmon_Prepare_GSEA_DESeq2.out.g304_33_outputFile11

g304_33_outputFile01_g304_37= g304_33_outputFile01_g304_37.ifEmpty(ch_empty_file_1) 


DE_module_Salmon_DESeq2_Analysis(g304_24_outputFile00_g304_37,g304_33_outputFile01_g304_37)
g304_37_outputDir00 = DE_module_Salmon_DESeq2_Analysis.out.g304_37_outputDir00



DE_module_Salmon_Prepare_LimmaVoom(g268_47_outputFile00_g304_42,g_295_1_g304_42,g_294_2_g304_42,g_361_3_g304_42)
g304_42_outputFile00_g304_39 = DE_module_Salmon_Prepare_LimmaVoom.out.g304_42_outputFile00_g304_39
g304_42_postfix10_g304_41 = DE_module_Salmon_Prepare_LimmaVoom.out.g304_42_postfix10_g304_41
g304_42_outputFile21_g304_41 = DE_module_Salmon_Prepare_LimmaVoom.out.g304_42_outputFile21_g304_41

g304_42_postfix10_g304_41= g304_42_postfix10_g304_41.ifEmpty("") 


DE_module_Salmon_Prepare_GSEA_LimmaVoom(g304_42_postfix10_g304_41,g304_42_outputFile21_g304_41,g_398_2_g304_41)
g304_41_outputFile01_g304_39 = DE_module_Salmon_Prepare_GSEA_LimmaVoom.out.g304_41_outputFile01_g304_39
g304_41_outputFile11 = DE_module_Salmon_Prepare_GSEA_LimmaVoom.out.g304_41_outputFile11

g304_41_outputFile01_g304_39= g304_41_outputFile01_g304_39.ifEmpty(ch_empty_file_1) 


DE_module_Salmon_LimmaVoom_Analysis(g304_42_outputFile00_g304_39,g304_41_outputFile01_g304_39)
g304_39_outputDir00 = DE_module_Salmon_LimmaVoom_Analysis.out.g304_39_outputDir00



DE_module_STAR_featurecounts_Prepare_DESeq2(g276_2_outputFile00_g305_24,g_295_1_g305_24,g_294_2_g305_24,g_308_3_g305_24)
g305_24_outputFile00_g305_37 = DE_module_STAR_featurecounts_Prepare_DESeq2.out.g305_24_outputFile00_g305_37
g305_24_postfix10_g305_33 = DE_module_STAR_featurecounts_Prepare_DESeq2.out.g305_24_postfix10_g305_33
g305_24_outputFile21_g305_33 = DE_module_STAR_featurecounts_Prepare_DESeq2.out.g305_24_outputFile21_g305_33

g305_24_postfix10_g305_33= g305_24_postfix10_g305_33.ifEmpty("") 


DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2(g305_24_postfix10_g305_33,g305_24_outputFile21_g305_33,g_391_2_g305_33)
g305_33_outputFile01_g305_37 = DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.out.g305_33_outputFile01_g305_37
g305_33_outputFile11 = DE_module_STAR_featurecounts_Prepare_GSEA_DESeq2.out.g305_33_outputFile11

g305_33_outputFile01_g305_37= g305_33_outputFile01_g305_37.ifEmpty(ch_empty_file_1) 


DE_module_STAR_featurecounts_DESeq2_Analysis(g305_24_outputFile00_g305_37,g305_33_outputFile01_g305_37)
g305_37_outputDir00 = DE_module_STAR_featurecounts_DESeq2_Analysis.out.g305_37_outputDir00



DE_module_STAR_featurecounts_Prepare_LimmaVoom(g276_2_outputFile00_g305_42,g_295_1_g305_42,g_294_2_g305_42,g_358_3_g305_42)
g305_42_outputFile00_g305_39 = DE_module_STAR_featurecounts_Prepare_LimmaVoom.out.g305_42_outputFile00_g305_39
g305_42_postfix10_g305_41 = DE_module_STAR_featurecounts_Prepare_LimmaVoom.out.g305_42_postfix10_g305_41
g305_42_outputFile21_g305_41 = DE_module_STAR_featurecounts_Prepare_LimmaVoom.out.g305_42_outputFile21_g305_41

g305_42_postfix10_g305_41= g305_42_postfix10_g305_41.ifEmpty("") 


DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom(g305_42_postfix10_g305_41,g305_42_outputFile21_g305_41,g_392_2_g305_41)
g305_41_outputFile01_g305_39 = DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.out.g305_41_outputFile01_g305_39
g305_41_outputFile11 = DE_module_STAR_featurecounts_Prepare_GSEA_LimmaVoom.out.g305_41_outputFile11

g305_41_outputFile01_g305_39= g305_41_outputFile01_g305_39.ifEmpty(ch_empty_file_1) 


DE_module_STAR_featurecounts_LimmaVoom_Analysis(g305_42_outputFile00_g305_39,g305_41_outputFile01_g305_39)
g305_39_outputDir00 = DE_module_STAR_featurecounts_LimmaVoom_Analysis.out.g305_39_outputDir00



DE_module_HISAT2_featurecounts_Prepare_DESeq2(g280_2_outputFile00_g306_24,g_295_1_g306_24,g_294_2_g306_24,g_307_3_g306_24)
g306_24_outputFile00_g306_37 = DE_module_HISAT2_featurecounts_Prepare_DESeq2.out.g306_24_outputFile00_g306_37
g306_24_postfix10_g306_33 = DE_module_HISAT2_featurecounts_Prepare_DESeq2.out.g306_24_postfix10_g306_33
g306_24_outputFile21_g306_33 = DE_module_HISAT2_featurecounts_Prepare_DESeq2.out.g306_24_outputFile21_g306_33

g306_24_postfix10_g306_33= g306_24_postfix10_g306_33.ifEmpty("") 


DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2(g306_24_postfix10_g306_33,g306_24_outputFile21_g306_33,g_389_2_g306_33)
g306_33_outputFile01_g306_37 = DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.out.g306_33_outputFile01_g306_37
g306_33_outputFile11 = DE_module_HISAT2_featurecounts_Prepare_GSEA_DESeq2.out.g306_33_outputFile11

g306_33_outputFile01_g306_37= g306_33_outputFile01_g306_37.ifEmpty(ch_empty_file_1) 


DE_module_HISAT2_featurecounts_DESeq2_Analysis(g306_24_outputFile00_g306_37,g306_33_outputFile01_g306_37)
g306_37_outputDir00 = DE_module_HISAT2_featurecounts_DESeq2_Analysis.out.g306_37_outputDir00



DE_module_HISAT2_featurecounts_Prepare_LimmaVoom(g280_2_outputFile00_g306_42,g_295_1_g306_42,g_294_2_g306_42,g_357_3_g306_42)
g306_42_outputFile00_g306_39 = DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.out.g306_42_outputFile00_g306_39
g306_42_postfix10_g306_41 = DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.out.g306_42_postfix10_g306_41
g306_42_outputFile21_g306_41 = DE_module_HISAT2_featurecounts_Prepare_LimmaVoom.out.g306_42_outputFile21_g306_41

g306_42_postfix10_g306_41= g306_42_postfix10_g306_41.ifEmpty("") 


DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom(g306_42_postfix10_g306_41,g306_42_outputFile21_g306_41,g_390_2_g306_41)
g306_41_outputFile01_g306_39 = DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.out.g306_41_outputFile01_g306_39
g306_41_outputFile11 = DE_module_HISAT2_featurecounts_Prepare_GSEA_LimmaVoom.out.g306_41_outputFile11

g306_41_outputFile01_g306_39= g306_41_outputFile01_g306_39.ifEmpty(ch_empty_file_1) 


DE_module_HISAT2_featurecounts_LimmaVoom_Analysis(g306_42_outputFile00_g306_39,g306_41_outputFile01_g306_39)
g306_39_outputDir00 = DE_module_HISAT2_featurecounts_LimmaVoom_Analysis.out.g306_39_outputDir00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
