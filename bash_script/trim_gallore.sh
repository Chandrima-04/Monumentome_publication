#!/bin/bash
#
# Step 1 of 3: adapter and quality trimming with Trim Galore (paired-end).
#
# One SLURM array task per sample. The sample list is a plain-text file with one
# sample prefix per line; task N processes line N (0-based).
#
# Every path below defaults to the location used for the published analysis on
# the WCM Athena cluster. Override any of them with an environment variable when
# submitting, e.g.:
#   JOB_FILE=samples.txt RAW_DIR=/data/raw TRIM_DIR=/data/trimmed sbatch trim_gallore.sh

#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=20
#SBATCH --time=48:00:00
#SBATCH --mem=8GB
#SBATCH --job-name=Trim-Galore
#SBATCH --array=0-231
#SBATCH --mail-type=FAIL
# Failure e-mails go to the submitting user. To send them elsewhere, add
#   --mail-user=<address>   on the sbatch command line.

# shellcheck source=/dev/null
source ~/.bashrc
# shellcheck source=/dev/null
source activate trim_gallore

# Enabled after conda activation, whose scripts reference unset variables.
set -euo pipefail

JOB_FILE=${JOB_FILE:-/athena/masonlab/scratch/users/chb4004/PhD/monumentome/job}
RAW_DIR=${RAW_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/monumentome/data}
TRIM_DIR=${TRIM_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/trim-gallore}

mapfile -t names < "$JOB_FILE"
SAMPLE_NAME=${names[${SLURM_ARRAY_TASK_ID}]:-}
if [[ -z "$SAMPLE_NAME" ]]; then
    echo "No sample on line ${SLURM_ARRAY_TASK_ID} of $JOB_FILE" >&2
    exit 1
fi

input1=$RAW_DIR/${SAMPLE_NAME}_L004_R1_001.fastq.gz
input2=$RAW_DIR/${SAMPLE_NAME}_L004_R2_001.fastq.gz

ls -ld "$input1" "$input2"

cd "$TRIM_DIR"

trim_galore --paired "$input1" "$input2"

echo "Completed trimming for $SAMPLE_NAME"
