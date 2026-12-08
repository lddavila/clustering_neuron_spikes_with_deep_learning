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
%% run the training for the mean only set neural network
clc;
train_nn_with_set_based_architecture("blind_pass_table",bp_2_ch,"is_local",true)
%% run the training for the mean + std set neural network
clc;
cell_array_of_waveforms = train_nn_with_set_based_architecture_with_std("blind_pass_table",bp_2_ch,"is_local",true);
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