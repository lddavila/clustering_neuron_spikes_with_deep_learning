classdef queue_item
    properties
        ancestor  %this is the cluster the current cluster came fron
        parent_candidates cell %is the candidates of object's parent so we can check if we have reached terminal state yet
        current_data table
        is_ancestor double
        is_new_main double
        parent_cluster
    end
    methods
        function obj = queue_item(options)
            arguments
                options.blind_pass_table = [];
                options.z_score = NaN;
                options.tetrode = NaN;
                options.cluster = NaN;
                options.cluster_idx = {};
                options.is_ancestor = false;
                options.candidates = [];
                options.parent_candidates = {};
                options.is_new_main = false;
                options.ancestor = NaN;
                options.parent_cluster = [];
            end

            if ~isempty(options.blind_pass_table)
                current_data_table = options.blind_pass_table;
            else
                names_to_use = ["Z Score","Tetrode","Cluster","cluster_idx"];
                current_data_table = table(options.z_score,options.tetrode,options.cluster,options.cluster_idx,...
                    'VariableNames',names_to_use);
            end
            obj.current_data = current_data_table;
            obj.is_ancestor = options.is_ancestor;
            obj.parent_candidates = options.parent_candidates;
            obj.is_new_main = options.is_new_main;
            obj.ancestor = options.ancestor;
            obj.parent_cluster = options.parent_cluster;
        end
        function answer= check_if_identical_to_parent(obj)

            parent = obj.parent_cluster;
            if isempty(parent)
                answer = false;
                return;
            end

            current_data_cluster_idx = obj.current_data{1,"cluster_idx"}{1};
            parent_data_cluster_idx = parent.current_data{1,"cluster_idx"}{1};

            %if the new cluster is less than 1% different from the old then
            %its probably close enough to just eliminate entirely
            size_of_parent = length(parent_data_cluster_idx);
            differences = setdiff(parent_data_cluster_idx,current_data_cluster_idx);
            if ((length(differences)/size_of_parent) < 0.01)
                answer = true;
                return;
            end


            length_of_parent = parent.current_data{1,"cluster_idx"}{1};
            length_of_ob = obj.current_data{1,"cluster_idx"}{1};
            if length_of_parent ~= length_of_ob
                answer = false;
                return
            end


            if all(current_data_cluster_idx==parent_data_cluster_idx)
                answer = true;
                return;
            end
            answer = false;
        end
    end
end
