function net = buildNet()
    % 4 elements matching [S, C, B, T] -> [150, 2, NaN, NaN]
    waveformIn = inputLayer([150 2 NaN NaN], "SCBT", Name="waveform_in");

    encoder = [
        convolution1dLayer(7, 32, Padding="same", Name="conv1")
        layerNormalizationLayer(Name="ln1")
        reluLayer(Name="relu1")
        maxPooling1dLayer(2, Stride=2, Name="pool1")

        convolution1dLayer(5, 64, Padding="same", Name="conv2")
        layerNormalizationLayer(Name="ln2")
        reluLayer(Name="relu2")
        globalAveragePooling1dLayer(Name="spike_gap")
    ];

    % 3 elements matching [C, B, T] -> [1, NaN, NaN]
    maskIn = inputLayer([1 NaN NaN], "CBT", Name="mask_in");
    poolLayer = MaskedConsistencyPoolLayer("masked_pool");

    head = [
        fullyConnectedLayer(64, Name="fc1")
        reluLayer(Name="relu_fc1")
        dropoutLayer(0.2, Name="drop1")
        fullyConnectedLayer(1, Name="grade_out")
    ];

    lgraph = layerGraph();
    lgraph = addLayers(lgraph, [waveformIn; encoder]);
    lgraph = addLayers(lgraph, maskIn);
    lgraph = addLayers(lgraph, [poolLayer; head]);

    lgraph = connectLayers(lgraph, "spike_gap", "masked_pool/embeddings");
    lgraph = connectLayers(lgraph, "mask_in", "masked_pool/mask");

    net = dlnetwork(lgraph);
end
