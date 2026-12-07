function [T_train,T_test,T_val] = split_bp_table_into_test_train_val(blind_pass_table)
if nargin < 2
    ratios = [0.5, 0.25, 0.25];
end
T = blind_pass_table;
ratios = ratios / sum(ratios);
numRows = height(T);

% 1. Map unique Max_Overlap_Units and channels to graph node IDs
[uniqueUnits, ~, unitNodeIdx] = unique(T.Max_Overlap_Unit);
unitNodeIDs = numRows + unitNodeIdx;

% Force every cell to a column vector before concatenating
colCells = cellfun(@(x) x(:), T.channels, 'UniformOutput', false);
allChannels = vertcat(colCells{:});

[uniqueChans, ~, ~] = unique(allChannels);
chanOffset = numRows + numel(uniqueUnits);

% 2. Build edges connecting each row to its Unit and its Channels
edgesU = [(1:numRows)', unitNodeIDs];

rowCell = arrayfun(@(r) repmat(r, numel(T.channels{r}), 1), (1:numRows)', 'UniformOutput', false);
edgeRows = vertcat(rowCell{:});

[~, chanNodeIdx] = ismember(allChannels, uniqueChans);
edgeChans = chanOffset + chanNodeIdx;
edgesC = [edgeRows, edgeChans];

% 3. Find connected components
allEdges = [edgesU; edgesC];
G = graph(allEdges(:,1), allEdges(:,2), [], chanOffset + numel(uniqueChans));
bins = conncomp(G);
rowBins = bins(1:numRows);

% 4. Group rows by component and sort descending by size
[compIDs, ~, compGroup] = unique(rowBins);
compSizes = accumarray(compGroup, 1);
[~, sortOrder] = sort(compSizes, 'descend');

% 5. Greedily assign components to sets
targetCounts = numRows * ratios;
currentCounts = zeros(size(ratios));
setAssignment = zeros(numel(compIDs), 1);

for i = 1:numel(sortOrder)
    cIdx = sortOrder(i);
    [~, bestSet] = max(targetCounts - currentCounts);
    setAssignment(cIdx) = bestSet;
    currentCounts(bestSet) = currentCounts(bestSet) + compSizes(cIdx);
end

% 6. Map component assignments back to table rows and split
split_idx = setAssignment(compGroup);
T_train = T(split_idx == 1, :);
T_val   = T(split_idx == 2, :);
T_test  = T(split_idx == 3, :);
end