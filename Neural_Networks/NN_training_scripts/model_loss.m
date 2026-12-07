function [loss,gradPhi,gradRho,prediction] =model_loss(phiNet,rhoNet,dlX,target,options)
arguments
    phiNet dlnetwork
    rhoNet dlnetwork
    dlX dlarray
    target double
    options.add_std = false
end

% Waveform encoder
Z = forward(phiNet,dlX);

% Mean aggregation
z_mean = mean(Z,2);

if options.add_std
    %std aggregation
    variance = mean((Z-z_mean).^2,2);

    z_std = sqrt(variance + 1e-8); %guards against NaNs being introduced
end
% Cluster size
n_feature = dlarray( ...
    single(log1p(size(dlX,2))),'CB');

% Cluster representation
cluster_representation = [z_mean;n_feature];

if options.add_std
    cluster_representation = [cluster_representation;z_std];
end

% Cluster predictor
prediction = forward(rhoNet,cluster_representation);

% Mean squared error
loss = (prediction-target).^2;

% Backpropagation through both networks
[gradPhi,gradRho] = dlgradient(loss, ...
    phiNet.Learnables,rhoNet.Learnables);

end