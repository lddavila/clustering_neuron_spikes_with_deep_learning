#!/bin/bash 
#SBATCH -N 1
#SBATCH -p normal
#SBATCH -J 2_ch_sub
#SBATCH -o set_based.txt 
#SBATCH -e set_based.txt 
#SBATCH -t 48:00:00
#SBATCH -A CCR26037
module load matlab/2023b
matlab -batch "train_nn_with_set_based_architecture_generic('dir_to_save_things_to','/scratch/10595/lddavila/clustering_neuron_spikes_with_deep_learning/Default_Results_Dir/set_based_experiment_folder', ...
    'which_features_to_encode',['waveforms','std of encoded waveforms'], ...
    'features_to_normalize',[1,0],'encode_or_raw',[1,0]);"