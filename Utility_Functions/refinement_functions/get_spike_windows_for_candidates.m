function [candidate_sw_arr] = get_spike_windows_for_candidates(candidates,spike_windows_dir,og_sw)
candidate_sw_arr = cell(length(candidates),1);
for i=1:length(candidates)
    candidate_sw = importdata(fullfile(spike_windows_dir,"c"+string(candidates(i))+".mat"));
    candidate_sw = [candidate_sw;og_sw];
    candidate_sw = sortrows(candidate_sw,1);
    candidate_sw_arr{i} = candidate_sw;
end
end