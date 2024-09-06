function pool_limo_jids(sourcefolder)
% Pools and reshapes JIDs for use with LIMO tools.
%
% Usage:
%
% pool_limo_jids(sourcefolder)
%
% Input:
% 
% sourcefolder = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% Output:
% 
% 
% Matija Čuljak, 2024

% Load pooled point-wise JIDs
load([sourcefolder,'/JID_Pooled_Pointwise.mat'],'pooled_jids_spring','pooled_jids_autumn','original_idx_spring','original_idx_autumn')
% Load original IDX + filenames
load([sourcefolder '/JID_causal_shaped.mat'],'FileNames')


% Get indices of 1st DST per individual for each season
[~,idx_spring,~] = unique(original_idx_spring(:,1),'first');
[~,idx_autumn,~] = unique(original_idx_autumn(:,1),'first');


% Extract pooled JIDs and reshape for LIMO EEG input
limo_jids_spring = pooled_jids_spring(idx_spring,:,:,:);
limo_jids_spring = permute(reshape(limo_jids_spring,[],16,2500),[3,2,1]);

limo_jids_autumn = pooled_jids_autumn(idx_autumn,:,:,:);
limo_jids_autumn = permute(reshape(limo_jids_autumn,[],16,2500),[3,2,1]);

% Also store original participant IDs
limo_id_spring = extractBetween(FileNames(original_idx_spring(idx_spring,1)),22,61)';
limo_id_autumn = extractBetween(FileNames(original_idx_autumn(idx_autumn,1)),22,61)';

% Save results matrices
save([sourcefolder,'/LIMO_JID.mat'],'limo_jids_spring','limo_id_spring','limo_jids_autumn','limo_id_autumn')

end