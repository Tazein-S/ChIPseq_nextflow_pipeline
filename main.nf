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
include { TAGDIR } from './modules/homer_maketagdir'
include { FINDPEAKS } from './modules/homer_findpeaks'
include { POS2BED } from './modules/homer_pos2bed'
include { BEDTOOLS_INTERSECT } from './modules/bedtools_intersect'
include { BEDTOOLS_REMOVE } from './modules/bedtools_remove'
include { ANNOTATE } from './modules/homer_annotatepeaks'
include { COMPUTEMATRIX } from './modules/deeptools_computematrix'
include { PLOTPROFILE } from './modules/deeptools_plotprofile'
include { FIND_MOTIFS_GENOME } from './modules/homer_findmotifsgenome'


workflow {

    Channel.fromPath(params.samplesheet)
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

    tagdir_ch = TAGDIR(BOWTIE2_ALIGN.out.bam)

    ip_ch = tagdir_ch
        .filter { it.name.startsWith('IP_') }
        .map {tagdir_ch ->
            def rep_id = tagdir_ch.name.split('_')[1]
            tuple(rep_id, tagdir_ch)
        }

    input_ch = tagdir_ch
    .filter { it.name.startsWith('INPUT_') }
    .map {tagdir_ch ->
        def rep_id = tagdir_ch.name.split('_')[1]
        tuple(rep_id, tagdir_ch)
    }

    /// Making the paired_ch (combine IP and INPUT)
    paired_ch = ip_ch.join(input_ch)

    FINDPEAKS(paired_ch)

    bed_ch = POS2BED(FINDPEAKS.out)
    .collect()

    ///In your created notebook, please provide a quick statement on how you chose to come up with a consensus set of peaks.
    BEDTOOLS_INTERSECT(bed_ch)

    BEDTOOLS_REMOVE(BEDTOOLS_INTERSECT.out,params.blacklist)

    ANNOTATE(BEDTOOLS_REMOVE.out,params.genome,params.gtf)

    matrix_ch = BAMCOVERAGE.out.bigwig
    .filter { sample_id, bigwig_file -> sample_id.startsWith('IP') }
    .groupTuple() 
    //.view()

    COMPUTEMATRIX(matrix_ch,params.window,params.ucsc_genes)

    compute_ch = COMPUTEMATRIX.out
    //.view()

    PLOTPROFILE(compute_ch)

    FIND_MOTIFS_GENOME(BEDTOOLS_REMOVE.out.bed, params.genome)


}