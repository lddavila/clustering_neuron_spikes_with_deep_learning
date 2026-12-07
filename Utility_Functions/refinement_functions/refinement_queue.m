classdef refinement_queue
    properties
        items_in_queue cell %the actual queue 
        queue_length = 0;
        final_refined_list = {};

    end
    methods
        function obj = refinement_queue(blind_pass_table)
            obj.items_in_queue = {};
            if nargin==1
                for i=1:height(blind_pass_table)
                    current_item = queue_item("blind_pass_table",blind_pass_table(i,:),"is_ancestor",true);
                    obj = obj.enqueue(current_item);
                end
            end
            
        end
        function obj = enqueue(obj,item_to_append)
            obj.items_in_queue{end+1} = item_to_append;
            obj.queue_length = obj.queue_length +1;
        end
        function obj = bulk_enqueue(obj,cell_array_of_new_clusters,og_cluster_idx,loc_of_main_cluster,new_core,parent_candidates,new_channels,fp_to_aligned,channels_for_main,aligned,peaks,config,parent,og_ts)
           
            for i=1:size(cell_array_of_new_clusters,1)
                for j=1:size(cell_array_of_new_clusters,2)
                    current_dim = cell_array_of_new_clusters{i,j};
                    for k=1:length(current_dim)
                        % if k==loc_of_main_cluster(i)
                        %     continue;
                        % end
                        if length(current_dim{k}) <100
                            continue;
                        end
                        temp_table = table({og_cluster_idx(current_dim{k})},new_channels(i,j),fp_to_aligned,{og_ts(current_dim{k})},'VariableNames',["cluster_idx","channels","fp_to_aligned","timestamps"]);

                        temp_table = add_highest_amplitude_channel_col(temp_table,config,"aligned",aligned,"peaks",peaks,"use_parallel",false);
                        if config.has_ground_truth && config.debug_with_ground_truth
                            timestamps = importdata(config.TIMESTAMP_FP);
                            temp_table = add_overlap_percentage_col_and_max_overlap_unit_optimized(temp_table,config,timestamps,false,false);
                            temp_table = add_accuracy_col(config,temp_table,1);
                        end
                        temp_queue_item = queue_item("blind_pass_table",temp_table,"parent_candidates",{parent_candidates},"parent_cluster",parent);

                        obj = obj.enqueue(temp_queue_item);
                    end
                end
            end

            % new_main_table = table({og_cluster_idx(new_core)},{channels_for_main},fp_to_aligned,'VariableNames',["cluster_idx","channels","fp_to_aligned"]);
            % new_main_table = add_highest_amplitude_channel_col(new_main_table,config,"aligned",aligned,"peaks",peaks,"use_parallel",false);
            
            %if they have a parent that is equivalent to the current
            %cluster then we have reached a terminal state and should not
            %enqueue

            % new_queue_item = queue_item("blind_pass_table",new_main_table,"parent_candidates",{parent_candidates},"is_new_main",true,"parent_cluster",parent);
            % 
            % obj = obj.enqueue(new_queue_item);
            % obj = obj.dequeue;
        end
        function obj = dequeue(obj,options)
            arguments
                obj
                options.no_new_candidates = false;
            end
            item_up_for_dequeue = obj.items_in_queue{1};

            %TO DO HERE:
            %some mechanism needs to exist for dequeued items to decide whether we
            %1.) try clustering with the core identified
            %2.) don't recluster move right to grading
            %3.) throw away completely and don't add to either list

            %i think logically that if the item is an ancestor (the
            %original cluster we tried to refine), then we do not need to
            %keep it as it is already clustered and graded so there's
            %no point in storing it for anything

            %items that reach a stable state will be added to the final
            %returned list
            if options.no_new_candidates || item_up_for_dequeue.check_if_identical_to_parent()
                item_to_add = obj.items_in_queue{1}.current_data;
                obj.final_refined_list{end+1} = item_to_add;
            end

            %if a cluster is a new main then we add it to the list of
            %clusters to regrade (maybe to the list of data that needs to
            %be entirely reclustered)
            obj.items_in_queue = obj.items_in_queue(2:end);
            obj.queue_length = obj.queue_length -1;
        end
        
    end
end