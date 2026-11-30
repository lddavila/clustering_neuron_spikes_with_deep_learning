function [blind_pass_table] = add_highest_amplitude_channel_col_worker_wo_par(split_bp_table,options)
arguments
    split_bp_table cell
    options.aligned = [];
    options.peaks = [];
end
q = parallel.pool.DataQueue;
afterEach(q,@print_status_bar)
num_iterations = length(split_bp_table);
print_status_bar(num_iterations,"add_highest_amplitude_channel_col_worker_wo_par.m")
for i=1:length(split_bp_table)
    current_data = split_bp_table{i};
    if isempty(options.aligned)
        aligned = load(current_data{1,"fp_to_aligned"});
        aligned = aligned.data_to_save;
    else
        aligned = options.aligned;
    end

    if isempty(options.peaks)
        peaks = get_peaks(aligned,true);
    else
        peaks = options.peaks;
    end
    % valleys = get_peaks(aligned * -1,true);
    which_channel = nan(height(current_data),1);
    which_channel_2 = nan(height(current_data),1);
    spike_amp_arr = nan(height(current_data),1);
    spike_amp_2 = nan(height(current_data),1);
    for j=1:height(current_data)
        % fprintf("i: %i j: %i \n",i,j)
        cluster_peaks = peaks(:,current_data{j,"cluster_idx"}{1});
        % cluster_valleys = valleys(:,current_data{j,"cluster_idx"}{1});
        spike_amp = abs(cluster_peaks);%- cluster_valleys);
        mean_spike_amp = mean(spike_amp,2);
        channels = current_data{j,"channels"}{1};
        if any(isnan(channels))
            continue;
        end
        [m_v,m_i] = max(mean_spike_amp);
        mean_spike_amp(m_i) = 0;
        which_channel(j) = channels(m_i);
        spike_amp_arr(j) = m_v;
        [m_v,m_i] = max(mean_spike_amp);
        which_channel_2(j) = channels(m_i);
        spike_amp_2(j) = m_v;

    end
    current_data.ch_with_largest_pk_amp = which_channel;
    current_data.ch_with_largest_pk_amp_2 = which_channel_2;
    current_data.spike_amp = spike_amp_arr;
    current_data.spike_amp_2 = spike_amp_2;
    split_bp_table{i} = current_data;
    send(q,[]);
end
blind_pass_table = vertcat(split_bp_table{:});
end