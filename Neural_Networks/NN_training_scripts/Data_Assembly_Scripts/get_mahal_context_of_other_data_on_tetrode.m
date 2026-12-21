function [sampled_unclustered_wf,sampled_other_clust_wfs] = get_mahal_context_of_other_data_on_tetrode(aligned,ref_cluster_idx,other_cluster_idx,options)
arguments
    aligned double %the waveforms
    ref_cluster_idx double %the current cluster you are getting context on
    other_cluster_idx cell %every other cluster that was found on this tetrode
    options.sampling_ratios = [.5 .25 .25]; %the proportions we'll use for sampling context data
                                            %should sum to 1    
    options.percentiles_to_calculate = [1,10,50,75]; %the percentiles you wish to sample the context by
                                                   %must be bound by 1-100
                                                   %this length should be
                                                   %equal to
                                                   %(options.sampling_ratios+1)
                                                   %using default vaules
                                                   % 500/1000 wf will come
                                                   % from values from
                                                   % 1-10th percentile
                                                   %250/1000 will come from
                                                   %10-50th percentile
                                                   %250/1000 will come from
                                                   %between the 50th to
                                                   %75th percentile
   options.num_of_wf_to_sample = 1000;
end

if sum(options.sampling_ratios) ~= 1
    disp("sampling_ratios argument amounts to not sum to 1, aborting")
    return;
end

%should we include context from all clusters on this tetrode regardless of
%the z score or should we specify that we should only compare clusters that are detected
% on the same tetrode and same z scores? Decisions decisions

ref_cluster_x = squeeze(aligned(1,ref_cluster_idx,:)); %first channel 
ref_cluster_x = ref_cluster_x(:,47); %location of peak on aligned waveforms
ref_cluster_y = squeeze(aligned(2,ref_cluster_idx,:));
ref_cluster_y = ref_cluster_y(:,47);
unclustered_idxs = 1:1:size(aligned,2); %number of waveforms on the aligned object
unclustered_idxs = setdiff(unclustered_idxs,ref_cluster_idx); % removes the ref cluster waveforms 
for i=1:length(other_cluster_idx) %separate clustered from unclustered
    unclustered_idxs = setdiff(unclustered_idxs,other_cluster_idx{i});
end

unclustered_x = squeeze(aligned(1,unclustered_idxs,:)); %the first dimension
unclustered_x = unclustered_x(:,47); %the peak location
unclustered_y = squeeze(aligned(2,unclustered_idxs,:)); %the second dimension
unclustered_y = unclustered_y(:,47); %the peak location
unclustered_mahal = mahal([unclustered_x,unclustered_y],[ref_cluster_x,ref_cluster_y]);


percentiles_of_unclustered = prctile(unclustered_mahal,options.percentiles_to_calculate);

clustered_idxs = setdiff(1:1:size(aligned,2),unclustered_idxs);
clustered_idxs = setdiff(clustered_idxs,ref_cluster_idx);
clustered_x = squeeze(aligned(1,clustered_idxs,:)); %the first dimension
clustered_x = clustered_x(:,47); %the peak location
clustered_y = squeeze(aligned(2,clustered_idxs,:)); %the second dimension
clustered_y = clustered_y(:,47); %the peak location
clustered_mahal = mahal([clustered_x,clustered_y],[ref_cluster_x,ref_cluster_y]);
percentiles_of_clustered = prctile(clustered_mahal,options.percentiles_to_calculate);



%get randomly sampled unclustered
number_remaining = options.num_of_wf_to_sample;
number_per_bin = zeros(length(options.percentiles_to_calculate)-1,1);
for i=1:length(options.percentiles_to_calculate)-1
    number_per_bin(i) = min([(options.num_of_wf_to_sample * options.sampling_ratios(i)),number_remaining]);
    number_remaining = number_remaining - number_per_bin(i);
end
sampled_unclustered_wf = zeros(size(aligned,1),sum(number_per_bin),size(aligned,3));
starting_point =1;
for i=1:length(options.percentiles_to_calculate)-1
    is_within_bounds_idxs = unclustered_idxs(unclustered_mahal >= percentiles_of_unclustered(i) & unclustered_mahal < percentiles_of_unclustered(i+1));
    num_to_sample = min([number_per_bin(i),length(is_within_bounds_idxs)]);
    rand_idxs = randperm(length(is_within_bounds_idxs),num_to_sample);
    sampled_unclustered_wf(:,starting_point:((starting_point+num_to_sample)-1),:) = aligned(:,is_within_bounds_idxs(rand_idxs),:);
    starting_point = starting_point + num_to_sample;
end


sampled_other_clust_wfs = zeros(size(aligned,1),options.num_of_wf_to_sample,size(aligned,3));
starting_point =1;
for i=1:length(options.percentiles_to_calculate)-1
    is_within_bounds_idxs = clustered_idxs(clustered_mahal >= percentiles_of_clustered(i) & clustered_mahal < percentiles_of_clustered(i+1));
    num_to_sample = min([number_per_bin(i),length(is_within_bounds_idxs)]);
    rand_idxs = randperm(length(is_within_bounds_idxs),num_to_sample);
    sampled_other_clust_wfs(:,starting_point:((starting_point+num_to_sample)-1),:) = aligned(:,is_within_bounds_idxs(rand_idxs),:);
    starting_point = starting_point + num_to_sample;
end
end