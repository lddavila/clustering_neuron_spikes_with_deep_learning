function [XBatch, maskBatch] = makeOneBatch(batchCells)
    % batchCells: e.g., myCellArray(1:32), where each cell is [2 x n x 150]
    B = numel(batchCells);
    nPerCluster = cellfun(@(x) size(x, 2), batchCells);
    maxSpikes = max(nPerCluster);

    % Create empty containers: [150 samples x 2 channels x B clusters x maxSpikes]
    XArray = zeros(150, 2, B, maxSpikes, "single");
    maskArray = zeros(1, B, maxSpikes, "single");

    for b = 1:B
        n = nPerCluster(b);
        % Reorder [2 x n x 150] -> [150 x 2 x n]
        w = permute(single(batchCells{b}), [3, 1, 2]);
        
        % Place into cluster b's slot, leaving extra slots as 0
        XArray(:, :, b, 1:n) = reshape(w, [150, 2, 1, n]);
        maskArray(1, b, 1:n) = 1;
    end

    % Wrap with MATLAB dimension labels
    XBatch = dlarray(XArray, "SCBT");
    maskBatch = dlarray(maskArray, "CBT");
end
