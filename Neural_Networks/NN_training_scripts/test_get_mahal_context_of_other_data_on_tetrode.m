%% set up enviornment
[config,save_dir] = set_up_paths(2,"get_config",true,"create_dir_to_save_things_to",true,"name_of_dir_to_save_things_to","test_get_mahal_context_of_other_data_on_tetrode","overwrite_on_exist",true);

%% load 2 channel rec 10
bp_2_ch = load(fullfile(config.base_file_path, "Data","data_for_poster_figs","blind_pass_table_2_ch.mat"));
bp_2_ch = bp_2_ch.data_to_save;
% load the ground truth
ground_truth_cell_array = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","ground_truth.mat"));
% for local use only
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"/","\");
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");

%% load 2 channel rec 1
bp_rec_1_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_1_600Neuron300SecondRecordingWithLevel1Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
%% load 2 channel rec 2
bp_rec_2_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_2_600Neuron300SecondRecordingWithLevel2Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
%% slice the table by aligned
slice_table = slice_table_for_parallel_processing(bp_2_ch,"fp_to_aligned");
%% get a sample
current_data = slice_table{1};
%% specify a compare cluster
compare_cluster = current_data(1,:);

%% other data
context_data = current_data(2:end,:);

%% load the aligned file
aligned = load(current_data{1,"fp_to_aligned"});
aligned = aligned.data_to_save;
%% get context data
clc;
rng(0);
[sampled_unclustered_wf,sampled_other_clust_wfs] = get_mahal_context_of_other_data_on_tetrode(aligned,compare_cluster{1,"cluster_idx"}{1},context_data.cluster_idx);
