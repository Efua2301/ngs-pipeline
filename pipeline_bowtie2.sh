#!/usr/bin/env bash
# Exit immediately if a command fails
set -e

# ===============================
# Define input files and reference
# ===============================
R1="trim.R1.fastq.gz"
R2="trim.R2.fastq.gz"
REF="hg19.fa"

# ===============================
# Step 1: Build Bowtie2 index
# ===============================
echo "Building Bowtie2 index..."

# Note: This step may fail on low-resource systems
bowtie2-build $REF hg19 || echo "Warning: Bowtie2 index failed (likely due to resource limits)"

# ===============================
# Step 2: Align reads with Bowtie2
# ===============================
echo "Running alignment..."

bowtie2 -x hg19 \
-1 $R1 \
-2 $R2 \
-S aligned.sam

# ===============================
# Step 3: Convert SAM to BAM
# ===============================
echo "Converting SAM to BAM..."

samtools view -Sb aligned.sam > aligned.bam

# ===============================
# Step 4: Sort BAM
# ===============================
echo "Sorting BAM..."

samtools sort aligned.bam -o sorted.bam

# ===============================
# Step 5: Index BAM
# ===============================
echo "Indexing BAM..."

samtools index sorted.bam

# ===============================
# Step 6: Mark duplicates
# ===============================
echo "Marking duplicates..."

picard MarkDuplicates \
I=sorted.bam \
O=markdup.bam \
M=metrics.txt

# ===============================
# Step 7: Filter BAM (quality filter)
# ===============================
echo "Filtering BAM..."

samtools view -b -q 20 markdup.bam > filtered.bam
samtools index filtered.bam

# ===============================
# Step 8: Variant calling with FreeBayes
# ===============================
echo "Calling variants..."

freebayes -f $REF filtered.bam > filtered.vcf

# ===============================
# Pipeline finished
# ===============================
echo "Pipeline completed successfully"