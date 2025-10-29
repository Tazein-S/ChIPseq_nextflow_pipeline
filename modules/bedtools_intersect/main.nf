#!/usr/bin/env nextflow

process BEDTOOLS_INTERSECT {
    label 'process_single'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir params.outdir, mode: 'copy'


    
    

    stub:
    """
    touch repr_peaks.bed
    """
}