function [sleepdates] = getdailysleepdates(sourcefolder,d)
% Takes a source folder location cotaining files with output from 
% tappigraphy sleep and converts them to a nested cell array of daily 
% dates for each participant (file). A duration of d hours is
% used as a sleep onset buffer.
%
% Usage:
%
% [sleeptimeseries, filenames] = getdailysleepdates(sourcefolder,d)
%
% Input: 
%
% sourcefolder = the file path of a folder containing .mat files of
%   tapigraphy sleep data for each participant (string)
%
% d = a buffer (in hours) within which the daily sleep onset may occur
%   (integer)
%
% Output: 
%
% sleeptdates = nested cell vector with length = number of sleep files
%   found containing cell vectors of daily datetime values with length = number
%   of days of smarthone recording for participant.
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Obtain sleep data file names
tmp_sleepfiles = dir("*Sleep*.mat");
tmp_filenames = {tmp_sleepfiles.name};

% Iterate through all of the participants and get datetime for each day
for i = 1:length(tmp_filenames)

    tmp_par = importdata(tmp_filenames{i}); % load participant data

    if ~isempty(tmp_par.Wake_UTC)
    % Calculate number of days of recording
    ndays = (tmp_par.Wake_UTC(end) - tmp_par.Sleep_UTC(1))./(1000*60*60*24); 

    % Obtain the start date of recording
    tmp_start = tmp_par.Sleep_UTC(1)  - (d*1000*60*60); % subtract d hours
    tmp_start = floor(tmp_start / (1000*60*60*24)); % round down to day
    tmp_start = tmp_start * (60*60*24);

    % Generate daily values based on start date and length of recording
    tmp_dday = tmp_start:(24*60*60):[tmp_start+(24*60*60)*(floor(ndays)-1)];
    % Convert to datetime values in time zone of study (CET)
    tmp_dday = datetime(tmp_dday,'ConvertFrom','posixtime','TimeZone','Europe/Amsterdam');
    % Store result for participant
    sleepdates{i,:} = tmp_dday;

    else
        continue
    end


end

clear tmp* i

end