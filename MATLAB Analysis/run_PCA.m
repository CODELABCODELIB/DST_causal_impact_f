function run_PCA(vt,jidpath,season)
% Takes structs containing the point-wise impact results of causal impact analysis
% as well as the number of contols used for each DST event and pools the point-wise impact
% results. Additionally thresholds the data based on significance with optional FDR correction 
% as well as an n neighbouring pixels threshold. Finally, re-shapes the JIDs in to a 4-D matrix 
% with data from all participants.
%
% Usage:
%
% run_PCA(vt,jidpath,season)
%
% Input:
%
% vt = the cumulative percentage variance explained to use as cutoff for component 
%   selection (1-100)
%
% jidpath = folder path where pooled JID data is stored
%
% season = a string determening whether to run PCA on spring DST data ('spring') or
%   autumn DST data ('autumn').
% 
%
% Matija Čuljak, 2024

cd(jidpath) % Set path continaing pooled JID data as current directory

if strcmp('spring',season)
    load('./JID_Pooled_Pointwise.mat','pooled_jids_spring');
    pooled_jids = pooled_jids_spring;
elseif strcmp('autumn',season)
    load('./JID_Pooled_Pointwise.mat','pooled_jids_autumn');
    pooled_jids = pooled_jids_autumn;
end

IDX = size(pooled_jids,1);
n_scales = size(pooled_jids, 2);

X_dim = cell(1,IDX);
components = cell(1,IDX);

fprintf("Received %d\n", IDX)

for i = 1:IDX

    X = reshape(squeeze(pooled_jids(i, :, :, :)), n_scales, 2500);

    X = X - mean(X); % de-mean original data

    % Run PCA
    [coeff,~,~,~,explained] = pca(X);

    % Get projection of original data on to PCA space
    PCA_data = X*coeff;

    % Select optimal number of components using explained variance
    n_comp = find(cumsum(explained) > vt,1);

    % Save only selected components from PCA space
    X_dim{i} = PCA_data(:,1:n_comp);

    components{i} = n_comp;

end

save([jidpath,'/PCA_JID_Results.mat'],'X_dim')

end