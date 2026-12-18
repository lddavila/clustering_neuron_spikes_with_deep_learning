function [blind_pass_table] = get_cluster_size(blind_pass_table)
blind_pass_table.cluster_size = cellfun(@length,blind_pass_table.cluster_idx);
end