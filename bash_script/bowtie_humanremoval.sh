#!/bin/bash
#
# Step 2 of 3: remove human reads by mapping to GRCh38 (no-alt analysis set)
# with Bowtie2 and keeping only pairs where neither mate maps.
#
# One SLURM array task per sample; task N processes line N (0-based) of the
# sample list. Every path defaults to the location used for the published
# analysis and can be overridden with an environment variable, e.g.:
#   JOB_FILE=samples.txt TRIM_DIR=/data/trimmed HOSTFREE_DIR=/data/hostfree \
#     BOWTIE2_INDEX=/ref/GRCh38_noalt_as/GRCh38_noalt_as sbatch bowtie_humanremoval.sh
#
# The array range covers the 232 samples of the published run, like the other
# two steps. Override it with --array on the sbatch command line for a subset.

#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=8
#SBATCH --time=48:00:00
#SBATCH --mem=16GB
#SBATCH --job-name=Bowtie2-Mapping
#SBATCH --array=0-231

# shellcheck source=/dev/null
source ~/.bashrc
# shellcheck source=/dev/null
source activate bowtie

# Enabled after conda activation, whose scripts reference unset variables.
set -euo pipefail

JOB_FILE=${JOB_FILE:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/human_read_removal/job}
BOWTIE2_INDEX=${BOWTIE2_INDEX:-/athena/masonlab/scratch/users/chb4004/PhD/database/bowtie2_human/GRCh38_noalt_as/GRCh38_noalt_as}
TRIM_DIR=${TRIM_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/trim-gallore}
HOSTFREE_DIR=${HOSTFREE_DIR:-/athena/masonlab/scratch/users/chb4004/PhD/bgc_datasets/monumentome/human_read_removal}
THREADS=${SLURM_CPUS_PER_TASK:-8}

mapfile -t names < "$JOB_FILE"
SAMPLE_NAME=${names[${SLURM_ARRAY_TASK_ID}]:-}
if [[ -z "$SAMPLE_NAME" ]]; then
    echo "No sample on line ${SLURM_ARRAY_TASK_ID} of $JOB_FILE" >&2
    exit 1
fi

# Trim Galore output names for the paired reads.
R1=$TRIM_DIR/${SAMPLE_NAME}_L004_R1_001_val_1.fq.gz
R2=$TRIM_DIR/${SAMPLE_NAME}_L004_R2_001_val_2.fq.gz

ls -ld "$R1" "$R2"

cd "$HOSTFREE_DIR"
prefix=$HOSTFREE_DIR/$SAMPLE_NAME

# Step 1: Bowtie2 mapping (aligned and unaligned reads are both kept in the SAM).
bowtie2 -p "$THREADS" -x "$BOWTIE2_INDEX" \
    -1 "$R1" \
    -2 "$R2" \
    -S "${prefix}_mapped_and_unmapped.sam"

# Step 2: SAM to BAM.
samtools view -bS "${prefix}_mapped_and_unmapped.sam" > "${prefix}_mapped_and_unmapped.bam"
rm "${prefix}_mapped_and_unmapped.sam"

# Step 3: keep pairs where both mates are unmapped (-f 12), excluding secondary
# alignments (-F 256).
samtools view -b -f 12 -F 256 "${prefix}_mapped_and_unmapped.bam" > "${prefix}_bothReadsUnmapped.bam"

# Step 4: sort by read name so mates are adjacent for FASTQ export.
samtools sort -n -m 5G -@ 2 "${prefix}_bothReadsUnmapped.bam" -o "${prefix}_bothReadsUnmapped_sorted.bam"

# Step 5: BAM back to paired FASTQ.
samtools fastq -@ "$THREADS" "${prefix}_bothReadsUnmapped_sorted.bam" \
    -1 "${prefix}_host_removed_R1.fastq.gz" \
    -2 "${prefix}_host_removed_R2.fastq.gz" \
    -0 /dev/null -s /dev/null -n

echo "Completed processing for $SAMPLE_NAME"
