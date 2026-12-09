#!/bin/bash

recording="$1"
channels="$2"

mkdir -p logs

sbatch \
    -o "logs/subset_rec${recording}_ch${channels}_%j.out" \
    -e "logs/subset_rec${recording}_ch${channels}_%j.err" \
    -J "rec_${recording}_ch${channels}" \
    ss_ls6_generic_subset_job.sh -n "$recording" -c "$channels"