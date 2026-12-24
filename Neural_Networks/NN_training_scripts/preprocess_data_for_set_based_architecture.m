function [] = preprocess_data_for_set_based_architecture(options)
arguments
    options.alternate_parent_save_dir = "";
    options.blind_pass_table = [];
    options.number_of_shards_per_dataset = 5;
end
home_dir = cd("..");
cd("..")

addpath(genpath(fullfile(pwd,"Neural_Networks/")));
addpath(genpath(fullfile(pwd,"Grading_scripts")));
addpath(genpath(fullfile(pwd,"clustering-master")));
addpath(genpath(fullfile(pwd,"Utility_Functions")));

cd(home_dir);
config = spikesort_config();
if options.alternate_parent_save_dir ~= ""
    config.parent_save_dir = options.alternate_parent_save_dir;
end
if isempty(options.blind_pass_table)
    blind_pass_table = assemble_bp_table_for_set_based_models("blind_pass_table",options.blind_pass_table,"config",config);
else
    blind_pass_table = options.blind_pass_table;
end
blind_pass_table = get_cluster_size(blind_pass_table);
blind_pass_table(blind_pass_table.cluster_size==1,:) = [];
rng(0)
blind_pass_table.discrete_acc = discretize(blind_pass_table.accuracy,0:1:100);
split_data = partition_bp_tables(blind_pass_table,false,"split_into_test_train_val",true);

save_dir = create_a_file_if_it_doesnt_exist_and_ret_abs_path(fullfile(config.parent_save_dir,"preprocess_data_for_set_based_architecture"));
which_data_set = ["training","testing","validation"];

for k=1:length(which_data_set)
    blind_pass_table = split_data{k};
    unedited_bp_table = blind_pass_table;
    if which_data_set(k)=="training"
        blind_pass_table = equalize_classes(blind_pass_table,"class_to_use","discrete_acc","minimum_class_count",100);
    end
    blind_pass_table.shard_idx = (1:1:height(blind_pass_table)).';
    already_used_in_some_shard = zeros(height(blind_pass_table),1);
    ideal_number_of_rows_per_shard = ceil(height(blind_pass_table) / options.number_of_shards_per_dataset);
    beginning = 1;
    ending = ideal_number_of_rows_per_shard;
    for shard_counter=1:options.number_of_shards_per_dataset
        save_name = fullfile(save_dir,which_data_set(k)+"_shard_"+string(shard_counter)+".mat");
        if ~isfile(save_name)
            sample_var = 1;
            save(save_name,"sample_var",'-v7.3'); %only used to prevent the initial save from saving entire workspace
        end
        m = matfile(save_name, 'Writable', true);
        existing_variables = string(who(m));

        if ~ismember("current_shard",existing_variables) %if shard is not already created in file
            if k==1
                %this whole branch is just to ensure that if the data being sharded
                %is the training data then you have to take extra care to ensure
                %that every shard has equally distributed training data cause if
                %you leave it to random then you might end up with one shard being
                %full of low accuracy and the other full of high accuracy which
                %would make the neural network learning worse as it might learn one
                %policy on one shard then forget that policy and learn a new one
                %when training on a different shard
                the_curr_gc = groupcounts(blind_pass_table,"discrete_acc");

                idxs_to_use_for_curr_shard = [];


                for i=1:height(the_curr_gc)
                    number_of_group_mem_per_shard = ceil(the_curr_gc{i,"GroupCount"}/ options.number_of_shards_per_dataset);
                    c1 = blind_pass_table{:,"discrete_acc"} == the_curr_gc{i,"discrete_acc"};
                    c3 = ~already_used_in_some_shard;
                    still_available = find(c1 & c3);
                    rand_idxs = randperm(length(still_available), min(number_of_group_mem_per_shard,length(still_available)));
                    idxs_to_use_for_curr_shard = [idxs_to_use_for_curr_shard;still_available(rand_idxs)];
                end
            else
                idxs_to_use_for_curr_shard = ...
                    beginning:min(ending,height(blind_pass_table));

                beginning = ending + 1;
                ending = ending + ideal_number_of_rows_per_shard;
            end
            already_used_in_some_shard(idxs_to_use_for_curr_shard) = 1;
            current_shard = blind_pass_table(idxs_to_use_for_curr_shard,:);
            m.current_shard = current_shard;
        else
            current_shard = m.current_shard;
            already_used_in_some_shard(current_shard.shard_idx) = 1;
        end
        %no longer need to overwrite current shard since
        %assemble_clusters_wf_into_single_structure now preserves the shard
        %order
        if ~ismember("waveforms",existing_variables) || ~ismember("current_shard",existing_variables)
            [wf_data]= assemble_clusters_wf_into_single_structure(current_shard);
            m.waveforms = wf_data;
            clear wf_data
        end

        existing_variables = who(m);

        if ~ismember("cluster_size",existing_variables) && ismember("current_shard",existing_variables)
            current_shard = get_cluster_size(current_shard);
            cluster_size = current_shard.cluster_size;
            m.cluster_size = cluster_size;
        end

        if ~ismember("unclustered_context_vertical",existing_variables)
            cell_array_of_unclustered_context = get_out_context(current_shard,unedited_bp_table,"method","vertical");
            m.unclustered_context_vertical = cell_array_of_unclustered_context;
            clear cell_array_of_unclustered_context;
        end

        if ~ismember("unclustered_context_horizontal",existing_variables)
            cell_array_of_unclustered_context = get_out_context(current_shard,unedited_bp_table,"method","horizontal");
            m.unclustered_context_horizontal = cell_array_of_unclustered_context;
            clear cell_array_of_unclustered_context;
        end

        if ~ismember("clustered_context_vertical",existing_variables)
            [~,cell_array_of_clustered_context] = get_out_context(current_shard,unedited_bp_table,"method","vertical");
            m.clustered_context_vertical = cell_array_of_clustered_context;
        end
        if ~ismember("clustered_context_horizontal",existing_variables)
            [~,cell_array_of_clustered_context] = get_out_context(current_shard,unedited_bp_table,"method","horizontal");
            m.clustered_context_horizontal = cell_array_of_clustered_context;
        end
    end

end

%with the data now sharded we should now normalize all data sets based on
%the training sets
%which_data_set = ["training","testing","validation"];
training_tables = struct2table(dir(fullfile(save_dir),"training_shard*"));
training_tables.name = string(training_tables.name);
training_tables.folder = string(training_tables.folder);
validation_tables = struct2table(dir(fullfile(save_dir),"validation_shard*"));
validation_tables.name = string(validation_tables.name);
validation_tables.folder = string(validation_tables.folder);
testing_tables = struct2table(dir(fullfile(save_dir),"testing_shard*"));
testing_tables.name = string(testing_tables.name);
testing_tables.folder = string(testing_tables.folder);

%first get the running totals of every feature
all_variables_across_all_shards = ["waveforms","unclustered_context_vertical","unclustered_context_horizontal","clustered_context_vertical","clustered_context_horizontal","cluster_size"];
cell_array_of_sum = cell(length(all_variables_across_all_shards),1);
cell_array_of_squared_sum = cell(length(all_variables_across_all_shards),1);
cell_array_of_instance_counters = cell(length(all_variables_across_all_shards),1);


for j = 1:length(all_variables_across_all_shards)
    cell_array_of_sum{j} = [];
    cell_array_of_squared_sum{j} = [];
    cell_array_of_instance_counters{j} = 0;
end
for i=1:height(training_tables)
    m = matfile(fullfile(training_tables{i,"folder"},training_tables{i,"name"}), 'Writable', true);
    existing_variables = string(who(m));
    existing_variables(existing_variables=="sample_var") =[]; %remove the sample var since it was irrelevant
    for j=1:length(existing_variables)
        %every cluster gets its own mean waveform and then take the mean of
        %each of those waveforms to get a mean waveform where all clusters
        %contribute equally
        idx_to_use = find(existing_variables(j)==all_variables_across_all_shards);
        if existing_variables(j)=="waveforms" ||existing_variables(j)=="unclustered_context_vertical" || existing_variables(j)=="unclustered_context_horizontal" ||existing_variables(j)=="clustered_context_vertical" || existing_variables(j)=="clustered_context_horizontal"
            if existing_variables(j)=="waveforms"
                wf_data = m.waveforms;
            elseif existing_variables(j)=="unclustered_context_vertical"
                wf_data = m.unclustered_context_vertical;
            elseif existing_variables(j)=="unclustered_context_horizontal"
                wf_data = m.unclustered_context_horizontal;
            elseif existing_variables(j)=="clustered_context_vertical"
                wf_data = m.clustered_context_vertical;
            elseif existing_variables(j)=="clustered_context_horizontal"
                wf_data = m.clustered_context_horizontal;
            else
                disp("something went wrong and nothing was loaded")
                disp(existing_variables(j));
            end
            local_mw = zeros(length(wf_data),size(wf_data{1},2));
            for k=1:length(wf_data)
                local_mw(k,:) = mean(wf_data{k},1);
            end
            cell_array_of_sum{idx_to_use} = cell_array_of_sum{idx_to_use}+sum(local_mw,1);
            cell_array_of_squared_sum{idx_to_use} = cell_array_of_squared_sum{idx_to_use}+sum(local_mw.^2,1);
            cell_array_of_instance_counters{idx_to_use} = cell_array_of_instance_counters{idx_to_use}+length(wf_data);
            clear wf_data
        elseif existing_variables(j)=="cluster_size"
            cluster_size = m.cluster_size;
            cell_array_of_sum{idx_to_use} = cell_array_of_sum{idx_to_use}+sum(cluster_size,"all");
            cell_array_of_squared_sum{idx_to_use} = cell_array_of_squared_sum{idx_to_use} + sum(cluster_size.^2,"all");
            cell_array_of_instance_counters{idx_to_use} =cell_array_of_instance_counters{idx_to_use} + length(cluster_size);
        else
        end
    end
end

% with all of the sum and variance computed we can now calculate the global
% markers
global_mean = cell(length(all_variables_across_all_shards),1);
global_std = cell(length(all_variables_across_all_shards),1);
global_variance = cell(length(all_variables_across_all_shards),1);

for j = 1:length(all_variables_across_all_shards)

    if isempty(cell_array_of_sum{j})
        continue
    end

    N = cell_array_of_instance_counters{j};

    global_mean{j} = cell_array_of_sum{j} ./ N;

    global_variance{j} = ...
        cell_array_of_squared_sum{j} ./ N ...
        - global_mean{j}.^2;

    global_std{j} = sqrt(max(global_variance{j},0));

    % Prevent division by zero
    global_std{j}(global_std{j} == 0) = 1;

end

global_stats_dir = create_a_file_if_it_doesnt_exist_and_ret_abs_path(fullfile(save_dir,"global_stats"));
global_stats_file = fullfile(global_stats_dir,"mean_std_and_var.mat");
save(global_stats_file,"global_std","global_variance","global_mean");

%now actually normalize
tables_object = {training_tables,validation_tables,testing_tables};
for i=1:length(tables_object)
    curr_table = tables_object{i};
    for j=1:height(curr_table)
        m = matfile(fullfile(curr_table{i,"folder"},curr_table{i,"name"}), 'Writable', true);
        existing_variables = string(who(m));

        new_save_name = fullfile(curr_table{i,"folder"},"normalized_"+curr_table{i,"name"});
        if isfile(new_save_name)
            delete(new_save_name);
        end

        sample_var = 1;
        save(new_save_name,"sample_var",'-v7.3');
        m_new = matfile(new_save_name, 'Writable', true);
        for k=1:length(existing_variables)
            curr_data = m.(existing_variables(k));
            if existing_variables(k) == "sample_var" || existing_variables(k)=="current_shard"
                m_new.(existing_variables(k)) = curr_data;
                clear curr_data;
                continue;
            end
            idx_of_data = find(existing_variables(k) == all_variables_across_all_shards);
            if isempty(idx_of_data)
                error("Unexpected variable encountered: %s",existing_variables(k));
            end
            the_mean = global_mean{idx_of_data};
            the_std = global_std{idx_of_data};
            if iscell(curr_data)
                for q=1:length(curr_data)
                    curr_data{q} = (curr_data{q} - the_mean) ./ the_std;
                end
            else
                curr_data = (curr_data - the_mean) ./ the_std;
            end
            m_new.(existing_variables(k)) = curr_data;
            clear curr_data;
        end
    end

end
end