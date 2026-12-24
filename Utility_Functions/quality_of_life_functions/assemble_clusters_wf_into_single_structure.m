function [cell_array_of_data,cell_array_of_sizes,cell_array_of_accuracies,return_rows] = assemble_clusters_wf_into_single_structure(blind_pass_table,options)
arguments
    blind_pass_table table
    options.where_to_save_result = "";
    options.use_minimal = false;
    options.normalize_accuracies = false;
    options.minimal_value = 10;
    options.balance_by_accuracy = false;
    options.balanced_bins = 0:1:100;
    options.return_as_dlarray = false;
end
blind_pass_table.row_nums = (1:1:height(blind_pass_table)).';
if options.balance_by_accuracy
    %discretize accuracy
    blind_pass_table.discrete_accuracy = discretize(blind_pass_table.accuracy,options.balanced_bins);
    %remove_any_with_too_few
    blind_pass_table = equalize_classes(blind_pass_table,"class_to_use","discrete_accuracy","minimum_class_count",100);
end

sliced_bp_table = slice_table_for_parallel_processing(blind_pass_table,"fp_to_aligned");


q = parallel.pool.DataQueue;

afterEach(q,@print_status_bar)

if options.use_minimal
    num_iterations = round(height(sliced_bp_table)/options.minimal_value);
else
    num_iterations = length(sliced_bp_table);
end
cell_array_of_data = cell(num_iterations,1);
cell_array_of_sizes = cell(num_iterations,1);
cell_array_of_accuracies = cell(num_iterations,1);

print_status_bar(num_iterations,"assemble_clusters_wf_into_single_structure.m")
for i=1:num_iterations
    current_data = sliced_bp_table{i};
    aligned = load(current_data{1,"fp_to_aligned"});
    aligned = single(aligned.data_to_save);
    local_array = cell(height(current_data),1);
    local_sizes = cell(height(current_data),1);
    local_accuracies = cell(height(current_data),1);
    for j=1:height(current_data)
        cluster_idx = current_data{j,"cluster_idx"}{1};
        cluster_aligned = aligned(:,cluster_idx,:);
        local_array{j} = reshape(permute(cluster_aligned, [2 3 1]), size(aligned(:,cluster_idx,:), 2), []);
        local_sizes{j} = length(cluster_idx);
        local_accuracies{j} = current_data{j,"accuracy"};
    end
    cell_array_of_data{i} = local_array;
    cell_array_of_sizes{i} = local_sizes;
    cell_array_of_accuracies{i} = local_accuracies;
    send(q,[]);
end

cell_array_of_data = vertcat(cell_array_of_data{:});
cell_array_of_sizes = vertcat(cell_array_of_sizes{:});
cell_array_of_accuracies = vertcat(cell_array_of_accuracies{:});
return_rows = vertcat(sliced_bp_table{1:num_iterations});

[return_rows,og_order_idx]= sortrows(return_rows,"row_nums","ascend");
cell_array_of_data = cell_array_of_data(og_order_idx);
cell_array_of_sizes = cell_array_of_sizes(og_order_idx);
cell_array_of_accuracies = cell_array_of_accuracies(og_order_idx);
end