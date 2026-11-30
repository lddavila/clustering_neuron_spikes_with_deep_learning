function [blind_pass_table] = add_highest_amplitude_channel_col(blind_pass_table,config,options)
arguments
    blind_pass_table table
    config struct
    options.aligned = [];
    options.peaks = [];
    options.use_parallel = true;
end
% blind_pass_table = update_fpths(blind_pass_table,config);
split_bp_table = slice_table_for_parallel_processing(blind_pass_table,"fp_to_aligned");


if options.use_parallel
    if ~isempty(options.aligned) && ~isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker(split_bp_table,"aligned",options.aligned,"peaks",options.peaks);
    elseif ~isempty(options.aligned) && isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker(split_bp_table,"aligned",options.aligned);
    elseif isempty(options.aligned) && ~isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker(split_bp_table,"peaks",options.peaks);
    else
        blind_pass_table = add_highest_amplitude_channel_col_worker(split_bp_table);
    end

else
    if ~isempty(options.aligned) && ~isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker_wo_par(split_bp_table,"aligned",options.aligned,"peaks",options.peaks);
    elseif ~isempty(options.aligned) && isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker_wo_par(split_bp_table,"aligned",options.aligned);
    elseif isempty(options.aligned) && ~isempty(options.peaks)
        blind_pass_table = add_highest_amplitude_channel_col_worker_wo_par(split_bp_table,"peaks",options.peaks);
    else
        blind_pass_table = add_highest_amplitude_channel_col_worker_wo_par(split_bp_table);
    end
end

end