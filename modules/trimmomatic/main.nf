#!/usr/bin/env nextflow

process TRIM {
    label 'process_single'
    container 'ghcr.io/bf528/trimmomatic:latest'
    publishDir params.outdir, mode: 'copy'
    
    input:
    tuple val(sample_id), path(read)
    path(adapters)

    output:
    tuple val(sample_id), path("*_trimmed.fastq.gz"), emit: trimmed_reads
    tuple val(sample_id), path("*.log"), emit: log

    shell:
    """
    trimmomatic SE \\
    ${read} \\
    ${sample_id}_trimmed.fastq.gz \\
    ILLUMINACLIP:${adapters}:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 \\
    2>${sample_id}.trim_out.log
    """

    stub:
    """
    touch ${sample_id}_trimmed.fastq.gz
    touch ${sample_id}.trim_out.log
    """
}
