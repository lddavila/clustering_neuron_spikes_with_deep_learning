function [] = main_refinement_function(blind_pass_table,config,options)
arguments
    blind_pass_table table
    config struct
    options.verbose = true;
    options.use_parallel = true;
end
%HELPER FUNCTIONS WE USE
% filter_candidates_based_on_cluster_avg_amp()
% filter_candidates_based_on_cluster_avg_prominance()
% find_potential_candidates()
% get_spike_windows_for_og_candidate()
% get_spike_windows_for_candidates()
% regrade_the_candidate     ()
% get_certainty_curve_for_cluster()
% run_refinement_pipeline()

%break up the table by unique aligned file paths to minimize the load times
%during parallelization
sliced_table = slice_table_for_parallel_processing(blind_pass_table,"fp_to_aligned");

if options.verbose
    q = parallel.pool.DataQueue;

    afterEach(q,@print_status_bar)

    num_iterations = length(sliced_table);

    print_status_bar(num_iterations,"main_refinement_function.m")

end
be_verbose = options.verbose;
if options.use_parallel
    parfor i=1:length(sliced_table)
        curr_table = sliced_table{i};
        run_refinement_pipeline(curr_table,config);
        if be_verbose
            send(q,[]);
        end
    end
else
    for i=1:length(sliced_table)
        curr_table = sliced_table{i};
        run_refinement_pipeline(curr_table,config);
        if be_verbose
            send(q,[]);
        end
    end
end
end