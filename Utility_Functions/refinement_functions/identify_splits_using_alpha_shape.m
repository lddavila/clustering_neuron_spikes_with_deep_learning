function [cell_array_of_new_cluster_idxs,final_core,loc_of_main_cluster_per_combo,cell_array_of_new_channel_combos,dimensions_for_main] = identify_splits_using_alpha_shape(original_peaks,candidate_peaks,options)
arguments
    original_peaks double
    candidate_peaks cell
    options.cluster_idx = [];
    options.plot_result = false;
    options.names_of_original_peak_channels = [];
    options.names_of_candidate_peak_channels = [];
    options.candidate_peaks_already_filtered_down_to_cluster = false;
end



%ensure peaks are in column=channel, row = peak value
if size(original_peaks,1) < size(original_peaks,2)
    original_peaks = original_peaks.';
end
for i=1:length(candidate_peaks)
    curr_peaks = candidate_peaks{i};
    if class(curr_peaks) == "single"
        curr_peaks = double(curr_peaks);
    end
    if size(curr_peaks,1) < size(curr_peaks,2)
        curr_peaks = curr_peaks.';
    end
    candidate_peaks{i} = curr_peaks;
end

if ~isempty(options.cluster_idx)
    original_peaks = original_peaks(options.cluster_idx,:);
    for i=1:length(candidate_peaks)
        curr_peaks = candidate_peaks{i};
        if ~options.candidate_peaks_already_filtered_down_to_cluster
            curr_peaks = curr_peaks(options.cluster_idx);
        end
        candidate_peaks{i} = curr_peaks;
    end
end
cell_array_of_new_cluster_idxs = cell(size(original_peaks,2),length(candidate_peaks));
cell_array_of_new_channel_combos = cell(size(original_peaks,2),length(candidate_peaks));

loc_of_main_cluster_per_combo = nan(size(original_peaks,2),length(candidate_peaks));
size_of_main_cluster = nan(size(original_peaks,2),length(candidate_peaks));
origState = warning('off', 'MATLAB:alphaShape:DupPointsBasicWarnId');
if options.plot_result
    figure;
    scatter(original_peaks(:,1),original_peaks(:,2))
    title("Original Cluster Detected")
    if ~isempty(options.names_of_original_peak_channels)
        try
            xlabel("channel " + string(options.names_of_original_peak_channels(1)))
        catch
        end
    end

    if ~isempty(options.names_of_candidate_peak_channels)
        try
            ylabel("channel " + string(options.names_of_original_peak_channels(2)));
        catch
        end
    end
end
for i=1:size(original_peaks,2)
    x = original_peaks(:,i);
    for j=1:length(candidate_peaks)
        % figure;
        y = candidate_peaks{j};

        shp = alphaShape(x, y); % Creates default shape

        % Find the smallest alpha
        a_single = criticalAlpha(shp, 'all-points');

        % Set alpha well below that threshold to reveal the most aggressive
        % splits
        shp.Alpha = a_single * 0.3;


        num_splits = numRegions(shp);

        % Create an array to store the region ID for each point (0 = unassigned/isolated)
        point_region_id = zeros(size(x));
        new_cluster_idx = cell(1,num_splits);
        curr_loc = 0;
        curr_big_size = 0;
        for r = 1:num_splits
            % inShape checks if (x, y) lies inside or on the boundary of region 'r'
            is_in_region = inShape(shp, x, y, r);
            if sum(is_in_region) > curr_big_size
                curr_loc = r;
                curr_big_size = sum(is_in_region);
            end

            point_region_id(is_in_region) = r;
            new_cluster_idx{r} = find(is_in_region);

        end

        cell_array_of_new_cluster_idxs{i,j} = new_cluster_idx;
        if ~isempty(options.names_of_original_peak_channels) && ~isempty(options.names_of_candidate_peak_channels)
            cell_array_of_new_channel_combos{i,j} = [options.names_of_original_peak_channels(i),options.names_of_candidate_peak_channels(j)];
        end
        loc_of_main_cluster_per_combo(i,j) = curr_loc;
        size_of_main_cluster(i,j) = curr_big_size;
        if options.plot_result
            figure;
            % plot(shp, 'FaceAlpha', 0.2, 'EdgeColor', 'k'); hold on;
            gscatter(x, y, point_region_id);
            title(sprintf('Points Assigned to %d Regions', num_splits));
            if ~isempty(options.names_of_original_peak_channels)
                try
                    xlabel("channel " + string(options.names_of_original_peak_channels(i)))
                catch
                end
            end

            if ~isempty(options.names_of_candidate_peak_channels)
                try
                    ylabel("channel " + string(options.names_of_candidate_peak_channels(j)) +" (candidate)");
                catch
                end
            end
         end

    end
end
warning(origState)
%we expect that there will be 1 main core of the cluster which retains no
%matter what the split is (cluster collapse is an edge case here) and that
%we can use that inherently stable core regardless of dimension to get a
%cleaner version of the cluster
%we'll default to using the smallest version of the main core as the final
%core
[~, idx] = min(size_of_main_cluster, [], 'all', 'linear');
[row, col] = ind2sub(size(size_of_main_cluster), idx);
final_core = cell_array_of_new_cluster_idxs{row,col}{loc_of_main_cluster_per_combo(row,col)};
if ~isempty(options.names_of_original_peak_channels) && ~isempty(options.names_of_candidate_peak_channels)
    dimensions_for_main = [options.names_of_original_peak_channels,options.names_of_candidate_peak_channels(col)];
else
    dimensions_for_main = [];
end
end