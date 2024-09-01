function assign_dst_sensitivity(sourcefolder)
% Takes a sourcefolder containing .mat files with pooled point-wise
% DST impact JID data and .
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