function [] = preprocess_data_for_set_based_architecture(options)
arguments
    options.which_features = ["waveforms","cluster size","unclustered context"];
    options.alternate_parent_save_dir = "";
    options.blind_pass_table = [];
    options.number_of_shards_per_dataset = 5;
end
home_dir = cd("..");
cd("..")
cd("..");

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
        existing_variables = who(m);
    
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
            row_is_used = zeros(height(blind_pass_table),1);

            for i=1:height(the_curr_gc)
                number_of_group_mem_per_shard = ceil(the_curr_gc{i,"GroupCount"}/ options.number_of_shards_per_dataset);
                c1 = blind_pass_table{:,"discrete_acc"} == the_curr_gc{i,"discrete_acc"};
                c2 = ~row_is_used;
                c3 = ~already_used_in_some_shard;
                still_available = find(c2 & c1 & c3);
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
        %by necessity we overwrite current shard as to minimize loading time
        %assembling wf data reorders the table
        if ~ismember("waveforms",existing_variables) || ~ismember("current_shard",existing_variables)
            [wf_data,~,~,current_shard]= assemble_clusters_wf_into_single_structure(current_shard);
            m.waveforms = wf_data;
            m.current_shard = current_shard;
            clear wf_data
        end
        current_shard = m.current_shard;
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
end