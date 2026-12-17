function [cell_array_of_feat_means,cell_array_of_feat_stds,cell_array_of_feat_var,cell_array_of_data_to_encode] = normalize_features_for_set_based_architectures(cell_array_of_data_to_encode,which_features_to_normalize)
arguments
    cell_array_of_data_to_encode cell
    which_features_to_normalize double
end

cell_array_of_feat_means = cell(length(cell_array_of_data_to_encode),1);
cell_array_of_feat_stds = cell(length(cell_array_of_data_to_encode),1);
cell_array_of_feat_var = cell(length(cell_array_of_data_to_encode),1);
for k=1:length(cell_array_of_data_to_encode)
    if ~which_features_to_normalize(k)
        continue;
    end
    curr_data = cell_array_of_data_to_encode{k};

    is_nested = class(curr_data)=="cell";

    if is_nested
        training_data = vertcat(curr_data{1}{:});
    else
        training_data = curr_data{1};
    end

    feature_mean = mean(training_data,1);
    feature_var = var(training_data,0,1);
    feature_std = sqrt(feature_var);
 
    % Avoid division by zero
    feature_std(feature_std < 1e-6) = 1;


    cell_array_of_feat_means{k} = feature_mean;
    cell_array_of_feat_stds{k} = feature_std;
    cell_array_of_feat_var{k} = feature_var;
    % Apply the same transformation to all partitions
    if is_nested
        %normalize training
        for i = 1:numel(curr_data{1})
            curr_data{1}{i} = single((double(curr_data{1}{i}) - feature_mean) ./ feature_std);
        end
        %normalize the validation
        for i = 1:numel(curr_data{2})
            curr_data{2}{i} = single((double(curr_data{2}{i}) - feature_mean) ./ feature_std);
        end

        %normalize the testing
        for i = 1:numel(curr_data{3})
            curr_data{3}{i} = single((double(curr_data{3}{i}) - feature_mean) ./ feature_std);
        end
    else
        curr_data{1} = single((double(curr_data{1})- feature_mean) ./ feature_std); %normalize training
        curr_data{2} = single((double(curr_data{2})- feature_mean) ./ feature_std); %normalize validation
        curr_data{3} = single((double(curr_data{3})- feature_mean) ./ feature_std); %normalize testing
    end
    cell_array_of_data_to_encode{k} = curr_data;
end
end