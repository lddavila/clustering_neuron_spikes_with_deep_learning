function [loss,gradPhi,gradRho,prediction] = generic_model_loss(cell_array_of_encoders,rhoNet,cell_array_of_raw_data,target,options)
arguments
    cell_array_of_encoders cell %the networks designed to encode each data set
    rhoNet dlnetwork %the network which will
    cell_array_of_raw_data cell %the data that will be passed to each encoder
    target  %the accuracy we are trying to predict (0-1 with 0 being not accurate at all and 1 being perfectly accurate)
    options.which_features_to_encode = [""]; %some features have to be added here due to them being gotten from predicted neural networks
    %while not ideal we have to ensure that features that depended on the
    %outcome of another feature come later in the sequence
    %for instance "mean of encoded waveforms" must come after "waveforms"
    %because otherwise the loop will break and I don't have time to fix it
    %at the moment
    options.encode_or_raw = [];%feature needs an encoder = 1; pass feature raw to target predictor = 0;
    options.aggregation_method = "mean"; %the method we use to aggregate the output of the encoder function
    
end




[cell_array_of_target_encoder_input] = extract_features_based_on_encoder_outputs(cell_array_of_raw_data,cell_array_of_encoders, ...
    "aggregation_method",options.aggregation_method, ...
    "encode_or_raw",options.encode_or_raw, ...
    "which_features_to_encode",options.which_features_to_encode);

% Cluster representation
cluster_representation = vertcat(cell_array_of_target_encoder_input{:});

% Cluster predictor
prediction = forward(rhoNet,cluster_representation);

% Mean squared error
loss = (prediction-target).^2;

% Backpropagation through all networks
encoder_learnables = cell(size(cell_array_of_encoders));

for i = 1:length(cell_array_of_encoders)
    if ~options.encode_or_raw(i)
        continue;
    end
    encoder_learnables{i} = cell_array_of_encoders{i}.Learnables;
end

% Backpropagate through all networks simultaneously
[encoded_grads, gradRho] = dlgradient( ...
    loss, ...
    encoder_learnables(logical(options.encode_or_raw)), ...
    rhoNet.Learnables);

gradPhi = cell(size(cell_array_of_encoders));

encoded_indices = find(logical(options.encode_or_raw));

for k = 1:numel(encoded_indices)
    gradPhi{encoded_indices(k)} = encoded_grads{k};
end
end