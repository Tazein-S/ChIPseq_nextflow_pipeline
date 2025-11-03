#!/usr/bin/env nextflow

process POS2BED {
    label 'process_single'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: "copy"

    input:
    tuple val(rep_name), path(homer_peaks)

    output:
    path("${homer_peaks.baseName}.bed")

    script:
    """
    pos2bed.pl ${homer_peaks} > ${homer_peaks.baseName}.bed
    """

    stub:
    """
    touch ${homer_peaks.baseName}.bed
    """
}


