function [blind_pass_table] = add_overlap_percentage_col_and_max_overlap_unit(blind_pass_table,config,options)
arguments
blind_pass_table table
config struct;
options.timestamps = [];
options.ground_truth = [];
end
% spikesort_config
if isempty(options.timestamps)
timestamps = importdata(config.TIMESTAMP_FP);
else
    timestamps = options.timestamps;
end
sliced_bp_table = slice_table_for_parallel_processing(blind_pass_table,[]);
if isempty(options.ground_truth)
    ground_truth = importdata(config.GT_FP);
else
    ground_truth = options.ground_truth;
end
time_delta = config.TIME_DELTA;
max_overlap_unit = nan(size(blind_pass_table,1),1);
overlap_percentages = cell(size(blind_pass_table,1),1);
max_overlap_percentages = nan(size(blind_pass_table,1),1);
num_iterations = size(sliced_bp_table,1);
q = parallel.pool.DataQueue;
afterEach(q,@print_status_bar)
print_status_bar(num_iterations,"add_overlap_percentage_col_and_max_overlap_unit.m")
parfor i=1:size(sliced_bp_table,1)
    current_data = sliced_bp_table{i};
    timestamp_of_cluster = current_data{1,"timestamps"}{1};
    [overlap_percentages{i},max_overlap_unit(i),max_overlap_percentages(i)] =get_overlap_between_cluster_and_unit_as_percentage_ver_2(timestamp_of_cluster,ground_truth,timestamps,time_delta);
    send(q,[]);
end
blind_pass_table.("Max Overlap % With Unit") = max_overlap_percentages;
blind_pass_table.("Max Overlap Unit") = max_overlap_unit;
blind_pass_table.("overlap % with all units") = overlap_percentages;

end