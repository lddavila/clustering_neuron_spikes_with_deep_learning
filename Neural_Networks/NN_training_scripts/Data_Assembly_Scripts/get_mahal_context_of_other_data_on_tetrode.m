function [] = get_mahal_context_of_other_data_on_tetrode(aligned,ref_cluster_idx,other_cluster_idx)
%should we include context from all clusters on this tetrode regardless of
%the z score or should we specify that we should only compare clusters that are detected
% on the same tetrode and same z scores? Decisions decisions

ref_cluster_x = squeeze(aligned(1,ref_cluster_idx,:));
ref_cluster_x = ref_cluster_x(:,47); %location of peak on aligned waveforms
ref_cluster_y = squeeze(aligned(2,ref_cluster_idx,:));
ref_cluster_y = ref_cluster_y(:,47);
cell_array_of_mahal = cell(length(other_cluster_idx),1);
unclustered_idxs = 1:1:size(aligned,2);
unclustered_idxs = setdiff(unclustered_idxs,ref_cluster_idx);
for i=1:length(other_cluster_idx)

    other_cluster_x = squeeze(aligned(1,other_cluster_idx{i},:));
    other_cluster_x = other_cluster_x(:,47);
    other_cluster_y = squeeze(aligned(2,other_cluster_idx{i},:));
    other_cluster_y = other_cluster_y(:,47);
    cell_array_of_mahal{i} = mahal([ref_cluster_x,ref_cluster_y],[other_cluster_x,other_cluster_y]);
    unclustered_idxs = setdiff(unclustered_idxs,other_cluster_idx{i});
end
 
unclustered_x = squeeze(aligned(1,unclustered_idxs,:));
unclustered_x = unclustered_x(:,47);
unclustered_y = squeeze(aligned(2,unclustered_idxs,:));
unclustered_y = unclustered_y(:,47);
unclustered_mahal = mahal([ref_cluster_x,ref_cluster_y],[unclustered_x,unclustered_y]);

all_clustered_mahal = vertcat(cell_array_of_mahal{:});
percentiles_of_clusters = prctile(all_clustered_mahal,0:10:100);
percentiles_of_unclustered = prctile(unclustered_mahal,0:10:100);

%okay now that we know roughly where every 10 percentiles of clusters is
%located then we should now sample the data for context info
%this hopefully serves to give us context for another neural network for
%the set based architecture neural network

%get randomly sampled unclustered

end