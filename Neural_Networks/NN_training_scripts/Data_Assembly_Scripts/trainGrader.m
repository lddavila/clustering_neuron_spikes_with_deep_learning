function net = trainGrader(trainCells, trainScores, valCells, valScores, numEpochs)
    % trainCells:  N_train x 1 cell array of [2 x n x 150]
    % trainScores: N_train x 1 vector of accuracy scores (0 to 100)
    % valCells:    N_val x 1 cell array of [2 x n x 150]
    % valScores:   N_val x 1 vector of accuracy scores (0 to 100)

    net = buildNet();

    % Scale 0-100 targets to [0, 1]
    trainY = single(trainScores(:)) / 100;
    valY   = single(valScores(:)) / 100;

    % Sort training clusters by spike count n so batches don't waste memory padding
    nSpikes = cellfun(@(x) size(x, 2), trainCells);
    [~, sortIdx] = sort(nSpikes);
    trainCells = trainCells(sortIdx);
    trainY     = trainY(sortIdx);

    % Build mini-batches grouped by size (smaller batches for huge clusters)
    batches = makeSizeBuckets(trainCells);

    trailingAvg = [];
    trailingAvgSq = [];
    learnRate = 1e-3;
    iteration = 0;

    for epoch = 1:numEpochs
        batchOrder = randperm(numel(batches));

        for bIdx = batchOrder
            iteration = iteration + 1;
            idx = batches{bIdx};

            [XBatch, maskBatch] = makeOneBatch(trainCells(idx));
            YBatch = dlarray(reshape(trainY(idx), [1, numel(idx)]), "CB");

            if canUseGPU
                XBatch = gpuArray(XBatch);
                maskBatch = gpuArray(maskBatch);
                YBatch = gpuArray(YBatch);
            end

            [loss, gradients] = dlfeval(@lossFn, net, XBatch, maskBatch, YBatch);
            [net, trailingAvg, trailingAvgSq] = adamupdate(net, gradients, ...
                trailingAvg, trailingAvgSq, iteration, learnRate);
        end

        % Check Mean Absolute Error (MAE) in 0-100 accuracy points on validation set
        valMAE = evaluateMAE(net, valCells, valY);
        fprintf("Epoch %d/%d | Val MAE: %.2f accuracy points\n", epoch, numEpochs, valMAE);
    end
end

function [loss, gradients] = lossFn(net, X, mask, Y)
    YPred = forward(net, X, mask);
    loss = mse(YPred, Y);
    gradients = dlgradient(loss, net.Learnables);
end

function maePoints = evaluateMAE(net, valCells, valY)
    N = numel(valCells);
    preds = zeros(N, 1, "single");
    for i = 1:N
        [X, mask] = makeOneBatch(valCells(i));
        if canUseGPU
            X = gpuArray(X);
            mask = gpuArray(mask);
        end
        p = predict(net, X, mask);
        preds(i) = gather(extractdata(p));
    end
    maePoints = mean(abs(preds - valY)) * 100;
end

function batches = makeSizeBuckets(sortedCells)
    N = numel(sortedCells);
    batches = {};
    i = 1;
    while i <= N
        nCurrent = size(sortedCells{i}, 2);
        if nCurrent <= 300
            bSize = 32;
        elseif nCurrent <= 1500
            bSize = 16;
        elseif nCurrent <= 5000
            bSize = 4;
        else
            bSize = 1; % Handles giant clusters like n = 18,455 without GPU OOM
        end
        endIdx = min(i + bSize - 1, N);
        batches{end+1} = i:endIdx; %#ok<AGROW>
        i = endIdx + 1;
    end
end
