function [successful_candidates] = filter_candidates_based_on_cluster_avg_amp(candidate_avg_amps,curr_amps,options)
arguments
    candidate_avg_amps double
    curr_amps double
    options.strictly_greater = true;
    options.is_within_tol = false;
    options.tol = 0;
end
successful_candidates = zeros(length(candidate_avg_amps),1);
if size(curr_amps,1) > size(curr_amps,2)
    curr_amps = curr_amps.';
end
if options.strictly_greater
    is_greater = abs(candidate_avg_amps) > abs(curr_amps); 
    successful_candidates(any(is_greater,2)) = 1;
end
end