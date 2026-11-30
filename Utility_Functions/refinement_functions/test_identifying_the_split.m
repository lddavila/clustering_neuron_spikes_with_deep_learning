% set up enviornment
[config,figure_dir] = set_up_figure_creation("name_of_calling_file","test_identifying_the_split");

% load data
bp_2_ch = load(fullfile(config.base_file_path, "Data","data_for_poster_figs","blind_pass_table_2_ch.mat"));
bp_2_ch = bp_2_ch.data_to_save;
% load the ground truth
ground_truth_cell_array = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","ground_truth.mat"));
% for local use only
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"/","\");
bp_2_ch.fp_to_aligned = strrep(bp_2_ch.fp_to_aligned,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"/","\");
bp_2_ch.fp_to_sorted_spike_windows_after_purges = strrep(bp_2_ch.fp_to_sorted_spike_windows_after_purges,"\scratch\10595\lddavila\clustering_neuron_spikes_with_deep_learning\Default_Results_Dir","F:\cluster_data");

%
bp_2_ch = add_highest_amplitude_channel_col(bp_2_ch,config);
% filter down to "bad" examples to display how we can improve them
only_bad = bp_2_ch(bp_2_ch.accuracy>50,:);
timestamps = importdata("C:\Users\ldd77\clustering_neuron_spikes_with_deep_learning\Data\1_600Neuron300SecondRecordingWithLevel1Noise\timestamps\timestamps.mat");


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
    
    [cell_array_of_new_clusters,new_core ]= identify_splits_using_alpha_shape(peaks,candidate_peaks,"cluster_idx",only_bad{i,"cluster_idx"}{1},"names_of_original_peak_channels","channel "+string(curr_ch),"names_of_candidate_peak_channels","candidate channel "+string(local_candidates));


    local_timestamps = only_bad{i,"timestamps"}{1};
    local_timestamps = local_timestamps(new_core);
    temp_table = table(only_bad{i,"Z Score"},only_bad{i,"Tetrode"},only_bad{i,"Cluster"},{local_timestamps}, ...
        'VariableNames', ...
        ["Z Score","Cluster","Tetrode","timestamps"]);

    config.ground_truth_cell_array = ground_truth_cell_array;
    temp_table = add_overlap_percentage_col_and_max_overlap_unit_optimized(temp_table,config,timestamps);
    temp_table = add_accuracy_col(config,temp_table);

    disp("old");
    disp(only_bad(i,["Z Score","Tetrode","Cluster","accuracy","tp","fp","fn"]));
    disp("new");
    disp(temp_table(1,["Z Score","Tetrode","Cluster","accuracy","tp","fp","fn"]));
    for j=1:size(peaks,1)
        for k=1:length(candidate_peaks)
            plot_peaks(peaks,only_bad{i,"cluster_idx"}{1}, ...
                "leave_fig_open",true,...
                "ground_truth",ground_truth_cell_array,...
                "cluster_spike_windows",sw_for_cluster,...
                "color_by_ground_truth",true, ...
                "Max_Overlap_unit",only_bad{i,"Max_Overlap_Unit"},"plot_unclustered",false);

            title("before");

            local_cluster_idx = only_bad{i,"cluster_idx"}{1};
            local_cluster_idx = local_cluster_idx(new_core);
            plot_peaks([peaks(j,:).',candidate_peaks{k}],local_cluster_idx, ...
                "leave_fig_open",true,...
                "ground_truth",ground_truth_cell_array,...
                "cluster_spike_windows",sw_for_cluster(new_core,:),...
                "color_by_ground_truth",true, ...
                "Max_Overlap_unit",only_bad{i,"Max_Overlap_Unit"},"plot_unclustered",false);

            title("after");
        end
    end
    % end
end
