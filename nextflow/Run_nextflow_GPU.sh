#!/bin/bash
#SBATCH -A naiss2026-4-1741-cpu
#SBATCH -c 2
#SBATCH -t 1-00:00:00
#SBATCH -J nextflow_run
#SBATCH -o nextflow_GPU.out
#SBATCH -e nextflow_GPU.err

 module load buildtool-easybuild/.5.4.2-hpc9f23f9158 Nextflow/25.10.6



export PROJ_DIR="/nobackup/proj/disk/bioinfo-benchmark/personal/epiombo"

# Fail now rather than mid-run if the GPU images are missing
ls -l "${PROJ_DIR}"/containers/gpu_arm64/clara-parabricks_4.8.0-1_arm64.sif \
      "${PROJ_DIR}"/containers/gpu_arm64/ribodetector_0.3.3_cu126_arm64.sif

export NXF_APPTAINER_CACHEDIR=${PROJ_DIR}/containers/nxf_apptainer_cache
export APPTAINER_CACHEDIR=${PROJ_DIR}/containers/apptainer_cache
export NXF_OPTS='-Xms1g -Xmx4g'

nextflow run nf-core/rnaseq \
    -r 3.28.0 \
    -profile apptainer \
    -c nextflow/nextflow.config \
    -c nextflow/gpu.config \
    -params-file nextflow/nf-params_GPU.json \
    -work-dir "${PROJ_DIR}/work_rnaseq" \
    --arrhenius_proj_dir ${PROJ_DIR} \
    -with-trace -with-report report_run_GPU2.html \
    -resume
