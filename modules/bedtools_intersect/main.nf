#!/usr/bin/env nextflow

process BEDTOOLS_INTERSECT {
    label 'process_single'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple path(rep1), path(rep2)

    output:
    path('repr_peaks.bed')

    script:
    """
    bedtools intersect -a ${rep1} -b ${rep2} -u > repr_peaks.bed
    """

    stub:
    """
    touch repr_peaks.bed
    """
}