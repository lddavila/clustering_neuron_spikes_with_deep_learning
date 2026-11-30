function [] = run_refinement_pipeline(blind_pass_table,config,options)
arguments
    blind_pass_table table
    config struct
    options.master_list_of_candidates = [];
    options.current_depth = NaN;
    options.max_depth = 5;
    options.aligned = [];
    options.peaks = [];
end

if ~isempty(options.master_list_of_candidates)
    master_list_of_candidates = options.master_list_of_candidates;
else
    master_list_of_candidates = [];
end



%first thing we need to do is ensure we haven't reached a max depth level
%because the pipeline can produce infinitely smaller and smaller clusters
%we have to ensure it doesn't reach more depth otherwise we're wasting
%compute
if isnan(options.current_depth)
    options.current_depth = 0;
else
    options.current_depth = options.current_depth+1;
end

if options.current_depth > options.max_depth
    return;
end

% at this state the blind_pass_table should only have a single value in the
% fp_to_aligned col
%this is guaranteed by main_refinement_function's data slicing
%we'll just ensure that here
unique_list_of_aligned = unique(blind_pass_table.fp_to_aligned);
if ~all(unique_list_of_aligned == blind_pass_table{1,"fp_to_aligned"})
    error("run_refinement_pipeline.m: the blind pass table did not have a single fp_to_aligned value")
end

%now load the aligned file
if isempty(options.aligned)
    aligned = load(blind_pass_table{1,"fp_to_aligned"});
    aligned = aligned.data_to_save;
else
    aligned = options.aligned;
end

%load the original spike windows
curr_sw = load(blind_pass_table{1,"fp_to_sorted_spike_windows_after_purges"});
curr_sw = curr_sw.data_to_save;

%now get the peaks
if isempty(options.peaks)
    peaks = get_peaks(aligned,true);
else
    peaks = options.peaks;
end
%get the median amplitude of each dimension's peaks
dimension_medians = median(peaks,2);

%now get the unique z scores
unique_z_scores = unique(blind_pass_table.("Z Score"));

%now cycle through the clusters for each z-score to get the
%candidates/split
new_tables = cell(length(unique_z_scores),1);

current_queue = refinement_queue(blind_pass_table);
dir_with_ch_data = config.DIR_WITH_OG_CHANNEL_RECORDINGS;

fp_to_aligned = unique_list_of_aligned;
while current_queue.queue_length ~=0
    current_item = current_queue.items_in_queue{1}; %get current queue item (represents a cluster)
    candidates = find_potential_candidates(current_item.current_data); %get all qualified candidate channels (defined by distance from the rep channel)

    %check if the current item has parent candidates then ensure that the
    %current candidates don't wholly exist inside the parent candidates
    %cause if they do that means the cluster is stable and must be dequeued
    not_done_dimension_mask = ones(1,length(candidates));
    if ~isempty(current_item.parent_candidates)
        if all(ismember(candidates{1},current_item.parent_candidates{1})) 
            current_queue = current_queue.dequeue("no_new_candidates",true); %remove the current item from the queue, it's done
            continue;
        else
            not_done_dimension_mask = ~ismember(candidates{1},current_item.parent_candidates{1});
        end
    end

    sw_for_cluster = curr_sw(current_item.current_data{1,"cluster_idx"}{1},:); % get the windows where the cluster's spikes occured
    [~,median_amp_of_clust_per_candidate] = get_candidate_peaks(candidates{1},dir_with_ch_data,sw_for_cluster); %get the median amp of the cluster on other channels
    candidate_peaks = get_candidate_peaks(candidates{1},dir_with_ch_data,sw_for_cluster); %get the cluster peaks as they appear on the candidate channels
    candidates_mask= filter_candidates_based_on_cluster_avg_amp(median_amp_of_clust_per_candidate,dimension_medians); % filter out any candidate where the cluster is not strictly greater than the current channels
    candidates_mask = candidates_mask & not_done_dimension_mask; %ensure that the amplitude filter and the not done filter are both applied
    if sum(candidates_mask) ==0 %if no candidates meet the quota then we can just continue no refinement possible
        current_queue = current_queue.dequeue("no_new_candidates",true); %remove the current item from the queue, it's done
        continue;
    end

    
    local_candidates = candidates{1}; %get the candidates into a double array as opposed to cell array they exist in now
    og_channels = current_item.current_data{1,"channels"}{1}; %get the channels for the current queue item

    %use the alpha split to determine if there's any identifiable
    %splits/drifts, in all projections of the new 2 dimension projections
    %example of how the cell :
    %OG Dimensions: [A,B]
    %candidate dimensions: [C,D]
    %cell_array_of_new_channel_combos = {{[A,C],[A,D]},{[B,C],[B,D]}}
    %these are used to identify both a cleaner core and possible new
    %clusters that might have been lost initially
    [cell_array_of_new_clusters,new_core,loc_of_main_cluster_per_row,cell_array_of_new_channel_combos,dimensions_for_main]= identify_splits_using_alpha_shape(peaks, ...
        candidate_peaks(logical(candidates_mask)), ...
        "cluster_idx",current_item.current_data{1,"cluster_idx"}{1},...
        "candidate_peaks_already_filtered_down_to_cluster",true, ...
        "names_of_original_peak_channels",og_channels, ...
        "names_of_candidate_peak_channels",local_candidates(logical(candidates_mask)));


    %if the current item is an ancestor then we can pass it as the ancestor
    %to bulk enqueue
    %otherwise we pass the current item's ancestor to the all new clusters
    %being created

    %TO DO: NEED TO CHECK FOR PARENT CANDIDATES AND ADD THEM TO LOCAL
    %CANDIDATES IF THEY EXIST, VERY IMPORTANT !!!! DO NOT FORGET

    if ~isempty(current_item.parent_candidates)
        local_candidates = union(current_item.parent_candidates{1},candidates{1});
    end
    if current_item.is_ancestor
        %bulk enqueue is just a wrapper around enqueue so that we can take
        %all the data created for the new clusters created in the previous
        %step and cleanly process it
        current_queue = current_queue.bulk_enqueue(cell_array_of_new_clusters,...%bulk_enqueue(cell_array_of_new_clusters,
            current_item.current_data{1,"cluster_idx"}{1},...% og_cluster_idx,
            loc_of_main_cluster_per_row,...% loc_of_main_cluster,
            new_core,...% new_core
            local_candidates,...% parent_candidates,
            cell_array_of_new_channel_combos,...% new_channels,
            fp_to_aligned,...% fp_to_aligned)
            dimensions_for_main, ... %channels_for_main
            aligned, ... %aligned
            peaks,config,current_item, ...
            current_item.current_data{1,"timestamps"}{1}); %og_ts
    else
        current_queue = current_queue.bulk_enqueue(cell_array_of_new_clusters,...%bulk_enqueue(cell_array_of_new_clusters,
            current_item.current_data{1,"cluster_idx"}{1},...% og_cluster_idx,
            loc_of_main_cluster_per_row,...% loc_of_main_cluster,
            new_core,...% new_core
            local_candidates,...% parent_candidates,
            cell_array_of_new_channel_combos,...% new_channels,
            fp_to_aligned,...% fp_to_aligned)
            dimensions_for_main, ... %channels_for_main
            aligned, ... %aligned
            peaks,config, ...
            current_item.ancestor,...
            current_item.current_data{1,"timestamps"}{1}); %og_ts
    end

    current_queue = current_queue.dequeue(); %remove the current item to clear it from the queue
end


blind_pass_table = current_queue.final_refined_list;
end