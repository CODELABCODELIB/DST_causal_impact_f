function assign_dst_sensitivity(sourcefolder)
% Takes a sourcefolder containing .mat files with pooled point-wise
% DST impact JID data and uses the number of significant DST events per season for each
% individual in order to sort individuals in to DST sensitivity groups.
%
% Usage:
%
% assign_dst_sensitivity(sourcefolder)
%
% Input:
% 
% sourcefolder = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% Output:
%
% Saves a file in the same directory as the sourcefolder containing a
% DST sensitivity variable with each participant sorted in to the following
% groups for each DST season:
%
% 0 = DST insensitive (no significant DST events)
% 1 = at least 1 significant event for season, but not all
% 2 = DST sensitieve (all DST events in season are significant)
% NaN = Participant had no DST events for this season
%
% *The first column of the groupings is for spring DST events, and the second
% if for autumn.
%
% The output file also contains a variable with the participant IDs 
% corresponding to the group assignments.
% 
%
% Matija Čuljak, 2024

% Load count of significant DST events
load([sourcefolder,'/DST_Sensitivity.mat'],'dst_sens_count')
% Load original IDX + filenames
load([sourcefolder '/JID_causal_shaped.mat'],'FileNames')

% Get variable with individual participant IDs only
par_id = unique(extractBetween(FileNames,22,61));

dst_sensitivity = NaN(length(par_id),2);

% Loop through participant IDs to get number of sig. spring and autumn
% events
for i = 1:length(par_id)

    par_idx = find(contains(FileNames,par_id{i}));

    for j = 1:length(par_idx)

        ssnc = dst_sens_count(par_idx(j),:);

        if strcmp('Spring',FileNames{par_idx(j)}(15:20))

            % Determine sensitivity group
            if ssnc(1) == ssnc(2)
                dst_sens = 2;   % DST sensitive
            elseif ssnc(1) == 0
                dst_sens = 0;   % DST insensitive
            elseif ssnc(2) == 0
                dst_sens = NaN; % No DST events
            else
                dst_sens = 1;   % Other
            end

            dst_sensitivity(i,1) = dst_sens;

        else

            % Determine sensitivity group
            if ssnc(3) == ssnc(4)
                dst_sens = 2;   % DST sensitive
            elseif ssnc(3) == 0
                dst_sens = 0;   % DST insensitive
            elseif ssnc(4) == 0
                dst_sens = NaN; % No DST events
            else
                dst_sens = 1;   % Other
            end

            dst_sensitivity(i,2) = dst_sens;

        end

    end

end

save([sourcefolder,'/DST_Sensitivity_Groups.mat'],'dst_sensitivity','par_id')

end