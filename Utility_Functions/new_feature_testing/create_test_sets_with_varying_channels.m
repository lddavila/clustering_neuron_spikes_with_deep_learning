function [] = create_test_sets_with_varying_channels(which_recording,number_of_channels,options)
arguments
    which_recording
    number_of_channels
    options.is_local = false;
    options.alternate_output_path = "";
    options.alternate_data_path = "";
end
%% set up paths
home_dir = cd("..");
cd("..");
disp(pwd);
addpath(genpath(fullfile(pwd,"Utility_Functions")));
addpath(genpath(fullfile(pwd,"clustering-master")));
addpath(genpath(fullfile(pwd,"Grading_scripts")));
addpath(genpath(fullfile(pwd,"Neural_Networks/")));
cd(home_dir);
disp("Finished Adding path")

%% set up dir parts and pool
default_dir_parts = ["_600Neuron300SecondRecordingWithLevel","Noise"];
currentPool = gcp('nocreate');
if isempty(currentPool)
    cluster = parcluster("Processes");
    time_start = tic();
    if ~options.is_local
        poolobj = parpool(cluster, 32);
    else
        poolobj = parpool(cluster, 8);
    end
    time_end = toc(time_start);
    fprintf("Starting the parallel pool took %.2f seconds\n",time_end)
end

beginning = which_recording;
the_end = which_recording+0.5;
rng(0);

%% get a config and set the parameters we'll always use
config = spikesort_config();
config.RECORDING_NAME = string(which_recording)+default_dir_parts(1)+string(which_recording)+default_dir_parts(2);
config.use_new_spike_detection = false;
config.use_bandpass = false;
config.use_new_features = true;
config.stop_before_grading = false;
config.which_new_feature = "prominance_and_peak_width_width_over_height";
config.spikesort.which_new_feature = config.which_new_feature;
%% check for alternate set up vars that will be added to the config
if options.alternate_output_path==""
    parent_output_dir = config.parent_save_dir;
else
    parent_output_dir = options.alternate_output_path;
end

if options.alternate_data_path==""
    data_path = fullfile(config.base_file_path,"Data");
else
    data_path = options.alternate_data_path;
end

%% set all the optional parameters as well as the parametrs which depend on them
config.BLIND_PASS_DIR_PRECOMPUTED = fullfile(parent_output_dir,"new_features_subset_"+config.RECORDING_NAME+"_"+string(number_of_channels)+"_ch");
split_fp = split(config.BLIND_PASS_DIR_PRECOMPUTED,filesep);
config.BLIND_PASS_DIR_PRECOMPUTED_ONLY_END = split_fp(end);

config.GT_FP = fullfile(data_path,config.RECORDING_NAME,"ground_truth","ground_truth.mat");
disp("Ground truth filepath");
disp(config.GT_FP);
config.TIMESTAMP_FP = fullfile(data_path,config.RECORDING_NAME,"timestamps","timestamps.mat");
config.DIR_WITH_OG_CHANNEL_RECORDINGS = fullfile(data_path,config.RECORDING_NAME,"recordings_by_channel");
disp("Finished Setting directories")
%% get a new art_tetrode_array and set it in the config
new_tetrode_array = build_channel_configs(number_of_channels,config);
rand_idxs = randperm(size(new_tetrode_array,1),100);
config.ART_TETR_ARRAY = new_tetrode_array(rand_idxs,:);


config.ground_truth_cell_array = importdata(config.GT_FP);
config.spikesort.ground_truth_cell_array = importdata(config.GT_FP);
config.debug_with_ground_truth = false;
config.run_full_clustering = true;
config.percentiles_to_use = 80:-20:20;
%% run the specified recording through the spike-sorter
disp("Running Recording Named");
disp(config.RECORDING_NAME)
startup;
try

    % config.spikesort.fp_to_ch_to_units = "C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir\new_features_subset_10_600Neuron300SecondRecordingWithLevel10Noise_2_ch\DEBUG\table_of_best_rep.mat";
    
    very_beginning_time = tic;
    profile on;
    run_entire_clustering_algorithm_ver_2(config);
    profile off;
    profsave(profile('info'), fullfile(config.BLIND_PASS_DIR_PRECOMPUTED,'profile_results'))
    end_time = toc(very_beginning_time);
    fprintf("Finished running blind pass it took %f seconds\n",end_time)
catch ME
    fprintf(2, getReport(ME, 'extended', 'hyperlinks', 'on'));
end

end