#!/usr/bin/env nextflow

process FINDPEAKS {
    label 'process_high'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: "copy"

    input: 
    tuple val(rep_name), path(ip), path(input)

    output: 
    tuple val(rep_name), path("${rep_name}_peaks.txt")

    script: 
    """
    findPeaks ${ip} -i ${input} -style factor -o ${rep_name}_peaks.txt
    """

    stub:
    """
    touch ${rep_name}_peaks.txt
    """
}


