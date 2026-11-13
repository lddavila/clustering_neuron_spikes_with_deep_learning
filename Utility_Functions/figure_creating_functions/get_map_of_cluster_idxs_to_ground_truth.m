function [cluster_idx,colors_to_use,legend_labels] = get_map_of_cluster_idxs_to_ground_truth(ground_truth_cell_array,spike_windows,options)
arguments
    ground_truth_cell_array cell
    spike_windows double
    options.max_overlap_unit = NaN;
end
colors_to_use = distinguishable_colors(length(ground_truth_cell_array)+1);
cluster_idx = cell(length(ground_truth_cell_array)+1,1);
tol = 1;
spikes_to_be_assigned = spike_windows(:,4);
for i=1:length(ground_truth_cell_array)
    matches = ismembertol(spikes_to_be_assigned,double(ground_truth_cell_array{i}), tol, DataScale=1);
    cluster_idx{i} = find(matches);
    % spikes_to_be_assigned = setdiff(spikes_to_be_assigned,spikes_to_be_assigned(logical(loc_of_match_in_cluster)));
end
legend_labels = strcat(repelem("Unit ",length(ground_truth_cell_array),1),string((1:1:length(ground_truth_cell_array)).'));
legend_labels = [legend_labels;"Non-id'd FP"];

if ~isnan(options.max_overlap_unit)
    legend_labels(1:1:length(ground_truth_cell_array) ~= options.max_overlap_unit) = "FP from other unit";
end
size_for_each = cell2mat(cellfun(@size,cluster_idx,'UniformOutput',false));
[~,index_of_largest] = sortrows(size_for_each,1,"descend");

% because by sheer coincidence we'll get a ton of matches because of we'll
% only take the top 5 candidates otherwise every spike in the cluster will
% be matched with some unit's ground truth, even ground truth units that
% are figuratively miles away from the actual probe
indexes_to_be_put_in_last_bin = 1:1:length(spikes_to_be_assigned);
for i=1:length(index_of_largest)
    if i <= 5
        indexes_to_be_put_in_last_bin = setdiff(indexes_to_be_put_in_last_bin,cluster_idx{index_of_largest(i)});
    else
        cluster_idx{index_of_largest(i)} = [];
    end
end
cluster_idx{end} = indexes_to_be_put_in_last_bin;
end