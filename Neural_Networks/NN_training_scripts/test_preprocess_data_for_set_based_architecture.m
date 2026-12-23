%% set up enviornment
[config,save_dir] = set_up_paths(2,"get_config",true,"create_dir_to_save_things_to",true,"name_of_dir_to_save_things_to","test_set_based_architectures","overwrite_on_exist",true);

% load data
bp_2_ch = load(fullfile(config.base_file_path, "Data","data_for_poster_figs","blind_pass_table_2_ch.mat"));
bp_2_ch = bp_2_ch.data_to_save;
% load the ground truth
ground_truth_cell_array = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","ground_truth.mat"));
% for local use only
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"/","\");
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");
bp_2_ch.rec_label = repelem("2_ch_rec_10",height(bp_2_ch),1);
%% load 2 channel rec 1
bp_rec_1_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_1_600Neuron300SecondRecordingWithLevel1Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_1_2_ch = bp_rec_1_2_ch.data_to_save;
bp_rec_1_2_ch.fp_to_aligned = strrep(bp_rec_1_2_ch.fp_to_aligned,"/","\");
bp_rec_1_2_ch.fp_to_aligned = strrep(bp_rec_1_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");

bp_rec_1_2_ch.rec_label = repelem("2_ch_rec_1",height(bp_rec_1_2_ch),1);
%% load 2 channel rec 2
bp_rec_2_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_2_600Neuron300SecondRecordingWithLevel2Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_2_2_ch = bp_rec_2_2_ch.data_to_save;
bp_rec_2_2_ch.fp_to_aligned = strrep(bp_rec_2_2_ch.fp_to_aligned,"/","\");
bp_rec_2_2_ch.fp_to_aligned = strrep(bp_rec_2_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_2_2_ch.rec_label = repelem("2_ch_rec_2",height(bp_rec_2_2_ch),1);

%% load 2 channel rec 8
bp_rec_8_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_8_600Neuron300SecondRecordingWithLevel8Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_8_2_ch = bp_rec_8_2_ch.data_to_save;
bp_rec_8_2_ch.fp_to_aligned = strrep(bp_rec_8_2_ch.fp_to_aligned,"/","\");
bp_rec_8_2_ch.fp_to_aligned = strrep(bp_rec_8_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_8_2_ch.rec_label = repelem("2_ch_rec_8",height(bp_rec_8_2_ch),1);
%% load 2 channel rec 4
bp_rec_4_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_8_600Neuron300SecondRecordingWithLevel8Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_4_2_ch = bp_rec_4_2_ch.data_to_save;
bp_rec_4_2_ch.fp_to_aligned = strrep(bp_rec_4_2_ch.fp_to_aligned,"/","\");
bp_rec_4_2_ch.fp_to_aligned = strrep(bp_rec_4_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_4_2_ch.rec_label = repelem("2_ch_rec_4",height(bp_rec_4_2_ch),1);
%% concatenate all the data
in_common = string(bp_rec_2_2_ch.Properties.VariableNames);
blind_pass_table = [bp_rec_1_2_ch;bp_rec_2_2_ch;bp_2_ch(:,in_common);bp_rec_4_2_ch];

%% 
clc;
preprocess_data_for_set_based_architecture("blind_pass_table",blind_pass_table,"alternate_parent_save_dir","F:\")