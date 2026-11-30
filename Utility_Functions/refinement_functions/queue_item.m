classdef queue_item
    properties
        ancestor  %this is the cluster the current cluster came fron
        parent_candidates cell %is the candidates of object's parent so we can check if we have reached terminal state yet
        current_data table
        is_ancestor double
        is_new_main double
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
        end
    end
end
