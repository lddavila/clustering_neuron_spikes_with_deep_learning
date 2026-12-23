function [blind_pass_table] = assemble_bp_table_for_set_based_models(options)
arguments
    options.blind_pass_table = [];
    options.config = [];
    options.is_local = false;
end
config = options.config;
if ~isempty(options.blind_pass_table)
    blind_pass_table = options.blind_pass_table;
elseif isempty(options.blind_pass_table) && ~options.is_local
    parent_save_dir = config.parent_save_dir;
    parent_save_dir = fullfile(parent_save_dir,"bp_tables_to_use");
    all_blind_pass_tables = struct2table(dir(fullfile(parent_save_dir,"blind_pass_table*.mat")));
    all_blind_pass_tables.folder = string(all_blind_pass_tables.folder);
    all_blind_pass_tables.name = string(all_blind_pass_tables.name);
    blind_pass_table = [];
    in_common = ["Z Score"
        "Tetrode"
        "fp_to_aligned"
        "fp_to_cleaned_clusters"
        "fp_to_reg_timestamps_of_the_spikes"
        "fp_to_reg_timestamps"
        "fp_to_sorted_spike_windows_after_purges"
        "fp_to_timestamps_rtvals"
        "cluster_idx"
        "Cluster"
        "timestamps"
        "Max_Overlap_perc_With_Unit"
        "Max_Overlap_Unit"
        "overlap_perc_with_all_units"
        "accuracy"
        "tp"
        "fn"
        "fp"
        "rec_label"];
    for i=1:height(all_blind_pass_tables)
        curr_bp_table = load(fullfile(all_blind_pass_tables{i,"folder"},all_blind_pass_tables{i,"name"}));
        curr_bp_table = curr_bp_table.data_to_save;
        curr_bp_table.rec_label = repelem(all_blind_pass_tables{i,"name"},height(curr_bp_table),1);
        blind_pass_table = [blind_pass_table;curr_bp_table(:,in_common)];
        fprintf("loaded %i / %i blind pass tables\n",i,height(all_blind_pass_tables));
    end
end
end