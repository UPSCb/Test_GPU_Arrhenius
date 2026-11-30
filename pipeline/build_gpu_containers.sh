#!/bin/bash -l
#SBATCH -A naiss2026-4-1741-gpu
#SBATCH -p gpu
#SBATCH --gpus=1
#SBATCH -t 02:00:00
#SBATCH -J build_gpu_sif
#SBATCH -o build_containers.log
#
# Builds the aarch64 (GH200) images used by PARABRICKS_RNA_FQ2BAM and RIBODETECTOR.
# MUST run on the GPU partition, either:
#   interactive -A naissXXXX-X-XX-gpu --partition gpu --gpus 1 -t 02:00:00
#   bash build_gpu_containers.sh
# or:
#   sbatch build_gpu_containers.sh
set -euo pipefail

# ---- edit -------------------------------------------------------------------
PROJ_DIR="/nobackup/proj/disk/bioinfo-benchmark/personal/epiombo"                      # NOT under $HOME
DEF_FILE=nextflow/ribodetector_gpu_arm64.def
# -----------------------------------------------------------------------------

SIF_DIR=${PROJ_DIR}/containers/gpu_arm64
PB_SIF=${SIF_DIR}/clara-parabricks_4.8.0-1_arm64.sif
RD_SIF=${SIF_DIR}/ribodetector_0.3.3_cu126_arm64.sif

if [[ "$(uname -m)" != "aarch64" ]]; then
    echo "ERROR: this is $(uname -m); run on the gpu partition (aarch64)." >&2
    exit 1
fi

mkdir -p "${SIF_DIR}" "${PROJ_DIR}/containers/apptainer_cache"
# Keep layer cache out of the 30 GiB home quota; build scratch on node-local disk
# (if /tmp is too small, point APPTAINER_TMPDIR to project storage instead)
export APPTAINER_CACHEDIR=${PROJ_DIR}/containers/apptainer_cache
export APPTAINER_TMPDIR=${PROJ_DIR}/temp
mkdir -p "${APPTAINER_TMPDIR}"

# 1) Parabricks: NVIDIA's image is multi-arch, so pulling on an aarch64 node gives the arm64 variant
apptainer pull --force "${PB_SIF}" docker://nvcr.io/nvidia/clara/clara-parabricks:4.8.0-1

# 2) RiboDetector: no aarch64 CUDA image upstream, so build one
apptainer build --force "${RD_SIF}" "${DEF_FILE}"

# ---- smoke tests (need the GPU allocation) ----------------------------------
echo "== Parabricks =="
apptainer exec "${PB_SIF}" uname -m                   # expect aarch64
apptainer exec --nv "${PB_SIF}" nvidia-smi -L
apptainer exec --nv "${PB_SIF}" pbrun version

echo "== RiboDetector =="
apptainer exec "${RD_SIF}" uname -m                   # expect aarch64
apptainer exec --nv "${RD_SIF}" ribodetector --version
apptainer exec --nv "${RD_SIF}" python -c "import torch; \
print('torch', torch.__version__, '| CUDA', torch.version.cuda, '| GPU ok:', torch.cuda.is_available()); \
print('device:', torch.cuda.get_device_name(0)); \
print('archs :', torch.cuda.get_arch_list())"       # expect GPU ok: True and sm_90 in archs


echo "Done. Images in ${SIF_DIR}:"
ls -lh "${SIF_DIR}"
