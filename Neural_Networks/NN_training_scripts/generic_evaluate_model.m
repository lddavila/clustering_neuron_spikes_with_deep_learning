function mse = generic_evaluate_model(phiNet,rhoNet,data,targets,options)
arguments
    phiNet dlnetwork
    rhoNet dlnetwork
    data cell
    targets double
    options.add_std
end

num_clusters = numel(data);

predictions = zeros(num_clusters,1);

for i = 1:num_clusters

    X = single(data{i}.');

    dlX = dlarray(X,'CB');

    Z = predict(phiNet,dlX);

    z_mean = mean(Z,2);

    if options.add_std
        %std aggregation
        variance = mean((Z-z_mean).^2,2);

        z_std = sqrt(variance + 1e-8);

    end

    n_feature = dlarray( ...
        single(log1p(size(X,2))),'CB');

    cluster_representation = [z_mean; n_feature];


    if options.add_std
        cluster_representation = [cluster_representation;z_std];
    end

    prediction = predict(rhoNet,cluster_representation);

    predictions(i) = double(extractdata(prediction));

end

targets = double(targets(:)) ./ 100;

mse = mean((predictions-targets).^2);

end