function pool_limo_jids(sourcefolder,causalfolder)
% Pools and reshapes JIDs for use with LIMO tools, storing the first DST event
% per participant in each season. Additionally stores the original participant
% ids as well as DST event datetimes for each DST event in the pooled datasets.
%
% Usage:
%
% pool_limo_jids(sourcefolder,causalfolder)
%
% Input:
% 
% sourcefolder = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% causaulfolder = folder path where the raw causal impact outputs and
%   pre-processing data summaries are stored.
%
%
% Output:
%
% Saves a .mat file titled "LIMO_JID.mat" to the sourcefolder directory
% contining the following variables for spring and autumn DST events seperately:
%
%   limo_jids = the pooled JIDs dataset reshaped to 2500 x 16 x N_events
%       for use with LIMO toolbox.
%
%   limo_id = the original participant ids corresponding to the DST events in
%       the pooled JID datasets
%
%   limo_dst = the DST event datetimes corresponding to the DST events in
%       the pooled JID datasets
%       
% Matija Čuljak, 2024

% Load pooled point-wise JIDs
load([sourcefolder,'/JID_Pooled_Pointwise.mat'],'pooled_jids_spring','pooled_jids_autumn','original_idx_spring','original_idx_autumn')

% Load original IDX + filenames
load([sourcefolder '/JID_causal_shaped.mat'],'FileNames')

% Load JID input dataset information
load([causalfolder, '/Summary_Info_JID'],'datainfo')

input_files = datainfo.Filenames;

% Get indices of 1st DST per individual for each season
[~,idx_spring,~] = unique(original_idx_spring(:,1),'first');
[~,idx_autumn,~] = unique(original_idx_autumn(:,1),'first');


% Extract pooled JIDs and reshape for LIMO EEG input
limo_jids_spring = pooled_jids_spring(idx_spring,:,:,:);
limo_jids_spring = permute(reshape(limo_jids_spring,[],16,2500),[3,2,1]);

limo_jids_autumn = pooled_jids_autumn(idx_autumn,:,:,:);
limo_jids_autumn = permute(reshape(limo_jids_autumn,[],16,2500),[3,2,1]);

% Store original participant IDs
limo_id_spring = extractBetween(FileNames(original_idx_spring(idx_spring,1)),22,61)';
limo_id_autumn = extractBetween(FileNames(original_idx_autumn(idx_autumn,1)),22,61)';

% Store DST event datetimes

% Match filenames to original input files
input_files = extractBetween(input_files,1,40);

for s = 1:2

    if s == 1
        id = limo_id_spring; o_idx = original_idx_spring; n_idx = idx_spring; mnth = 3;
    else 
        id = limo_id_autumn; o_idx = original_idx_autumn; n_idx = idx_autumn; mnth = 10;
    end

    limo_dst = cell(length(id),1);

    for i = 1:length(id)

        % Get original file structure idx
        input_idx = strcmp(id(i),input_files);

        % Get filtered DST events
        f_chnk = cell2mat(datainfo.Filtering_Info{input_idx}.HasDSTChunk{:}); % no DST chunk
        f_con = datainfo.Filtering_Info{input_idx}.FilteredControls{:};
        f_con = 6 > cellfun(@numel,f_con); % no controls

        % Get DST datetime
        ddst = datainfo.DST_Info{input_idx,4};

        % Remove filtered DST events from dates
        ddst = ddst(f_con | f_chnk);

        % Seperate in to spring and autumn
        ddst_ssn = ddst(month(ddst) == mnth);

        % Store datetime of current dst event
        ddst_ssn = ddst_ssn(o_idx(n_idx(i),2));

        % Store datetime of DST event
        limo_dst{i} = ddst_ssn;

    end

    if s == 1; limo_dst_spring = limo_dst; else; limo_dst_autumn = limo_dst; end

end

% Save results matrices
save([sourcefolder,'/LIMO_JID.mat'],'limo_jids_spring','limo_id_spring','limo_jids_autumn','limo_id_autumn',"limo_dst_autumn","limo_dst_spring")

end