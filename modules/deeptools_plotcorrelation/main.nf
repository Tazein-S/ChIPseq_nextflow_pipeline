#!/usr/bin/env nextflow

process PLOTCORRELATION {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode: "copy"

    input:
    path(npz_files)
    val(corrtype)

    output:
    path('correlation_plot.png')

    script: 
    """
    plotCorrelation \
        --corData ${npz_files} \
        --corMethod ${corrtype} \
        --whatToPlot heatmap \
        --plotNumbers \
        --removeOutliers \
        --colorMap RdYlBu \
        --plotFile correlation_plot.png
    """

    stub:
    """
    touch correlation_plot.png
    """
}






