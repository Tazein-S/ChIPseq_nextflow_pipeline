#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode: "copy"

    input: 
    path(remove_filtered_bed)
    path(genome)

    output: 
    path "motifs"

    script:
    """
    mkdir motifs

    findMotifsGenome.pl ${remove_filtered_bed} ${genome} motifs \
    -size 200 \
    -mask \
    -p ${task.cpus} \
    -len 8,10,12

    """

    stub:
    """
    mkdir motifs
    """
}


