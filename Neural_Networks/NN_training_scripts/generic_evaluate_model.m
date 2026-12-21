function [mse,rmse,mae,median_absolute_error,bias,r_squared,errors,predictions] = generic_evaluate_model(cell_array_of_encoders,rhoNet,cell_array_of_raw_data,targets,options)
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
    options.data_type = "";
    options.target_bin_edges = 0:.1:1;

end

[cell_array_of_target_encoder_input] = extract_features_based_on_encoder_outputs(cell_array_of_raw_data,cell_array_of_encoders, ...
    "aggregation_method",options.aggregation_method, ...
    "encode_or_raw",options.encode_or_raw, ...
    "which_features_to_encode",options.which_features_to_encode,"whose_calling","generic_evaluate_model.m");

% Cluster representation
cluster_representation = vertcat(cell_array_of_target_encoder_input{:});
predictions = predict(rhoNet,cluster_representation);
predictions = double(extractdata(predictions));
errors = predictions.' - targets;
absolute_errors = abs(errors);

mse = mean(errors.^2);
rmse = sqrt(mse);
mae = mean(absolute_errors);
median_absolute_error = median(absolute_errors);
bias = mean(errors);

% R-squared
ss_res = sum(errors.^2);
ss_tot = sum((targets - mean(targets)).^2);

if ss_tot > 0
    r_squared = 1 - ss_res/ss_tot;
else
    r_squared = NaN;
end

% Convert accuracy errors into percentage points
if options.target_type == "accuracy"
    rmse = rmse * 100;
    mae = mae * 100;
    median_absolute_error = median_absolute_error * 100;
    bias = bias * 100;
end

fprintf("MSE: %.6f\n", mse);
fprintf("RMSE: %.4f\n", rmse);
fprintf("MAE: %.4f\n", mae);
fprintf("Median Absolute Error: %.4f\n", median_absolute_error);
fprintf("Bias: %.4f\n", bias);
fprintf("R-squared: %.4f\n", r_squared);
end