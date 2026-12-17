function [cell_array_of_target_encoder_input] = extract_features_based_on_encoder_outputs(cell_array_of_raw_data,cell_array_of_encoders,options)
arguments
    cell_array_of_raw_data cell
    cell_array_of_encoders cell
    options.which_features_to_encode = [];
    options.aggregation_method = "mean";
    options.encode_or_raw = [] ;
    options.whose_calling = "";
end

    function [aggregated_result] = do_aggregation_method(aggregation_method,result)
        if aggregation_method=="mean" %mean will be the default aggregator if no other method is provided
            aggregated_result = mean(result,2);
        end
    end
%loop to produce the data that needs to be encoded
cell_array_of_raw_encoded_data = cell(1,length(options.which_features_to_encode));
cell_array_of_target_encoder_input = cell(1,length(options.which_features_to_encode));
for i =1:length(cell_array_of_target_encoder_input)
    if ~options.encode_or_raw(i)
        continue;
    end
    current_net = cell_array_of_encoders{i};

    %some features like those derived from waveforms have many examples her
    %cluster
    %if this is the case then we must account for this by the way we store
    %the outputs and the raw data
    if iscell(cell_array_of_raw_data{i}) 
        final_data_set = [];
        stored_results = cell(1,size(cell_array_of_raw_data{i},1));

        for j=1:size(cell_array_of_raw_data{i},1)
            data_as_dlArr = dlarray(cell_array_of_raw_data{i}{j},'BC');
            result = forward(current_net,data_as_dlArr); %if there's an encoder attached then we process it
            stored_results{j} = result;
            final_data_set=[final_data_set,do_aggregation_method(options.aggregation_method,result)];
        end
        cell_array_of_raw_encoded_data{i} = stored_results;

    else %others are not nested and thus do not need the fancy handling
        data_as_dlArr = dlarray(cell_array_of_raw_data{i},'BC');
        result = forward(current_net,data_as_dlArr); %if there's an encoder attached then we process it
        cell_array_of_raw_encoded_data{i} = result;
        final_data_set = do_aggregation_method(options.aggregation_method,result);
    end
    cell_array_of_target_encoder_input{i} = final_data_set;

end

% loop to store the data which just needs to be passed along raw or need to
% be calculated based off of the above encoded data
for i=1:length(cell_array_of_target_encoder_input)
    if options.encode_or_raw(i)
        continue;
    end

    if "std of encoded waveforms"==options.which_features_to_encode(i)
        waveform_idx = return_idx(options.which_features_to_encode,"waveforms");
        if options.whose_calling ==""
            num_encoded_features = size(cell_array_of_raw_encoded_data{waveform_idx},1);
            num_clusters = 1;
        else
            num_encoded_features = size(cell_array_of_raw_encoded_data{waveform_idx}{1},1);
            num_clusters = size(cell_array_of_raw_encoded_data{waveform_idx},2);
        end

        


        if options.whose_calling =="" %for when there's only 1 cluster as is the case in generic_model_loss
            std_by_cluster = dlarray(std(cell_array_of_raw_encoded_data{return_idx(options.which_features_to_encode,"waveforms")},0,2));
        else %more multiple clusters such is the case in generic_evaluate_model.m
            std_by_cluster = dlarray(zeros(num_encoded_features,num_clusters));
            for j=1:length(std_by_cluster)
                std_by_cluster(:,j) = std(cell_array_of_raw_encoded_data{return_idx(options.which_features_to_encode,"waveforms")}{j},0,2);
            end
        end

        cell_array_of_target_encoder_input{i} = std_by_cluster;
        continue;
    end
    cell_array_of_target_encoder_input{i} = dlarray(cell_array_of_raw_data{i},'BC'); % 1 is for training data
end
end