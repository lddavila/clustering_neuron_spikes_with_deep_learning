function [] = train_nn_with_set_based_architecture_generic(options)
arguments
    options.blind_pass_table = [];
    options.waveform_data = [];
    options.is_local = false;
    options.which_features_to_encode = ["waveforms"];
    options.encode_or_raw = []; %feature needs an encoder = 1; pass feature raw to target predictor = 0;
    options.dir_to_save_things_to = "";
    options.target = "accuracy"; %by default it should be accuracy but we could also try tp, fp, fn which could also be very helpful to have a predictor for
    options.discretize_bins = [0, 100, 500, 1000, 2000, Inf];
    options.features_to_normalize = []; %should be the same length as options.which_features_to_encode, where a 1 indicates the feature SHOULD be normalized and 0 indicates a feature SHOULD NOT BE NORMALIZED
    options.aggregation_method = "mean";
end



    function [simple_output] = run_on_all_train_test_val(train,val,test,fcn,varargin)
        simpler_array = {train,val,test};
        simple_output = cell(length(simpler_array),1);
        for k=1:length(simpler_array)
            simple_output{k} = fcn(simpler_array{k},varargin{:});
        end
    end


all_feat = options.which_features_to_encode;
if isempty(options.features_to_normalize)
    options.features_to_normalize = zeros(1,length(all_feat));
end

%% set up paths
home_dir = cd("..");
cd("..");
addpath(genpath(fullfile(pwd,"Neural_Networks/")));
addpath(genpath(fullfile(pwd,"Grading_scripts")));
addpath(genpath(fullfile(pwd,"clustering-master")));
addpath(genpath(fullfile(pwd,"Utility_Functions")));
cd(home_dir);
config = spikesort_config();


%% set up a save dir

all_existing_experiment_folders = struct2table(dir(options.dir_to_save_things_to));
all_existing_experiment_folders = all_existing_experiment_folders(all_existing_experiment_folders.isdir & string(all_existing_experiment_folders.name)~= "." & string(all_existing_experiment_folders.name)~="..",:);
if isempty(all_existing_experiment_folders)
    experiment_name = "experiment_1";
else
    all_existing_files_split_name = split(string(all_existing_experiment_folders.name),"_",2);
    all_existing_experiment_folders.experiment_number = str2double(all_existing_files_split_name(:,end));
    all_existing_experiment_folders = sortrows(all_existing_experiment_folders,"experiment_number","descend");
    last_experiment_number = all_existing_experiment_folders{1,"experiment_number"};
    all_files_in_last_experiment = struct2table(dir(string(all_existing_experiment_folders{1,"name"})));
    all_files_in_last_experiment(string(all_files_in_last_experiment.name)== "." & string(all_files_in_last_experiment.name)=="..",:) = [];
    if isempty(all_files_in_last_experiment) || ~ismember("completed.txt",string(all_files_in_last_experiment.name))
        experiment_name = "experiment_" + string(last_experiment_number);
    else
        experiment_name = "experiment_" + string(last_experiment_number+1);
    end

end
save_dir = create_a_file_if_it_doesnt_exist_and_ret_abs_path(fullfile(options.dir_to_save_things_to,experiment_name));

%% set up some vital structs which we'll populate downstream
cell_array_of_encoders = cell(length(options.which_features_to_encode),1);
cell_array_of_data_to_encode = cell(length(options.which_features_to_encode),1);

%% take use the provided blind pass table if available otherwise load and concatenate bp tables
disp("About to load blind pass table")
blind_pass_table = assemble_bp_table_for_set_based_models("blind_pass_table",options.blind_pass_table,"is_local",options.is_local,"config",config);
table_vars = string(blind_pass_table.Properties.VariableNames);
if ~ismember("cluster_size",table_vars)
    blind_pass_table = get_cluster_size(blind_pass_table);
    table_vars = string(blind_pass_table.Properties.VariableNames);
end
disp("Finished loading blind pass table")
%% split the table into training/validating/testing data
if options.target == "accuracy"
    blind_pass_table.target_var = discretize(blind_pass_table.accuracy,0:50:100);
else
    blind_pass_table.target_var = blind_pass_table.(options.target);
end
rng(0); %for reproducability
the_split_data = partition_bp_tables(blind_pass_table,false,"split_into_test_train_val",true);

tr_d = the_split_data{1}; %training rows
tt_d = the_split_data{2}; %testing rows
v_d = the_split_data{3}; %validation data

%% balance the classes in training as well as possible
%we don't want during the training to cheat by focusing on the most
%prominent classes which makes the prediction trivial
%we don't do the same to validation or testing because that's how we'll see
%performance on a more realistically distributed data set 
%We only do this if it's accuracy because accuracy is bound between 0-100
%while the other targets ("fp","fn","tp") are continuous ints so we cannot
%make them discrete unless we reduce them to classes which won't be helpful
%in this implementation
if options.target=="accuracy"
    tr_d = equalize_classes(tr_d,"class_to_use","target_var","minimum_class_count",100);
end
%% Put New features between these %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% run_on_all_train_test_val(train,val,test,fcn,varargin)
all_output_sizes = zeros(length(cell_array_of_encoders),1);
array_of_feature_sizes = zeros(1,length(options.which_features_to_encode));



if ismember("waveforms",options.which_features_to_encode) && options.is_local
    [tr_wf,~,~,tr_d]= assemble_clusters_wf_into_single_structure(tr_d,"use_minimal",true);
    [v_wf,~,~,v_d]= assemble_clusters_wf_into_single_structure(v_d,"use_minimal",true);
    [tt_wf,~,~,tt_d]= assemble_clusters_wf_into_single_structure(tt_d,"use_minimal",true);
    cell_array_of_data_to_encode{return_idx(all_feat,"waveforms")} = {tr_wf,v_wf,tt_wf}; %done to preseve a legacy structure
elseif ismember("waveforms",options.which_features_to_encode)
    [tr_wf,~,~,tr_d]= assemble_clusters_wf_into_single_structure(tr_d);
    [v_wf,~,~,v_d]= assemble_clusters_wf_into_single_structure(v_d);
    [tt_wf,~,~,tt_d]= assemble_clusters_wf_into_single_structure(tt_d);
    cell_array_of_data_to_encode{return_idx(all_feat,"waveforms")} = {tr_wf,v_wf,tt_wf}; %done to preseve a legacy structure
end
array_of_feature_sizes(return_idx(all_feat,"waveforms")) = 300;


if ismember("std of encoded waveforms",all_feat)
    array_of_feature_sizes(return_idx(all_feat,"std of encoded waveforms")) = 64;
    all_output_sizes(return_idx(all_feat,"std of encoded waveforms")) = 64;
end
if ismember("cluster_size",all_feat)
    cell_array_of_data_to_encode{return_idx(all_feat,"cluster_size")} = {tr_d.cluster_size,v_d.cluster_size,tt_d.cluster_size}; %done to preseve a legacy structure
    all_output_sizes(return_idx(all_feat,"cluster_size")) = 1;
end


if ismember("cv of encoded waveforms",all_feat)
    all_output_sizes(return_idx(all_feat,"cv of encoded waveforms")) = 1;
    array_of_feature_sizes(return_idx(all_feat,"cv of encoded waveforms")) = 1;
end

if ismember("unclustered context",all_feat)
    all_output_sizes(return_idx(all_feat,"unclustered context")) = 64;
    array_of_feature_sizes(return_idx(all_feat,"unclustered context")) = 300;
    
end

disp("Finished extracting features")
disp("Distribution of Target catergories")
groupcounts(tr_d,"target_var")



%  Put New features between these %%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% extract target features
v_a = v_d.(options.target);% validation target variable
t_a = tr_d.(options.target); %training target variable
tt_a = tt_d.(options.target); %testing target variable
%% Normalize features using training data
[cell_array_of_feat_means,cell_array_of_feat_stds,cell_array_of_feat_var,cell_array_of_data_to_encode] = ...
    normalize_features_for_set_based_architectures(cell_array_of_data_to_encode,options.features_to_normalize);
disp("Finished Normalizing");
%% Populate our array of encoders
for i=1:length(cell_array_of_encoders)
    if ~options.encode_or_raw(i)
        continue;
    end
    num_output_for_current_encoder = 64;
    number_of_features = array_of_feature_sizes(i);
    if number_of_features < num_output_for_current_encoder
        num_output_for_current_encoder = 32;
    end
    if number_of_features < num_output_for_current_encoder
        num_output_for_current_encoder = 16;
    end
    if number_of_features < num_output_for_current_encoder
        num_output_for_current_encoder = 8;
    end
    if number_of_features < num_output_for_current_encoder
        num_output_for_current_encoder = 1;
    end
    phiLayers = [
        featureInputLayer(array_of_feature_sizes(i), ...
        Normalization="none", ...
        Name="waveform_input")
        fullyConnectedLayer(128, Name="phi_fc1")
        reluLayer(Name="phi_relu1")
        fullyConnectedLayer(num_output_for_current_encoder, Name="phi_fc2")
        reluLayer(Name="phi_relu2")
        ];

    cell_array_of_encoders{i} = dlnetwork(phiLayers);
    all_output_sizes(i) = num_output_for_current_encoder;
end
disp("Finished populating encoders")
%% create a cluster target predictor
num_features_for_rho = sum(all_output_sizes);

rhoLayers = [
    featureInputLayer(num_features_for_rho, ...
    Normalization="none", ...
    Name="cluster_input")

    fullyConnectedLayer(64, Name="rho_fc1")
    reluLayer(Name="rho_relu1")

    fullyConnectedLayer(32, Name="rho_fc2")
    reluLayer(Name="rho_relu2")

    fullyConnectedLayer(1, Name="rho_output")
    ];

rhoNet = dlnetwork(rhoLayers);

disp("Finished creating the rho")


%% Make sure targets are single precision
if options.target=="accuracy"
    true_targets = single(t_a) ./ 100;
else
    true_targets = single(t_a);
end
%% print some statistics around what we want
fprintf('Target min: %.6f\n',min(true_targets));
fprintf('Target max: %.6f\n',max(true_targets));
fprintf('Target mean: %.6f\n',mean(true_targets));
fprintf('Target median: %.6f\n',median(true_targets));
fprintf('Target std: %.6f\n',std(true_targets));

X = single(cell_array_of_data_to_encode{1}{1}{1}.');

fprintf('Waveform min: %.6f\n',min(X,[],'all'));
fprintf('Waveform max: %.6f\n',max(X,[],'all'));
fprintf('Waveform mean: %.6f\n',mean(X,'all'));
fprintf('Waveform std: %.6f\n',std(X,0,'all'));

for i = 1:min(5,numel(cell_array_of_data_to_encode{1}))
    X = single(cell_array_of_data_to_encode{1}{1}{i}.');
    fprintf('Cluster %d: min %.4f, max %.4f, mean %.4f, std %.4f\n', ...
        i,min(X,[],'all'),max(X,[],'all'), ...
        mean(X,'all'),std(X,0,'all'));
end

%% set some training parameters
num_epochs = 100;
learning_rate = 1e-5;
cell_array_of_trailingAvgPhi = cell(1,length(cell_array_of_data_to_encode));
cell_array_of_trailingAvgSqPhi = cell(1,length(cell_array_of_data_to_encode));
trailingAvgRho = [];
trailingAvgSqRho = [];
training_loss = zeros(num_epochs,1);
num_clusters = size(cell_array_of_data_to_encode{1}{1},1);
validation_loss = zeros(num_epochs,1);
%% Training loop
best_val_loss = inf;
best_rhoNet = rhoNet;
best_phiNet = cell_array_of_encoders;
optimization_counter = 1;
best_epoch = 1;
for epoch = 1:num_epochs
    shuffled_indices = randperm(num_clusters);
    cell_array_of_gradPhiAccum = cell(1,length(cell_array_of_encoders));
    gradRhoAccum = [];

    batch_size = 5;


    for j = 1:num_clusters

        i = shuffled_indices(j);
        target = dlarray(true_targets(i),'CB');
        assembled_data = cell(1,length(options.which_features_to_encode));

        for q=1:length(assembled_data)
            try
                if iscell(cell_array_of_data_to_encode{q}{1})
                    assembled_data{q} = cell_array_of_data_to_encode{q}{1}{i};
                else
                    assembled_data{q} = cell_array_of_data_to_encode{q}{1}(i,:);
                end
            catch

            end
        end
        [loss,gradPhi,gradRho,prediction] = dlfeval( ...
            @(p,r,x,t) generic_model_loss(p,r,x,t, ...
            "which_features_to_encode",options.which_features_to_encode, ...
            "encode_or_raw",options.encode_or_raw, ...
            "aggregation_method",options.aggregation_method), ...
            cell_array_of_encoders,rhoNet,assembled_data,target);

        if isempty(gradRhoAccum)
            gradRhoAccum = gradRho;
        else
            gradRhoAccum = dlupdate(@plus,gradRhoAccum,gradRho);
        end

        for p=1:length(cell_array_of_gradPhiAccum) %accumulate the gradients for all your phi encoders
            if ~options.encode_or_raw(p)
                continue;
            end
            if isempty(cell_array_of_gradPhiAccum{p})
                cell_array_of_gradPhiAccum{p} = gradPhi{p};
            else
                cell_array_of_gradPhiAccum{p} = dlupdate(@plus,cell_array_of_gradPhiAccum{p},gradPhi{p});
            end
        end

        if mod(j,batch_size)==0 || j==num_clusters
            current_batch_size = min(batch_size,mod(j-1,batch_size)+1);
            for p=1:length(cell_array_of_gradPhiAccum)
                if ~options.encode_or_raw(p)
                    continue;
                end

                %use the accumulated gradients and divide them by your
                %batch size to get a mean gradient
                cell_array_of_gradPhiAccum{p} = dlupdate(@(g) g./current_batch_size,cell_array_of_gradPhiAccum{p});

                %update encoders with the mean gradient
                [cell_array_of_encoders{p},cell_array_of_trailingAvgPhi{p},cell_array_of_trailingAvgSqPhi{p}] = adamupdate( ...
                    cell_array_of_encoders{p},cell_array_of_gradPhiAccum{p}, ...
                    cell_array_of_trailingAvgPhi{p},cell_array_of_trailingAvgSqPhi{p}, ...
                    optimization_counter,learning_rate);
            end

            gradRhoAccum = dlupdate(@(g) g./current_batch_size,gradRhoAccum);
            [rhoNet,trailingAvgRho,trailingAvgSqRho] = adamupdate( ...
                rhoNet,gradRhoAccum, ...
                trailingAvgRho,trailingAvgSqRho, ...
                optimization_counter,learning_rate);

            %reset the accumulated gradients since we have completed the
            %update
            cell_array_of_gradPhiAccum = cell(1,length(cell_array_of_data_to_encode));
            gradRhoAccum = [];
            optimization_counter = optimization_counter+1;

        end
    end


    % Calculate epoch loss
    assembled_training_data = cell(1,length(options.which_features_to_encode));
    for q=1:length(assembled_training_data)
        try
            assembled_training_data{q} = cell_array_of_data_to_encode{q}{1};
        catch
        end
    end
    %get the loss on training data
    training_loss(epoch) = generic_evaluate_model(cell_array_of_encoders,rhoNet,assembled_training_data,t_a, ...
        "which_features_to_encode",options.which_features_to_encode, ...
        "encode_or_raw",options.encode_or_raw, ...
        "aggregation_method",options.aggregation_method);

    %get the validation data
    assembled_val_data = cell(1,length(options.which_features_to_encode));
    for q=1:length(assembled_val_data)
        try
            assembled_val_data{q} = cell_array_of_data_to_encode{q}{2};
        catch
        end
    end

    %get the loss on the validation data
    validation_loss(epoch) = generic_evaluate_model(cell_array_of_encoders,rhoNet,assembled_val_data,v_a, ...
        "which_features_to_encode",options.which_features_to_encode, ...
        "encode_or_raw",options.encode_or_raw, ...
        "aggregation_method",options.aggregation_method);

    %plot the loss
    if options.is_local
        f = figure;
    else
        f = figure('Visible', 'off'); % or figure(Visible=false)
    end
    plot_dir = create_a_file_if_it_doesnt_exist_and_ret_abs_path(fullfile(save_dir,"plot_dir"));
    plot(validation_loss(1:epoch),"DisplayName","Validation Loss");
    hold on;
    plot(training_loss(1:epoch),"DisplayName","Training Loss");
    title(strjoin(all_feat,"\_"));
    save_plots_in_all_formats(f,fullfile(plot_dir,"epoch "+string(epoch)));
    close(f);
    % Save best model
    if validation_loss(epoch) < best_val_loss
        best_epoch = epoch;
        best_val_loss = validation_loss(epoch);
        best_phiNet = cell_array_of_encoders;
        best_rhoNet = rhoNet;
    end

    % Diagnostics
    fprintf('\nEpoch %d/%d\n',epoch,num_epochs);
    fprintf('Training loss: %.6f | Validation loss: %.6f\n',training_loss(epoch),validation_loss(epoch));

end

%restore the best version of the data
rhoNet = best_rhoNet;
cell_array_of_encoders = best_phiNet;

%get test data
assembled_tt_data = cell(1,length(options.which_features_to_encode));
for q=1:length(assembled_tt_data)
    try
        assembled_tt_data{q} = cell_array_of_data_to_encode{q}{3}; %for test data
    catch
    end
end

%get the loss on the test data
[mse,rmse,mae,median_absolute_error,bias,r_squared,errors,predictions] = generic_evaluate_model(cell_array_of_encoders,rhoNet,assembled_tt_data,tt_a, ...
    "which_features_to_encode",options.which_features_to_encode, ...
    "encode_or_raw",options.encode_or_raw, ...
    "aggregation_method",options.aggregation_method);
plot_of_t_vs_p = create_a_file_if_it_doesnt_exist_and_ret_abs_path(fullfile(save_dir,"target_vs_predicted"));
if options.is_local
    f = figure;
else
    f = figure('Visible', 'off'); % or figure(Visible=false)
end
scatter(tt_a./100, predictions, 10, 'filled');
hold on;
plot([0 1], [0 1], 'k--');
hold off;

xlabel("Actual Accuracy");
ylabel("Predicted Accuracy");
title("Actual vs Predicted Cluster Accuracy");
xlim([0 1]);
ylim([0 1]);
axis square;
grid on;
save_plots_in_all_formats(f,fullfile(plot_of_t_vs_p,"Target Vs Predicted"));
close(f);

%% Restore best model

save_struct = struct();
save_struct.rho = rhoNet;
save_struct.phi = cell_array_of_encoders;
save_struct.mean = cell_array_of_feat_means;
save_struct.var = cell_array_of_feat_var;
save_struct.std = cell_array_of_feat_stds;
save_struct.all_features = all_feat;
save_struct.aggregation_method = options.aggregation_method;
%mse,rmse,mae,median_absolute_error,bias,r_squared,errors
save_struct.mse = mse;
save_struct.rmse = rmse;
save_struct.mae = mae;
save_struct.median_absolute_error = median_absolute_error;
save_struct.bias = bias;
save_struct.r_squared = r_squared;
save_struct.errors = errors;
save_struct.test_data = assembled_tt_data;
save_struct.predictions = predictions;
par_save(fullfile(save_dir,"trained_nets.mat"),save_struct);

%% record that the training was completed
file_id = fopen(fullfile(save_dir, 'completed.txt'), 'w');

assert(file_id ~= -1, 'Could not create completed.txt');

fprintf(file_id, 'Experiment completed: %s\n\n', string(datetime("now")));

fprintf(file_id, '--- Experiment Parameters ---\n');
fprintf(file_id, 'Target: %s\n', options.target);
fprintf(file_id, 'Features: %s\n', strjoin(options.which_features_to_encode, ', '));
fprintf(file_id, 'Encode or raw: %s\n', mat2str(options.encode_or_raw));
fprintf(file_id, 'Features to normalize: %s\n', mat2str(options.features_to_normalize));
fprintf(file_id, 'Aggregation method: %s\n', options.aggregation_method);
fprintf(file_id, 'Discretization bins: %s\n', mat2str(options.discretize_bins));

fprintf(file_id, '\n--- Training Configuration ---\n');
fprintf(file_id, 'Batch size: %d\n', batch_size);
fprintf(file_id, 'Number of epochs: %d\n', num_epochs);
fprintf(file_id, 'Learning rate: %.8g\n', learning_rate);

fprintf(file_id, '\n--- Final Results ---\n');
fprintf(file_id, 'Best validation loss: %.8g\n', best_val_loss);
fprintf(file_id, 'Best epoch: %d\n', best_epoch);

%mse,rmse,mae,median_absolute_error,bias,r_squared,errors
fprintf(file_id, 'MSE: %.8g\n',mse);
fprintf(file_id, 'RMSE: %.8g\n',rmse);
fprintf(file_id, 'MAE: %.8g\n',mae);
fprintf(file_id, 'Median absolute error: %.8g\n',median_absolute_error);
fprintf(file_id, 'R-Squared: %.8g\n',r_squared);

fclose(file_id);
end
