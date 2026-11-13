function [best_elipse_score, circularity, fig] = ...
    plot_cluster_as_png_and_return_elipse_rating( ...
    compare_wire_peaks, compare_wire_2_peaks, dir_of_template_figures, show_figure)

if nargin < 4
    show_figure = false;
end

best_elipse_score = NaN;
circularity = NaN;
fig = gobjects(0);

if isempty(compare_wire_peaks) || isempty(compare_wire_2_peaks)
    return
end

% Each row represents one spike, with one peak amplitude per wire.
x = double(compare_wire_peaks(:));
y = double(compare_wire_2_peaks(:));

if numel(x) ~= numel(y)
    error('The two wires must have the same number of peak amplitudes.');
end

% Accept either a row or column of template paths.
template_paths = string(dir_of_template_figures);
template_paths = template_paths(:);

if numel(template_paths) ~= 5
    error('Provide four ellipse templates followed by the circle template.');
end

template_names = ["Horizontal ellipse", "Downward-sloping ellipse", ...
                  "Upward-sloping ellipse", "Vertical ellipse", ...
                  "Circle template"];

% A two-dimensional boundary requires at least three noncollinear points.
if numel(x) < 3 || any(~isfinite(x)) || any(~isfinite(y))
    return
end

if rank([x - x(1), y - y(1)]) < 2
    return
end

%% Render the cluster boundary using the original scoring procedure.
k = boundary(x, y, 1);

render_fig = figure('Visible', 'off', 'Color', 'w');
render_cleanup = onCleanup(@() close(render_fig));
render_ax = axes('Parent', render_fig);

fill(render_ax, x(k), y(k), 'k');
axis(render_ax, 'off');
drawnow;

frame = getframe(render_fig);
cluster_rgb = frame2im(frame);
cluster_binary = imbinarize(rgb2gray(cluster_rgb));

clear render_cleanup  % Closes only the temporary rendering figure.

%% Score the cluster against the five templates.
scores = NaN(1, 5);
template_masks = cell(1, 5);
cluster_masks = cell(1, 5);

for i = 1:5
    [template_image, color_map] = imread(template_paths(i));

    if ~isempty(color_map)
        template_image = ind2gray(template_image, color_map);
    elseif ndims(template_image) == 3
        template_image = rgb2gray(template_image);
    end

    if islogical(template_image)
        template_binary = template_image;
    else
        template_binary = imbinarize(template_image);
    end

    % Black pixels are foreground in both the cluster and template images.
    template_mask = ~template_binary;
    cluster_mask = ~imresize(cluster_binary, size(template_binary));

    template_masks{i} = template_mask;
    cluster_masks{i} = cluster_mask;

    n_template = nnz(template_mask);
    if n_template > 0
        n_overlap = nnz(cluster_mask & template_mask);
        n_outside = nnz(cluster_mask & ~template_mask);
        scores(i) = (n_overlap - n_outside) / n_template;
    end
end

[best_elipse_score, best_idx] = max(scores(1:4), [], 'omitnan');
circularity = scores(5);

if ~show_figure || isnan(best_elipse_score)
    return
end

%% Illustrate how the winning ellipse score was calculated.
blue   = [0.10 0.42 0.68];
orange = [0.88 0.39 0.10];
gray   = [0.78 0.80 0.82];
purple = [0.48 0.32 0.63];

T = template_masks{best_idx};
C = cluster_masks{best_idx};

overlap = C & T;
cluster_only = C & ~T;
template_only = T & ~C;

fig = figure('Color', 'w', 'Position', [100 100 1350 480], ...
    'Name', 'Cluster ellipse and circle template scores');
layout = tiledlayout(fig, 1, 3, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

% Panel A: show the spikes and the boundary used to create the silhouette.
ax1 = nexttile(layout);
hold(ax1, 'on');
scatter(ax1, x, y, 12, [0.40 0.48 0.54], 'filled', ...
    'MarkerFaceAlpha', 0.45);
plot(ax1, x(k), y(k), 'Color', blue, 'LineWidth', 2);
axis(ax1, 'tight');
xlabel(ax1, 'Wire 1 peak amplitude');
ylabel(ax1, 'Wire 2 peak amplitude');
title(ax1, 'A. Cluster boundary');
box(ax1, 'off');
format_poster_fig;

% Panel B: display the exact pixel grid used to score the winning ellipse.
ax2 = nexttile(layout);
pixel_class = ones(size(T));
pixel_class(template_only) = 2;
pixel_class(overlap) = 3;
pixel_class(cluster_only) = 4;

image(ax2, pixel_class, 'CDataMapping', 'direct');
colormap(ax2, [1 1 1; gray; blue; orange]);
axis(ax2, 'image');
axis(ax2, 'off');
title(ax2, {'B. Scored pixels', char(template_names(best_idx))});
hold(ax2, 'on');

legend_colors = [blue; orange; gray];
legend_labels = ["Overlap (+1)", "Cluster only (−1)", "Template only (0)"];
h = gobjects(1, 3);
for j = 1:3
    h(j) = plot(ax2, NaN, NaN, 's', 'MarkerSize', 9, ...
        'MarkerFaceColor', legend_colors(j,:), 'MarkerEdgeColor', 'none');
end
legend(ax2, h, legend_labels, 'Location', 'southoutside', 'Box', 'off');
format_poster_fig();
% Panel C: highlight the winning ellipse and the separate circle score.
ax3 = nexttile(layout);
bars = barh(ax3, 1:5, scores, 'FaceColor', 'flat', 'EdgeColor', 'none');
bar_colors = repmat(gray, 5, 1);
bar_colors(best_idx,:) = blue;
bar_colors(5,:) = purple;
bars.CData = bar_colors;

yticks(ax3, 1:5);
yticklabels(ax3, template_names);
set(ax3, 'YDir', 'reverse');
xline(ax3, 0, 'Color', [0.35 0.35 0.35]);
xlabel(ax3, 'Template score');
title(ax3, 'C. Template comparison');
box(ax3, 'off');

title(layout, sprintf( ...
    'Best ellipse = (%d overlap − %d outside) / %d template pixels = %.3f', ...
    nnz(overlap), nnz(cluster_only), nnz(T), best_elipse_score));

format_poster_fig("remove_tics",false)
end