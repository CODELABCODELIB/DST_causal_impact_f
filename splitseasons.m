function [springdataset,autumndataset] = splitseasons(shapeddata,seasons,outputfolder)
% Takes a nested cell array containing time series chunked around DST and controls from previous
% months and seperates them in to spring DST transition points and autumn
% DST transition points. Additionally exports the data depending on whether
% it is JID data (nested cell array) or sleep data.
%
% Usage:
% [springdataset,autumndataset] = splitseasons(shapeddata,seasons,outputfolder)
%
% Input:
% shapeddata = A nested cell array with length = number of participants,
%              contains either nested cell array with 2500 x Number of 
%              identified DST points or cell array with 1 x number of 
%              identified DST points sleep data.
%
% seasons = a cell array with length = number of participants with cells
%           length = number of identified DST points, with value 1 if DST
%           transition point occured in spring and 0 if it occured in autumn.
%
% outputfolder = a folder path (string) where the spring and autumn
%                datasets will be exported to
%
% Output:
%
% springdataset = a nested cell array with length = total number of
%                 identified spring DST transition points in dataset
%
% autumndataset = a nested cell array with length = total number of
%                 identified autumn DST transition points in dataset
%
% Matija Čuljak, 2024

cd(outputfolder)
springdataset = [];
autumndataset = [];

% loop through each participant
for i = 1:length(shapeddata)
    
    tmp_par = shapeddata{i};
    tmp_seasons = seasons{i};

    % loop through all identified DST transition points
    for j = 1:length(tmp_par)
        
        if (tmp_seasons(j) == 1 && ~isempty(tmp_par{j}))
            
            springdataset = [springdataset tmp_par(j)];

        elseif (tmp_seasons(j) == 0 && ~isempty(tmp_par{j}))

            autumndataset = [autumndataset tmp_par(j)];
        
        end
        
    end

end

% Check if data nested and if so unnest and export as JID
if iscell(springdataset{1})
    springdataset = horzcat(springdataset{:});
    autumndataset = horzcat(autumndataset{:});
    save 'jids_spring.mat' springdataset
    save 'jids_autumn.mat' autumndataset
else
    % Otherwise export as sleep data
    save 'sleep_spring.mat' springdataset
    save 'sleep_autumn.mat' autumndataset

end

clear i j tmp*

end