classdef MaskedConsistencyPoolLayer < nnet.layer.Layer & nnet.layer.Formattable
    methods
        function layer = MaskedConsistencyPoolLayer(name)
            layer.Name = name;
            layer.InputNames = ["embeddings", "mask"];
        end

        function Z = predict(~, X, mask)
            B = size(X, 2);
            n = max(sum(mask, 3), 1);
            muRaw = sum(X .* mask, 3) ./ n;
            sigmaRaw = sqrt((sum(((X - muRaw) .^ 2) .* mask, 3) ./ n) + 1e-6);

            mu = reshape(stripdims(muRaw), [], B);
            sigma = reshape(stripdims(sigmaRaw), [], B);
            logN = zeros(1, B, "like", mu) + reshape(stripdims(log(n)), 1, []);

            Z = dlarray(cat(1, mu, sigma, logN), "CB");
        end
    end
end
