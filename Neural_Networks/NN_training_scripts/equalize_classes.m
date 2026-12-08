function [equalized_nn_data] = equalize_classes(nn_data,options)
arguments
    nn_data table
    options.class_to_use = "";
    options.minimum_class_count = 0;
end
if class(nn_data)~="table"
    nn_data = array2table(nn_data);
end
if options.class_to_use == ""
    class_to_use = string(nn_data.Properties.VariableNames(end));
else
    class_to_use = options.class_to_use;
end

counts_by_class = groupcounts(nn_data,class_to_use);
if options.minimum_class_count > 0
    is_less_than_min = counts_by_class{counts_by_class{:,"GroupCount"}<options.minimum_class_count,class_to_use};
    nn_data(ismember(nn_data{:,class_to_use},is_less_than_min),:) = [];
    counts_by_class = groupcounts(nn_data,class_to_use);
end

[min_counts,min_index] = min(counts_by_class{:,"GroupCount"});
equalized_nn_data = cell(size(counts_by_class,1),1);
for i=1:size(counts_by_class,1)
    if options.class_to_use=="" %assume the last col is the class as i tend to do
        is_in_current_class = nn_data{:,end} == counts_by_class{i,1};
    else
        is_in_current_class = nn_data{:,options.class_to_use} == counts_by_class{i,1};
    end
    if i==min_index

        equalized_nn_data{i} = nn_data(is_in_current_class,:);

    else
        current_class_samples = nn_data(is_in_current_class,:);
        random_idxs = randperm(size(current_class_samples,1),min_counts);
        equalized_nn_data{i} = current_class_samples(random_idxs,:);

    end
end
equalized_nn_data = vertcat(equalized_nn_data{:});
% shuffled_idxs = randperm(size(equalized_nn_data,1));
% equalized_nn_data = equalized_nn_data(shuffled_idxs,:);
% equalized_nn_data = equalized_nn_data{:,:};

end