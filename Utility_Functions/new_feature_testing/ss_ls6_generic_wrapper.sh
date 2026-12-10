#!/bin/bash

recording="$1"
channels="$2"

mkdir -p logs

sbatch \
    -o "logs/subset_rec${recording}_ch${channels}.txt" \
    -e "logs/subset_rec${recording}_ch${channels}.txt" \
    -J "Rec${recording}Ch${channels}" \
    ss_ls6_generic_subset_job.sh -n "$recording" -c "$channels"