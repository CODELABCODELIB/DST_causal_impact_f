function [sleeptimeseries, filenames] = getdailysleepseries(sourcefolder,d)
% Takes a source folder location cotaining files with output from 
% tappigraphy sleep and converts them to a nested cell array of daily 
% sleep time series for each participant (file). A duration of d hours is
% used as a sleep onset buffer. Utilizes the getdailysleepdur function
% by Arko Ghosh to extract daily sleep values. Additionaly sets sleep
% values above 12 hours as NaN.
%
% Usage:
%
% [sleeptimeseries, filenames] = getdailysleepseries(sourcefolder,d)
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
% sleeptimeseries = nested cell vector with length = number of sleep files
%   found containing cell vectors of daily sleep times with length = number
%   of days of smarthone recording for participant.
%
% filenames = array containing the original file name of each found file
%            
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Obtain sleep data file names
tmp_sleepfiles = dir("*Sleep*.mat");
tmp_filenames = {tmp_sleepfiles.name};

% Iterate through all of the files and convert to daily sleep times
for i = 1:length(tmp_filenames)

    % Load in file for participant
    tmp_sleepdata = importdata(tmp_filenames{i}); 

 if ~isempty(tmp_sleepdata.Sleep_UTC)

    % Get daily sleep duration using sleep buffer of d hours
    tmp_dailysleep = single(getdailysleepdur(tmp_sleepdata, d));

    % Set any values above 12 as NaN (not sleep time)
    tmp_dailysleep(tmp_dailysleep > 12) = nan;

    % Store result
    sleeptimeseries{i,:} = tmp_dailysleep;

 else
     continue
 end

end

filenames = tmp_filenames;

clear tmp* i

end