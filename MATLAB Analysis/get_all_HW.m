function get_all_HW(n_autumn,n_spring)
% Goes throug all direcory outputs of NNMF and compiles the resulting 
% meta-JIDs and meta-series in to cell arrays for spring and autumn DST
% events. Aditionally uses the nan_idx output of NNMF indicating the
% original indices of NaNs that were removed before NNMF to place them back
% in to the meta-jids, resulting in original 2500 number of observations.
%
% Usage:
%
% get_all_HW(ndst_autumn,ndst_spring)
%
% Input:
%
% ndst_autumn = number of autumn DST events that were run through NNMF
%
% ndst_spring = same as above, but for spring DST events
%
% Matija Čuljak, 2024

% Loop through files

seasons = {'autumn','spring'};

for i = 1:length(seasons)

    ssn = seasons{i};
    % Get number of DST events in season
    if i == 1 ; ndst = n_autumn; else ; ndst = n_spring; end
     
    all_H = cell(ndst);
    all_W = cell(ndst);
    
    for j = 1:ndst

    % Load the decompositions
    load([['./staNMFDicts' ssn '/DST'], num2str(j), '/best/best_WH.mat'])

    % Load the nan idx
    load([['./staNMFDicts' ssn '/DST'], num2str(j), '/nan_idx.mat'])

    % Return NaNs Back in to meta JIDs
    H = full(H);
    pooled = zeros(size(H,1),2500);
    pooled(:,nan_idx) = NaN;
    pooled(:,~nan_idx) = full(H);

    all_H{j} = pooled;
    all_W{j} = W;

    end

    save(['./all_HW_',ssn,'.mat'],"all_W","all_H");

end

end