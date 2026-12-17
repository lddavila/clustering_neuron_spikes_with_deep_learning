function [idx] = return_idx(which_features_to_encode,which_feature)
idx = find(which_features_to_encode==which_feature);
end