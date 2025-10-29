#!/usr/bin/env nextflow

process FASTQC {
    label 'process_low'
    container 'ghcr.io/bf528/fastqc:latest'
    publishDir params.outdir, mode: "copy"
    
    input:
    tuple val(name), path(reads)

    output:
    tuple val(name), path('*.html'), emit: html
    tuple val(name), path('*.zip'), emit: zip

    script:
    """
    fastqc -t $task.cpus $reads
    """

    stub:
    """
    touch ${name}_fastqc.html
    touch ${name}_fastqc.zip
    """

}

