% set up enviornment
[config,figure_dir] = set_up_figure_creation("name_of_calling_file","create_cleaning_and_dimension_optimization_panel");

%% load data
bp_2_ch = load(fullfile(config.base_file_path, "Data","data_for_poster_figs","blind_pass_table_2_ch.mat"));
bp_2_ch = bp_2_ch.data_to_save;
%% load the ground truth
ground_truth_cell_array = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","ground_truth.mat"));
%% for local use only
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"/","\");
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");

%% 
bp_2_ch = add_highest_amplitude_channel_col(bp_2_ch,config);
%% filter down to "bad" examples to display how we can improve them
only_bad = bp_2_ch(bp_2_ch.accuracy>50,:);



%% 
close all;
number_of_surrounding_candidates_to_check = 4;
spike_windows_dir = fullfile(config.data_dir,"data_for_poster_figs");
dir_with_ch_data = fullfile(config.data_dir,"data_for_poster_figs");

illustrative_rows = [116];% hard code the row that has the example we want on the poster
for i=illustrative_rows
    curr_aligned_fp = only_bad{i,"fp_to_aligned"};
    curr_aligned = load(curr_aligned_fp);
    curr_aligned = curr_aligned.data_to_save;
    peaks = get_peaks(curr_aligned,true);
    cluster_peaks = peaks(:,only_bad{i,"cluster_idx"}{1});
    dimension_medians = median(cluster_peaks,2);

    curr_sw_fp = only_bad{i,"fp_to_sorted_spike_windows_after_purges"};
    candidates = find_potential_candidates(only_bad(i,:),"max_number_candidates",number_of_surrounding_candidates_to_check);
    curr_sw = importdata(curr_sw_fp);
    sw_for_cluster = curr_sw(only_bad{i,"cluster_idx"}{1},:);
    [~,median_amp_of_clust_per_candidate] = get_candidate_peaks(candidates{1},dir_with_ch_data,sw_for_cluster);
    candidate_peaks = get_candidate_peaks(candidates{1},dir_with_ch_data,curr_sw);
    candidates_mask= filter_candidates_based_on_cluster_avg_amp(median_amp_of_clust_per_candidate,dimension_medians);

    curr_ch = only_bad{i,"channels"}{1};

    if sum(candidates_mask) ==0
        continue;
    end
    local_candidates =candidates{1};
    % plot_peaks(peaks,only_bad{i,"cluster_idx"}{1},"ask_for_input",true,"dir_to_save_fig_to",figure_dir)
    for j=1:length(candidate_peaks)
        if ~candidates_mask(j)
            continue;
        end
        new_peaks = [peaks;candidate_peaks{j}.'];
        new_ch = candidates;
        save_name = sprintf("row_%i_z_score_%i_tetrode_%s_cluster_%i_combined_w_%i",i,only_bad{i,"Z Score"},only_bad{i,"Tetrode"},only_bad{i,"Cluster"},local_candidates(j));
        plot_peaks(new_peaks,only_bad{i,"cluster_idx"}{1}, ...
            "ask_for_input",true, ...
            "dir_to_save_fig_to",figure_dir, ...
            "channels",[curr_ch,local_candidates(j)], ...
            "leave_fig_open",false,...
            "ground_truth",ground_truth_cell_array,...
            "cluster_spike_windows",sw_for_cluster,...
            "color_by_ground_truth",true, ...
            "save_name",save_name,...
            "Max_Overlap_unit",only_bad{i,"Max_Overlap_Unit"},"plot_unclustered",false);
    end
end

