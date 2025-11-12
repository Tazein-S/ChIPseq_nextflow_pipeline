#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_high'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: "copy"

    input:
    tuple val(sample_id), path(bigwigs)
    val (window)
    path(bed)

    output:
    tuple val(sample_id), path("${sample_id}_matrix.gz")

    script:
    """
    computeMatrix scale-regions \
        -S ${bigwigs.join(' ')} \
        -R ${bed} \
        --beforeRegionStartLength ${window} \
        --regionBodyLength ${window} \
        --afterRegionStartLength ${window} \
        -o ${sample_id}_matrix.gz
    """

    stub:
    """
    touch ${sample_id}_matrix.gz
    """
}