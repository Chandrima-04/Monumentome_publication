#!/bin/bash
#
# Step 3 of 3: taxonomic profiling of host-removed reads with MetaPhlAn 4.
#
# Both mates are concatenated and profiled as one single-end FASTQ, which is the
# usual way MetaPhlAn is run on paired-end data. The database is
# mpa_vJan25_CHOCOPhlAnSGB_202503 (see the header of
# input/metaphlan_merged_all_taxa.tsv).
#
# One SLURM array task per sample; task N processes line N (0-based) of the
# sample list. Every path defaults to the location used for the published
# analysis and can be overridden with an environment variable, e.g.:
#   JOB_FILE=samples.txt HOSTFREE_DIR=/data/hostfree PROFILE_DIR=/data/metaphlan \
#     METAPHLAN_DB=/ref/metaphlan_vJan25 sbatch metaphlan4.sh

#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=20
#SBATCH --time=48:00:00
#SBATCH --mem=50GB
#SBATCH --job-name=Metaphlan_4
#SBATCH --array=0-231

# shellcheck source=/dev/null
source ~/.bashrc
# shellcheck source=/dev/null
source activate metaphlan4

# Enabled after conda activation, whose scripts reference unset variables.
set -euo pipefail

JOB_FILE=${JOB_FILE:-/athena/masonlab/scratch/users/chb4004/PhD/monumentome/job}
HOSTFREE_DIR=${HOSTFREE_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/human_read_removal}
PROFILE_DIR=${PROFILE_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/metaphlan4_17082026_alltaxa}
METAPHLAN_DB=${METAPHLAN_DB:-/athena/masonlab/scratch/users/chb4004/databases/metaphlan_vJan25/}
NPROC=${NPROC:-10}

mapfile -t names < "$JOB_FILE"
SAMPLE_NAME=${names[${SLURM_ARRAY_TASK_ID}]:-}
if [[ -z "$SAMPLE_NAME" ]]; then
    echo "No sample on line ${SLURM_ARRAY_TASK_ID} of $JOB_FILE" >&2
    exit 1
fi

input1=$HOSTFREE_DIR/${SAMPLE_NAME}_host_removed_R1.fastq.gz
input2=$HOSTFREE_DIR/${SAMPLE_NAME}_host_removed_R2.fastq.gz

ls -ld "$input1" "$input2"

# Each sample gets a fresh working directory named after it. SAMPLE_NAME is
# checked above, so this never removes PROFILE_DIR itself.
cd "$PROFILE_DIR"
rm -rf -- "$SAMPLE_NAME"
mkdir -p -- "$SAMPLE_NAME"
cd -- "$SAMPLE_NAME"

merged_fastq_gz=merged-${SLURM_ARRAY_TASK_ID}.fastq.gz

zcat "$input1" "$input2" | gzip -c > "$merged_fastq_gz"

metaphlan --input_type fastq --bowtie2db "$METAPHLAN_DB" --nproc "$NPROC" \
    "$merged_fastq_gz" "${SAMPLE_NAME}.tsv"

echo "Completed profiling for $SAMPLE_NAME"
