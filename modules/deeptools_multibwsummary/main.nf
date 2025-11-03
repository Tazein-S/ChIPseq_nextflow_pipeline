#!/usr/bin/env nextflow

process MULTIBWSUMMARY {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: "copy"

    input:
    path (bigwigs)

    output:
    path "bw_all.npz"

    script:
    """
    multiBigwigSummary bins \
        --bwfiles ${bigwigs.join(' ')} \
        --outFileName bw_all.npz
    """


    stub:
    """
    touch bw_all.npz
    """
}