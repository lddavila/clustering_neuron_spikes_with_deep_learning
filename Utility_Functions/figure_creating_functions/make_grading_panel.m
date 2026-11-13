% set up enviornment
[config,figure_dir] = set_up_figure_creation("name_of_calling_file","make_grading_panel");

%% load data
bp_2_ch = load(fullfile(config.base_file_path, "Data","data_for_poster_figs","blind_pass_table_2_ch.mat"));
bp_2_ch = bp_2_ch.data_to_save;
%% load the ground truth
ground_truth_cell_array = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","ground_truth.mat"));

%% create the incompleteness histogram 
create_grade_4_aka_incompleteness_histogram

%% create the correlation with accuracy plots
get_grade_correlation_with_accuracy_plots(config,0,bp_2_ch,0,"alternate_save_path",figure_dir)

% %% get the amplitude cutoff grade
% figure;
% % yline(0,'Label',"Category 1",'Color',"red",'LineWidth',4);
% hold on;
% yline(40,'Label',"Category 2",'Color','yellow','LineWidth',4);
% %yline(40,'Label','Category 2', 'Color','yellow','LineWidth',4)
% yline(100, 'Label','Category 3', 'Color','green','LineWidth',4)
% %yline(100,'Label','Category 3','Color','green','Linewidth',4)
% ylabel("amplitude \muV")
% sample_waveform = bp_2_ch{20,"mean_waveform_rep_wire_1"}{1};
% plot(sample_waveform)
% ylim([-40,200])
% xlim([0,120])
% format_poster_fig
%% create the ring snr score figure
aligned = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","t1 aligned_to_peak_wf.mat"));
plot_cluster_snr_score(aligned,bp_2_ch{1,"cluster_idx"}{1},1)
format_poster_fig();

%% create the shape matching score figure
aligned = importdata(fullfile(config.base_file_path,"Data","data_for_poster_figs","t1 aligned_to_peak_wf.mat"));
peaks = get_peaks(aligned);
plot_cluster_as_png_and_return_elipse_rating(peaks(1,bp_2_ch{1,"cluster_idx"}{1}),peaks(2,bp_2_ch{1,"cluster_idx"}{1}),config.TEMPLATE_CLUSTER_FP,true)


% set(gcf, 'PaperPositionMode', 'auto');
% drawnow;

% svg_file = fullfile(figure_dir, 'cluster_ellipse_metric.svg');
% print(gcf, svg_file, '-dsvg', '-vector');
% fprintf('Saved figure to %s\n', svg_file);

exportgraphics(gcf, fullfile(figure_dir,'b_cluster_ellipse_metric.pdf'), ...
    'ContentType', 'vector', 'BackgroundColor', 'none');