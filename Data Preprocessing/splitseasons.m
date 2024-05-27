function [springdataset,autumndataset] = splitseasons(shapeddata,seasons,outputfolder,filenames)
% Takes a nested cell array containing time series chunked around DST transition points and 
% controls and seperates them in to spring DST transition points and autumn
% DST transition points. Also exports the data depending on whether
% it is JID data (nested cell array) or sleep data.
%
% Usage:
%
% [springdataset,autumndataset] = splitseasons(shapeddata,seasons,outputfolder,filenames)
%
% Input:
%
% shapeddata = A nested cell array with length = number of participants,
%   contains either nested cell array with 2500 x Number of 
%   identified DST points or cell array with 1 x number of 
%   identified DST points sleep data.
%
% seasons = a cell array with length = number of participants with cells
%   length = number of identified DST points, with value 1 if DST
%   transition point occured in spring and 0 if it occured in autumn.
%
% outputfolder = a folder path (string) where the spring and autumn
%   datasets will be saved
%
% filenames = a cell array with length = number of participants
%   contining exact file names (as strings) of the orignal raw data files
%   to be used in the exported file names for each participant.
%
% Output:
%
% springdataset = a nested cell array with length = total number of
%   participants with identified spring DST transition points in dataset
%
% autumndataset = a nested cell array with length = total number of
%   participants with identified autumn DST transition points in dataset
%
% Matija Čuljak, 2024

cd(outputfolder)
springdataset = [];
autumndataset = [];

% loop through each participant
for i = 1:length(shapeddata)
    
    tmp_springpar = [];
    tmp_autumnpar = [];
    tmp_par = shapeddata{i};
    tmp_seasons = seasons{i};

    % loop through all identified DST transition points and sort in to
    % spring (March) or autumn (October)
    for j = 1:length(tmp_par)
        
        if (tmp_seasons(j) == 1 && ~isempty(tmp_par{j}))
            
            tmp_springpar = [tmp_springpar tmp_par(j)];

        elseif (tmp_seasons(j) == 0 && ~isempty(tmp_par{j}))

            tmp_autumnpar = [tmp_autumnpar tmp_par(j)];
        
        end
        
    end
    
    % If participant has identified spring DST transition points, 
    % check whether time series are nested (JIDs) and save the results.
    if ~isempty(tmp_springpar)

        springdataset{i} = tmp_springpar;

        if iscell(tmp_springpar{1}) % If nested (JID), concatinate columns
            tmp_springpar = horzcat(tmp_springpar{:});
            save(['Spring_' filenames], 'tmp_springpar')
        else
            save(['Spring_' filenames{i}], 'tmp_springpar')
        end
        
        
    end

    % Do the same for autumn DST transition points
    if ~isempty(tmp_autumnpar)

        autumndataset{i} = tmp_autumnpar;

        if iscell(tmp_autumnpar{1})
            tmp_autumnpar = horzcat(tmp_autumnpar{:});
            save((['Autumn_' filenames]), 'tmp_autumnpar')
        else
            save((['Autumn_' filenames{i}]), 'tmp_autumnpar')
        end

        
    end

end

clear i j tmp*

end