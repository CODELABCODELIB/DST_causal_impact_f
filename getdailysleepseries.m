function [sleeptimeseries] = getdailysleepseries(sourcefolder,d,fillnans)
% Takes a struct of data cotaining a field for each participant containing
% output from tappigraphy sleep and converts it to a struct of daily sleep
% time series. Optionally fills in missing (nan) values using linear
% interpolation.
%
% Usage:
% [sleeptimeseries] = getdailysleepseries(inputpath,filename)
%
% Input:
% sourcefolder = the file path of a folder containing .mat files of
% tapigraphy sleep data for each participant
%
% d = a buffer (in hours) within which the daily sleep onset may occur
%
% fillnans = a boolian determening whether the output is run through 
%            linear interpolation (true) or not (false)
%
% Output:
%
% sleeptimeseries = nested cell vector with length = number of sleep files
% found containing cell vectors with length = number of days of smarthone
% recording
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Obtain sleep data file names
tmp_sleepfiles = dir("*Sleep*.mat");
tmp_filenames = {tmp_sleepfiles.name};

% Iterate through all of the participants and convert to daily sleep times
for i = 1:length(tmp_filenames)
    % Load in file for participant
    tmp_sleepdata = importdata(tmp_filenames{i});
    % Get daily sleep duration using offest time of d
    tmp_dailysleep = single(getdailysleepdur(tmp_sleepdata, d));
    % Fill in missing data utilizing linear interpolation
    if (fillnans == 1)
        tmp_dailysleep = fillmissing(tmp_dailysleep, 'linear');
    end
    sleeptimeseries{i,:} = tmp_dailysleep;
end




clear tmp* i

end