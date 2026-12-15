# Project template
This is the project to test GPU options for the nf-core rna-seq pipeline on Arrhenius


## Setup

```{bash}
ln -s /nobackup/proj/disk/bioinfo-benchmark/personal/epiombo ./data
```

## Build the containers

```{bash}
sbatch pipeline/build_gpu_containers.sh
```

## Run the pipeline with CPUs or GPUs

```{bash}
sbatch nextflow/Run_nextflow_CPU.sh
sbatch nextflow/Run_nextflow_GPU.sh
```
