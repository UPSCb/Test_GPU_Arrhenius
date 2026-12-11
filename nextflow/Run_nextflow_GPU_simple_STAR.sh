#!/bin/bash
#SBATCH -A naiss2026-4-1741-cpu
#SBATCH -c 2
#SBATCH -t 1-00:00:00
#SBATCH -J nextflow_run
#SBATCH -o nextflow_GPU_simple_Ribodetector.out
#SBATCH -e nextflow_GPU_simple_Ribodetector.err

 module load buildtool-easybuild/.5.4.2-hpc9f23f9158 Nextflow/25.10.6



export PROJ_DIR="/nobackup/proj/disk/bioinfo-benchmark/personal/epiombo"



export NXF_OPTS='-Xms1g -Xmx4g'

nextflow run nf-core/rnaseq \
    -r 3.28.0 \
    -profile apptainer \
    -c nextflow/nextflow.config \
    -params-file nextflow/nf-params_GPU.json \
    -work-dir "${PROJ_DIR}/work_rnaseq" \
    --arrhenius_proj_dir ${PROJ_DIR} \
    --outdir data/results_GPU_simple_STAR \
    --ribo_removal_tool  sortmerna \
    --use_gpu_ribodetector false \
    -resume


