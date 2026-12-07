function [] = train_nn_with_set_based_architecture_with_std(options)
arguments
    options.blind_pass_table = [];
    options.waveform_data = [];
    options.is_local = false;
end
% depth_level double
%   options.get_config = false;
%   options.create_dir_to_save_things_to = false;
%   options.name_of_dir_to_save_things_to = "";
%set up the paths
[config,save_dir] = set_up_paths(2,"get_config",true,"create_dir_to_save_things_to",true,"name_of_dir_to_save_things_to","train_nn_with_set_based_architecture_with_std","overwrite_on_exist",true);

if ~isempty(options.blind_pass_table)
    blind_pass_table = options.blind_pass_table;
end

%discretize accuracy
blind_pass_table.discrete_accuracy = discretize(blind_pass_table.accuracy,0:1:100);
%remove_any_with_too_few
counted_stuff = groupcounts(blind_pass_table,"discrete_accuracy");
is_less_than_100_group = counted_stuff{counted_stuff{:,"GroupCount"}<100,"discrete_accuracy"};
blind_pass_table(ismember(blind_pass_table.discrete_accuracy,is_less_than_100_group),:) = [];
blind_pass_table = equalize_classes(blind_pass_table,"class_to_use","discrete_accuracy");
% blind_pass_table = sortrows(blind_pass_table,"accuracy","ascend");

% get the cluster wf
if options.is_local
    [cell_array_of_wf,cell_array_of_sizes,cell_array_of_accuracies,corresponding_bp_rows]= assemble_clusters_wf_into_single_structure(blind_pass_table,"use_minimal",true);
else
    [cell_array_of_wf,cell_array_of_sizes,cell_array_of_accuracies,corresponding_bp_rows]= assemble_clusters_wf_into_single_structure(blind_pass_table);
end

data_table = table(corresponding_bp_rows.("Max_Overlap_Unit"),cell_array_of_wf,corresponding_bp_rows.accuracy,'VariableNames',["Max_Overlap_Unit","aligned_wf","accuracy"]);
split = partition_bp_tables(data_table,false,"split_into_test_train_val",true);
train_d = split{1}.aligned_wf;
t_a = split{1}.accuracy;
test_d = split{2}.aligned_wf;
tt_a = split{2}.accuracy;
val_d = split{3}.aligned_wf;
v_a = split{3}.accuracy;
% establish a waveform encoder
phiLayers = [
    featureInputLayer(300, ...
    Normalization="none", ...
    Name="waveform_input")

    fullyConnectedLayer(128, Name="phi_fc1")
    reluLayer(Name="phi_relu1")

    fullyConnectedLayer(64, Name="phi_fc2")
    reluLayer(Name="phi_relu2")
    ];

phiNet = dlnetwork(phiLayers);

%create a cluster predictor
rhoLayers = [
    featureInputLayer(129, ... %this 129 comes from size,64 embedded waveform stuff, and 64 stds for waveform features
    Normalization="none", ...
    Name="cluster_input")

    fullyConnectedLayer(64, Name="rho_fc1")
    reluLayer(Name="rho_relu1")

    fullyConnectedLayer(32, Name="rho_fc2")
    reluLayer(Name="rho_relu2")

    fullyConnectedLayer(1, Name="rho_output")
    ];

rhoNet = dlnetwork(rhoLayers);



%set some training parameters

num_epochs = 100;
learning_rate = 1e-4;

trailingAvgPhi = [];
trailingAvgSqPhi = [];

trailingAvgRho = [];
trailingAvgSqRho = [];

iteration = 0;

training_loss = zeros(num_epochs,1);


% prepare training

num_clusters = numel(train_d);


% Make sure targets are single precision
true_accuracies = single(t_a) ./ 100;

%% Normalize waveform features using training data

feature_sum = zeros(1,300,'double');
feature_sum_sq = zeros(1,300,'double');
num_waveforms = 0;

% Calculate statistics using training data only
for i = 1:numel(train_d)

    X = double(train_d{i});

    feature_sum = feature_sum + sum(X,1);
    feature_sum_sq = feature_sum_sq + sum(X.^2,1);

    num_waveforms = num_waveforms + size(X,1);

end

feature_mean = feature_sum ./ num_waveforms;

feature_var = (feature_sum_sq - ...
    num_waveforms .* feature_mean.^2) ./ (num_waveforms - 1);

feature_std = sqrt(max(feature_var,0));

% Avoid division by zero
feature_std(feature_std < 1e-6) = 1;

% Apply the same transformation to all partitions
for i = 1:numel(train_d)
    train_d{i} = single((double(train_d{i}) - feature_mean) ./ feature_std);
end

for i = 1:numel(val_d)
    val_d{i} = single((double(val_d{i}) - feature_mean) ./ feature_std);
end

for i = 1:numel(test_d)
    test_d{i} = single((double(test_d{i}) - feature_mean) ./ feature_std);
end



fprintf('Target min: %.6f\n',min(true_accuracies));
fprintf('Target max: %.6f\n',max(true_accuracies));
fprintf('Target mean: %.6f\n',mean(true_accuracies));
fprintf('Target median: %.6f\n',median(true_accuracies));
fprintf('Target std: %.6f\n',std(true_accuracies));

X = single(train_d{1}.');

fprintf('Waveform min: %.6f\n',min(X,[],'all'));
fprintf('Waveform max: %.6f\n',max(X,[],'all'));
fprintf('Waveform mean: %.6f\n',mean(X,'all'));
fprintf('Waveform std: %.6f\n',std(X,0,'all'));

for i = 1:min(5,numel(train_d))
    X = single(train_d{i}.');
    fprintf('Cluster %d: min %.4f, max %.4f, mean %.4f, std %.4f\n', ...
        i,min(X,[],'all'),max(X,[],'all'), ...
        mean(X,'all'),std(X,0,'all'));
end
%% Training loop

validation_loss = zeros(num_epochs,1);

best_val_loss = inf;
best_phiNet = phiNet;
best_rhoNet = rhoNet;

for epoch = 1:num_epochs

    shuffled_indices = randperm(num_clusters);

    epoch_loss = 0;

    % Reset diagnostics each epoch
    epoch_predictions = zeros(num_clusters,1);
    phi_grad_norm = 0;
    rho_grad_norm = 0;
    weight_change = 0;

    for j = 1:num_clusters

        i = shuffled_indices(j);

        % Prepare cluster
        X = single(train_d{i}.');
        dlX = dlarray(X,'CB');

        % Ground truth
        target = dlarray(true_accuracies(i),'CB');

        iteration = iteration + 1;

        % Calculate loss and gradients
        [loss, gradPhi, gradRho, prediction] = dlfeval( ...
            @(p, r, x, t) model_loss(p, r, x, t, add_std=true), ...
            phiNet, rhoNet, dlX, target);

        % Store prediction
        epoch_predictions(i) = double(extractdata(prediction));

        % Accumulate gradient norms
        for k = 1:size(gradPhi,1)
            phi_grad_norm = phi_grad_norm + ...
                sum(gradPhi.Value{k}.^2,'all');
        end

        for k = 1:size(gradRho,1)
            rho_grad_norm = rho_grad_norm + ...
                sum(gradRho.Value{k}.^2,'all');
        end

        % Update waveform encoder
        old_weights = phiNet.Learnables.Value{1};

        [phiNet,trailingAvgPhi,trailingAvgSqPhi] = adamupdate( ...
            phiNet,gradPhi, ...
            trailingAvgPhi,trailingAvgSqPhi, ...
            iteration,learning_rate);

        weight_change = max(abs( ...
            extractdata(phiNet.Learnables.Value{1} - old_weights)),[],'all');

        % Update cluster predictor
        [rhoNet,trailingAvgRho,trailingAvgSqRho] = adamupdate( ...
            rhoNet,gradRho, ...
            trailingAvgRho,trailingAvgSqRho, ...
            iteration,learning_rate);

        % Track loss
        epoch_loss = epoch_loss + double(extractdata(loss));

    end

    % Calculate epoch losses
    training_loss(epoch) = evaluate_model( ...
        phiNet,rhoNet,train_d,t_a,"add_std",true);

    validation_loss(epoch) = evaluate_model( ...
        phiNet,rhoNet,val_d,v_a,"add_std",true);

    figure;
    plot(validation_loss(1:epoch),"DisplayName","Validation Loss");
    hold on;
    plot(training_loss(1:epoch),"DisplayName","Training Loss");
    title("Set based architecture with mean and std")
    save_plots_in_all_formats(gcf,fullfile(save_dir,"epoch "+string(epoch)));

    % Save best model
    if validation_loss(epoch) < best_val_loss

        best_val_loss = validation_loss(epoch);

        best_phiNet = phiNet;
        best_rhoNet = rhoNet;

    end

    % Diagnostics
    fprintf('\nEpoch %d/%d\n',epoch,num_epochs);

    fprintf('Training loss: %.6f | Validation loss: %.6f\n', ...
        training_loss(epoch),validation_loss(epoch));

    fprintf('Gradient norms: phi = %.8g | rho = %.8g\n', ...
        sqrt(double(extractdata(phi_grad_norm))), ...
        sqrt(double(extractdata(rho_grad_norm))));

    fprintf('Weight change: %.8g\n',weight_change);

    fprintf('Prediction range: %.6f - %.6f\n', ...
        min(epoch_predictions),max(epoch_predictions));

    fprintf('Prediction mean: %.6f\n',mean(epoch_predictions));

end
%% Restore best model
phiNet = best_phiNet;
rhoNet = best_rhoNet;
end