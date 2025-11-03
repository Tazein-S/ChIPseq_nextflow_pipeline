// Include your modules here
include { FASTQC } from './modules/fastqc'
include { TRIM } from './modules/trimmomatic'
include { BOWTIE2_BUILD } from './modules/bowtie2_build'
include { BOWTIE2_ALIGN } from './modules/bowtie2_align'
include { SAMTOOLS_SORT } from './modules/samtools_sort'
include { SAMTOOLS_IDX } from './modules/samtools_idx'
include { SAMTOOLS_FLAGSTAT } from './modules/samtools_flagstat'
include { MULTIQC } from './modules/multiqc'
include { BAMCOVERAGE } from './modules/deeptools_bamcoverage'
include { MULTIBWSUMMARY } from './modules/deeptools_multibwsummary'
include { PLOTCORRELATION } from './modules/deeptools_plotcorrelation'

workflow {

    //Here we construct the initial channels we need
    
    Channel.fromPath(params.subsampled_samplesheet)
    | splitCsv( header: true )
    | map{ row -> tuple(row.name, file(row.path)) }
    | set { read_ch }

    adapters_ch = Channel.value(params.adapter_fa)

    FASTQC(read_ch)

    TRIM(read_ch,adapters_ch)

    ///trim_ch = TRIM.out.trimmed_reads
    //.view()

    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(TRIM.out.trimmed_reads, BOWTIE2_BUILD.out.index, BOWTIE2_BUILD.out.name) 

    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out.bam) ///This calculates alignment stats

    SAMTOOLS_SORT(BOWTIE2_ALIGN.out.bam)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out)
    
    multiqc_ch = FASTQC.out.zip
    .mix(TRIM.out.log)
    .mix(SAMTOOLS_FLAGSTAT.out.flagstat)
    .map { tuple -> tuple[1] }          // extract the file from the tuple
    .collect()
    .map { files -> files.flatten() }   // flatten nested lists into a single list

    MULTIQC(multiqc_ch)

    BAMCOVERAGE(SAMTOOLS_IDX.out)   

    bigwig_ch = BAMCOVERAGE.out.bigwig
    .map { tuple -> tuple[1] }          // extract the file from the tuple
    .collect()
    //.view()

    MULTIBWSUMMARY(bigwig_ch)

    ///corrtype is spearman, explain in notebook
    PLOTCORRELATION(MULTIBWSUMMARY.out, params.corrtype)


}