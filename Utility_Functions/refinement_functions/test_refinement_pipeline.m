% set up enviornment
[config,figure_dir] = set_up_figure_creation("name_of_calling_file","test_refinement_pipeline");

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

%%
bp_2_ch = add_highest_amplitude_channel_col(bp_2_ch,config);
% filter down to "bad" examples to display how we can improve them
only_bad = bp_2_ch(bp_2_ch.accuracy>50,:);
timestamps = importdata("C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Data\1_600Neuron300SecondRecordingWithLevel1Noise\timestamps\timestamps.mat");
config.DIR_WITH_OG_CHANNEL_RECORDINGS = "C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Data\10_600Neuron300SecondRecordingWithLevel10Noise\recordings_by_channel";

%%
config.GT_FP = "C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Data\data_for_poster_figs\ground_truth.mat";
config.TIMESTAMP_FP = "C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Data\1_600Neuron300SecondRecordingWithLevel1Noise\timestamps\timestamps.mat";
config.ground_truth_cell_array = importdata(config.GT_FP);
config.has_ground_truth = true;
config.debug_with_ground_truth = true;
%% slice the table
sliced_bp_table = slice_table_for_parallel_processing(bp_2_ch,"fp_to_aligned");
%% load temp aligned
current_data = sliced_bp_table{1};
%%
clc;
close all;
main_refinement_function(current_data(1,:),config,"use_parallel",false)