function format_poster_fig(options)
arguments
    options.remove_tics = true
end
if options.remove_tics
remove_tics()
end
% disp("///////////////////////")
set(gca, 'Color', 'none');
set(gca, 'FontSize', 20, 'FontName', 'Arial')
set(gcf, 'Renderer', 'painters');
end