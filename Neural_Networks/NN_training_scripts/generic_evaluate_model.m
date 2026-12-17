function mse = generic_evaluate_model(cell_array_of_encoders,rhoNet,cell_array_of_raw_data,targets,options)
arguments
    cell_array_of_encoders cell
    rhoNet dlnetwork
    cell_array_of_raw_data cell %the data that will be passed to each encoder
    targets double %the thing we are trying to predict whether it be accuracy or the fp/fn classifiers=
    options.which_features_to_encode = [""]; %some features have to be added here due to them being gotten from predicted neural networks
    %while not ideal we have to ensure that features that depended on the
    %outcome of another feature come later in the sequence
    %for instance "mean of encoded waveforms" must come after "waveforms"
    %because otherwise the loop will break and I don't have time to fix it
    %at the moment
    options.encode_or_raw = [];%feature needs an encoder = 1; pass feature raw to target predictor = 0;
    options.aggregation_method = "mean"; %the method we use to aggregate the output of the encoder function
    options.target_type = "accuracy";

end

[cell_array_of_target_encoder_input] = extract_features_based_on_encoder_outputs(cell_array_of_raw_data,cell_array_of_encoders, ...
    "aggregation_method",options.aggregation_method, ...
    "encode_or_raw",options.encode_or_raw, ...
    "which_features_to_encode",options.which_features_to_encode,"whose_calling","generic_evaluate_model.m");

% Cluster representation
cluster_representation = vertcat(cell_array_of_target_encoder_input{:});
predictions = predict(rhoNet,cluster_representation);

predictions = double(extractdata(predictions));




if options.target_type == "accuracy"
    targets = double(targets(:)) ./ 100;
else
    targets = double(targets(:));
end
mse = mean((predictions-targets).^2,"all");

end