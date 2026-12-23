#!/bin/bash 
#SBATCH -N 1
#SBATCH -p normal
#SBATCH -J pred_d
#SBATCH -o prep_d.txt 
#SBATCH -e prep_d.txt 
#SBATCH -t 48:00:00
#SBATCH -A CCR26037
module load matlab/2023b
matlab -batch 'preprocess_data_for_set_based_architecture;'