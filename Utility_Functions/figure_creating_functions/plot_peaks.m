function [] = plot_peaks(peaks,cluster_idx,options)
arguments
    peaks double
    cluster_idx
    options.color_by_cluster = true;
    options.color_by_ground_truth = false;
    options.ground_truth = []
    options.draw_cluster_boundary = false;
    options.single_panel = true;
    options.channels = [];
    options.leave_fig_open = true;
    options.save_fig = false;
    options.dir_to_save_fig_to = "";
    options.ask_for_input = false;
    options.save_name = "plot_you_just_created";
    options.legend_only_on_last = true;
    options.cluster_spike_windows = [];
    options.Max_Overlap_unit = NaN;
    options.plot_unclustered = true;
    options.format_for_poster = false;
end

%ensure peaks is in a num_of_channels x number_of_peaks format
if size(peaks,1) > size(peaks,2)
    peaks = peaks.';
end

if isempty(options.ground_truth) && options.color_by_ground_truth
    options.color_by_ground_truth = false;
    disp("No ground truth provided, cannot color by ground truth")
end

if isempty(options.cluster_spike_windows) && options.color_by_ground_truth
    options.color_by_ground_truth = false;
    disp("No spike windows provided, cannot color by ground truth")
end

if options.save_fig && options.dir_to_save_fig_to == ""
    options.save_fig = false;
    disp("No directory provided to save figures to, will not save");
end

if options.color_by_ground_truth
    options.color_by_cluster = false;
end

if class(cluster_idx) ~= "cell"
    cluster_idx = {cluster_idx};
end

combinations_of_dims = nchoosek(1:1:size(peaks,1),2);

if options.single_panel
    f =figure('units','normalized','outerposition',[0 0 1 1]);
    tiledlayout("flow");
end
for i=1:size(combinations_of_dims,1)
    if ~options.single_panel
        f = figure;
    else
        nexttile();
    end
    dim_1 = combinations_of_dims(i,1);
    dim_2 = combinations_of_dims(i,2);

    x_data = peaks(dim_1,:).';
    y_data = peaks(dim_2,:).';
    if options.plot_unclustered
        scatter(x_data,y_data,3,[.7 .7 .7],"filled","o","DisplayName","Unclustered");
    end
    hold on;
    cluster_colors = distinguishable_colors(length(cluster_idx));
    for j=1:length(cluster_idx)
        cluster_x = x_data(cluster_idx{j});
        cluster_y = y_data(cluster_idx{j});
        if options.color_by_ground_truth
            [gt_idx,cluster_colors,legend_labels] = get_map_of_cluster_idxs_to_ground_truth(options.ground_truth,options.cluster_spike_windows,"max_overlap_unit",options.Max_Overlap_unit);
            for k=length(gt_idx):-1:1
                if isempty(gt_idx{k})
                    continue;
                end
                cluster_x_gt = cluster_x(gt_idx{k});
                cluster_y_gt = cluster_y(gt_idx{k});
                scatter(cluster_x_gt,cluster_y_gt,3,cluster_colors(k,:),"filled",'o','DisplayName',legend_labels(k));
            end
        else
            scatter(cluster_x,cluster_y,3,cluster_colors(j,:),"filled","o");
        end
    end
    if ~options.legend_only_on_last
        legend()
    end


    if isempty(options.channels)
        xlabel("Dimension "+string(dim_1) +" peaks");
        ylabel("Dimension "+string(dim_2)+" peaks");
    else
        xlabel("Channel " +string(options.channels(dim_1))+" peaks");
        ylabel("Channel " +string(options.channels(dim_2))+" peaks");
    end

    if options.legend_only_on_last && i==size(combinations_of_dims,1)
        legend();
    end
    if options.format_for_poster
        format_poster_fig();
    end
    if options.save_fig
        save_plots_in_all_formats(f,fullfile(options.dir_to_save_fig_to,options.save_name));
    end

    if ~options.leave_fig_open && ~options.single_panel
        close(f)
    end

    
end
if options.ask_for_input
    response = input("do you want to save this figure? (y/n)",'s');
    if response == "yes" || response == "y"
        options.save_fig = true;
        new_save_name = input("provide a custom name? ('whatever name you want the figure to be saved as'/'')",'s');
        if new_save_name~=""
            options.save_name = new_save_name;
        end
    end


else
end
if options.save_fig
    save_plots_in_all_formats(f,fullfile(options.dir_to_save_fig_to,options.save_name));
end
if ~options.leave_fig_open
    close(f)
end
end