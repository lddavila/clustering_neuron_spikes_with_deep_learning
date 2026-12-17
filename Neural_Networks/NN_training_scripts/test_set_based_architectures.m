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

%% load 2 channel rec 1
bp_rec_1_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_1_600Neuron300SecondRecordingWithLevel1Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_1_2_ch = bp_rec_1_2_ch.data_to_save;
bp_rec_1_2_ch.fp_to_aligned = strrep(bp_rec_1_2_ch.fp_to_aligned,"/","\");
bp_rec_1_2_ch.fp_to_aligned = strrep(bp_rec_1_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_1_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");


%% load 2 channel rec 2
bp_rec_2_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_2_600Neuron300SecondRecordingWithLevel2Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_2_2_ch = bp_rec_2_2_ch.data_to_save;
bp_rec_2_2_ch.fp_to_aligned = strrep(bp_rec_2_2_ch.fp_to_aligned,"/","\");
bp_rec_2_2_ch.fp_to_aligned = strrep(bp_rec_2_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_2_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");


%% load 2 channel rec 8
bp_rec_8_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_8_600Neuron300SecondRecordingWithLevel8Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_8_2_ch = bp_rec_8_2_ch.data_to_save;
bp_rec_8_2_ch.fp_to_aligned = strrep(bp_rec_8_2_ch.fp_to_aligned,"/","\");
bp_rec_8_2_ch.fp_to_aligned = strrep(bp_rec_8_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_8_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
%% load 2 channel rec 4
bp_rec_4_2_ch = load("F:\subset_recording_spike_sorter_output\new_features_subset_8_600Neuron300SecondRecordingWithLevel8Noise_2_ch\prominance_and_peak_width_width_over_height\blind_pass_table.mat");
bp_rec_4_2_ch = bp_rec_4_2_ch.data_to_save;
bp_rec_4_2_ch.fp_to_aligned = strrep(bp_rec_4_2_ch.fp_to_aligned,"/","\");
bp_rec_4_2_ch.fp_to_aligned = strrep(bp_rec_4_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");
bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_rec_4_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\subset_recording_spike_sorter_output");

%% concatenate all the data
in_common = bp_rec_2_2_ch.Properties.VariableNames;
blind_pass_table = [bp_rec_1_2_ch;bp_rec_2_2_ch;bp_2_ch(:,in_common);bp_rec_4_2_ch];

%% run the training for the mean only set neural network
clc;
train_nn_with_set_based_architecture("blind_pass_table",bp_2_ch,"is_local",true)
%% run the training for the mean + std set neural network
clc;
cell_array_of_waveforms = train_nn_with_set_based_architecture_with_std("blind_pass_table",bp_2_ch,"is_local",true);

%% run the generic set neural network
train_nn_with_set_based_architecture_generic("blind_pass_table",blind_pass_table,"is_local",true,"dir_to_save_things_to",save_dir);
%% try with 2 features
clc;
train_nn_with_set_based_architecture_generic("blind_pass_table",blind_pass_table, ...
    "is_local",true, ...
    "dir_to_save_things_to",save_dir, ...
    "which_features_to_encode",["waveforms","std of encoded waveforms"], ...
    "features_to_normalize",[1,0],"encode_or_raw",[1,0]);

%% test as though on cluster
clc;
train_nn_with_set_based_architecture_generic(...
    "dir_to_save_things_to",save_dir, ...
    "which_features_to_encode",["waveforms","std of encoded waveforms"], ...
    "features_to_normalize",[1,0],"encode_or_raw",[1,0]);
%% now process individual clusters through rhoNet
true_accuracies = cell2mat(cell_array_of_accuracies) ./ 100; %scale between 0 and 1
loss = zeros(length(cell_array_of_sizes),1);
predictions = zeros(length(cell_array_of_wf),1);
for i=1:length(cell_array_of_wf)
    X = cell_array_of_wf{i}.';
    dlX = dlarray(X,'CB');%convert to dlarray
    Z = forward(phiNet,dlX); %deconvolutes the waveforms to the embeddings
    z_mean = mean(Z,2);%aggregate the waveform embeddings
    n_feature = dlarray(single(log1p(size(X,2))),'CB'); %add cluster size
    cluster_representation = [z_mean;n_feature];%build the cluste represenation
    prediction = forward(rhoNet,cluster_representation);
    predictions(i) = extractdata(prediction);
    loss(i) =  (true_accuracies(i) - predictions(i))^2;
end