function pool_limo_parameters(sourcefolder)
% Pools and filters the binary significance mask matrices as well as the first onset and 
% last offset parameters for each DST event and filters them to line up
% with the point-wise impact JIDs for LIMO EEG analysis.
%
% Usage:
%
% pool_limo_parameters(sourcefolder)
%
% Input:
% 
% sourcefolder = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% Output:
%
% Saves a .mat file "LIMO_JID_Parameters" to the sourcefolder directory
% contining the following variables for spring and autumn DST events seperately:
%
%   limo_sig = binary JIDs containing logical 1 if a pixel passed all
%       of the filtering criteria to be considered significant.
%
%   limo_onset = the first valid onset (days, 1 to 5) of significant effect (occuring within first 5 days after
%   DST) for each pixel
%
%   limo_offset = the offset of significant impact (days, 1 to 16) corresponding to the final valid
%       onset found in the point-wise impact. 
%       
% Matija Čuljak, 2024

% Load pooled point-wise JIDs
load([sourcefolder,'/JID_Pooled_Pointwise.mat'],'filter_idx_spring','filter_idx_autumn','original_idx_spring','original_idx_autumn')

% Load the significance mask, first onset and last offset JIDs
load([sourcefolder,'/JID_Pooled_Effect.mat'],'jid_autumn_effect','jid_autumn_onset','jid_autumn_offset', ...
    'jid_spring_effect','jid_spring_onset','jid_spring_offset')


% Use the filtering indices of PW JIDs to match them with the additional info JIDs
jid_spring_effect(filter_idx_spring) = [];
jid_spring_onset(filter_idx_spring) = [];
jid_spring_offset(filter_idx_spring) = [];

jid_autumn_effect(filter_idx_autumn) = [];
jid_autumn_onset(filter_idx_autumn) = [];
jid_autumn_offset(filter_idx_autumn) = [];

% Get indices of 1st DST per individual for each season
[~,idx_spring,~] = unique(original_idx_spring(:,1),'first');
[~,idx_autumn,~] = unique(original_idx_autumn(:,1),'first');

% Extract only the 1st valid DST event per participant
limo_sig_spring = jid_spring_effect(idx_spring);
limo_onset_spring = jid_spring_onset(idx_spring);
limo_offset_spring = jid_spring_offset(idx_spring);

limo_sig_autumn = jid_autumn_effect(idx_autumn);
limo_onset_autumn = jid_autumn_onset(idx_autumn);
limo_offset_autumn = jid_autumn_offset(idx_autumn);


% Save results
save([sourcefolder,'/LIMO_JID_Parameters.mat'],'limo_sig_spring','limo_onset_spring', ...
    'limo_offset_spring','limo_sig_autumn','limo_onset_autumn','limo_offset_autumn')

end