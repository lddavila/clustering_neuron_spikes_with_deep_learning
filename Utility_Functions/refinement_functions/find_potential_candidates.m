function [candidates] = find_potential_candidates(blind_pass_table,options)
arguments
    blind_pass_table table
    options.max_number_candidates = Inf;
    options.max_euclidean_distance = 100;
end


sliced_bp_table = slice_table_for_parallel_processing(blind_pass_table,[]);
q = parallel.pool.DataQueue;

afterEach(q,@print_status_bar)

num_iterations = length(length(sliced_bp_table));

print_status_bar(num_iterations,"find_potential_candidates.m")
candidates = cell(length(sliced_bp_table),1);
for i=1:length(sliced_bp_table)
    locs_of_channels = get_probe_xy(); %get the x-y locations of the probe channels
    curr_bp = sliced_bp_table{i};
    rep_channel_1 = curr_bp{i,"ch_with_largest_pk_amp"};
    rep_channel_2 = curr_bp{i,"ch_with_largest_pk_amp_2"};
    current_rep_wire_loc = locs_of_channels(rep_channel_1,:);
    distance_to_other_rep_wires = vecnorm(current_rep_wire_loc - locs_of_channels, 2, 2);
    nearby_wires = find(distance_to_other_rep_wires<options.max_euclidean_distance); 

    non_rep_wire_channels_nums = setdiff(nearby_wires,curr_bp{i,"channels"}{1});

    candidates{i} = non_rep_wire_channels_nums(1:min([length(non_rep_wire_channels_nums),options.max_number_candidates]));
    send(q,[]);
end
end