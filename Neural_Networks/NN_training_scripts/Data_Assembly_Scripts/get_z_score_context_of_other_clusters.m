function [] = get_z_score_context_of_other_clusters(other_clusters_on_config,aligned,curr_cluster)

for i=1:size(aligned,1)
    mean_of_current_cluster = mean(squeeze(aligned(i,curr_cluster,:).'));
    std_of_current_cluster = std(squeeze(aligned(i,curr_cluster,:).'));
end
end