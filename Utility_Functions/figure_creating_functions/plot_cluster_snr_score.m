function [fig, snr_ratio, channel_scores] = plot_cluster_snr_score( ...
    aligned, peaks_in_cluster, channel_to_show)

data = get_peaks(aligned, true)';
n_channels = size(data, 2);

% Accept either spike indices or a logical membership mask.
if islogical(peaks_in_cluster)
    assert(numel(peaks_in_cluster) == size(data, 1), ...
        'Logical mask must have one entry per spike.');
    peaks_in_cluster = find(peaks_in_cluster);
end
assert(~isempty(peaks_in_cluster), 'The cluster contains no spikes.');

cluster = data(peaks_in_cluster, :);
n_cluster = size(cluster, 1);
mu = mean(cluster, 1);
sigma = std(cluster, 0, 1);

inner_low  = mu - 3*sigma;
inner_high = mu + 3*sigma;
outer_low  = mu - 4*sigma;
outer_high = mu + 4*sigma;

% Match the exact boundary conventions in the scoring function.
in_rim = (data > inner_high & data <= outer_high) | ...
         (data < inner_low  & data >  outer_low);

n_rim = sum(in_rim, 1);
channel_scores = (n_cluster - n_rim) ./ (n_cluster + n_rim);
snr_ratio = mean(channel_scores);

% By default, illustrate the channel with the most outer-rim spikes.
if nargin < 3 || isempty(channel_to_show)
    [~, channel_to_show] = max(n_rim);
end
validateattributes(channel_to_show, {'numeric'}, ...
    {'scalar','integer','>=',1,'<=',n_channels});
ch = channel_to_show;

blue = [0.10 0.35 0.62];
orange = [0.85 0.37 0.10];
gray = [0.38 0.40 0.43];

fig = figure('Color', 'w', 'Position', [100 100 1050 440]);
layout = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

% Panel 1: show both spike populations on identical amplitude bins.
ax = nexttile(layout);
hold(ax, 'on');

% Focus the view on the scoring region. Counts above use the full data.
half_width = 4.5*sigma(ch);
if half_width == 0
    half_width = max(1, abs(mu(ch))*0.05);
end
edges = linspace(mu(ch)-half_width, mu(ch)+half_width, 65);
all_counts = histcounts(data(:,ch), edges);
cluster_counts = histcounts(cluster(:,ch), edges);
y_top = max(1, 1.12*max(all_counts));

bands = [outer_low(ch), inner_low(ch); inner_high(ch), outer_high(ch)];
for k = 1:2
    bounds = bands(k,:);
    h_rim = patch(ax, bounds([1 2 2 1]), [0 0 y_top y_top], orange, ...
        'FaceAlpha', 0.22, 'EdgeColor', 'none');
end

h_all = stairs(ax, edges, [all_counts 0], 'Color', gray, 'LineWidth', 1.5);
h_cluster = stairs(ax, edges, [cluster_counts 0], ...
    'Color', blue, 'LineWidth', 2);
xline(ax, mu(ch), ':', 'Color', blue, 'HandleVisibility', 'off');
xlim(ax, edges([1 end]));
ylim(ax, [0 y_top]);
xlabel(ax, 'Peak amplitude');
ylabel(ax, 'Spikes per bin');
title(ax, sprintf('Channel %d peak amplitudes', ch));
legend(ax, [h_all h_cluster h_rim], ...
    {'All spikes','Assigned cluster spikes','Outer rim (3–4 SD)'}, ...
    'Location', 'best', 'Box', 'off');
format_poster_fig;
% Panel 2: show how the illustrated channel contributes to the final mean.
ax = nexttile(layout);
hold(ax, 'on');
b = bar(ax, 1:n_channels, channel_scores, 0.65, 'FaceColor', 'flat');
b.CData = repmat(gray, n_channels, 1);
b.CData(ch,:) = blue;
yline(ax, snr_ratio, '--', sprintf('Mean = %.3f', snr_ratio), ...
    'Color', orange, 'LineWidth', 1.8);
xlim(ax, [0.4 n_channels+0.6]);
ylim(ax, [-1.1 1.1]);
if n_channels <= 16
    xticks(ax, 1:n_channels);
end
xlabel(ax, 'Channel');
ylabel(ax, 'Channel score');
title(ax, {'Score by channel', ...
    sprintf('Channel %d: (%d - %d) / (%d + %d) = %.3f', ...
    ch, n_cluster, n_rim(ch), n_cluster, n_rim(ch), channel_scores(ch))});

% set(findall(fig, 'Type', 'axes'), 'FontSize', 12, 'Box', 'off');
format_poster_fig();
end