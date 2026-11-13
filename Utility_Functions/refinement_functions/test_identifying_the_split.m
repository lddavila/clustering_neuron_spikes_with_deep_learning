% Example data: two irregular clusters that might merge or split
theta = linspace(0, pi, 100)';
x = [cos(theta); cos(theta) + 1.2] + 0.1*randn(200,1);
x = x * 1000;
y = [sin(theta); -sin(theta) + 0.5] + 0.1*randn(200,1);
y = y*1000;

% 1. Create the alphaShape using your "close enough" distance threshold
% max_gap = 0.4; % Points separated by more than this distance will split
% shp = alphaShape(x, y, max_gap / 2);

shp = alphaShape(x, y); % Creates default shape

% Find the smallest alpha that keeps ALL points in 1 single region
a_single = criticalAlpha(shp, 'all-points');

% Set alpha just below that threshold to reveal the most natural primary split
shp.Alpha = a_single * 0.95; 
plot(shp);

% 2. Check how many separate regions were formed
num_splits = numRegions(shp);
fprintf('The data split into %d distinct region(s).\n', num_splits);

% 3. Plot the result
figure;
plot(shp, 'FaceColor', 'cyan', 'FaceAlpha', 0.3, 'EdgeColor', 'blue', 'LineWidth', 1.5);
hold on;
scatter(x, y, 15, 'k', 'filled');
title(sprintf('Alpha Shape (Splits: %d)', num_splits));
axis equal; 