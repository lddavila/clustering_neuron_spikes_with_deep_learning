function [candidate_peaks,median_clust_amp] = get_candidate_peaks(candidates,dir_to_raw_ch,current_spike_windows,options)
arguments
    candidates double
    dir_to_raw_ch string
    current_spike_windows double
    options.invert_waveforms = true;
end

candidate_peaks = cell(length(candidates),1);
median_clust_amp = nan(length(candidates),1);
for i=1:length(candidates)
    candidate_ch_data = importdata(fullfile(dir_to_raw_ch,"c"+string(candidates(i))+".mat"));
    if options.invert_waveforms
        candidate_ch_data = candidate_ch_data * -1;
    end
    candidate_peaks{i} = candidate_ch_data(current_spike_windows(:,4)); %4th col of spike windows is the peak location
    median_clust_amp(i) = median(candidate_peaks{i});
end
end