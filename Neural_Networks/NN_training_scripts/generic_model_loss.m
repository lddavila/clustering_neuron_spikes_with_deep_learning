function [loss,gradPhi,gradRho,prediction] = generic_model_loss(cell_array_of_encoders,rhoNet,cell_array_of_dlX,target)
arguments
    cell_array_of_encoders cell %the networks designed to encode each data set
    rhoNet dlnetwork %the network which will
    cell_array_of_dlX dlarray %the data that will be passed to each encoder
    target double %the accuracy we are trying to predict (0-1 with 0 being not accurate at all and 1 being perfectly accurate)
end

cell_array_of_encoder_output = cell(length(cell_array_of_dlX),1);

for i =1:length(cell_array_of_encoder_output)
    if i > length(cell_array_of_encoders) %data without an accompanying encoder will simply be passed along to the rho net as is
        cell_array_of_encoder_output{i} = cell_array_of_dlX{i};
    else
        current_net = cell_array_of_encoders{i};
        cell_array_of_encoder_output{i} = forward(current_net,cell_array_of_dlX{i}); %if there's an encoder attached then we process it
    end
end



% Cluster representation
cluster_representation = horzcat(cell_array_of_encoder_output{:});

% Cluster predictor
prediction = forward(rhoNet,cluster_representation);

% Mean squared error
loss = (prediction-target).^2;

% Backpropagation through all networks
encoder_learnables = cell(size(cell_array_of_encoders));

for i = 1:length(cell_array_of_encoders)
    encoder_learnables{i} = cell_array_of_encoders{i}.Learnables;
end

% Backpropagate through all networks simultaneously
[gradPhi, gradRho] = dlgradient(loss, encoder_learnables, rhoNet.Learnables);

end