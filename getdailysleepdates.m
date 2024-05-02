function [sleepdates] = getdailysleepdates(sourcefolder,d)
% Takes a struct of data containing output from tappigraphy sleep and converts
% it into a timeseries of daily datetime values. A duration of d hours is
% used as a buffer so that a sleep onset may occur within +/- d hours. 
%
% Input: 
%
% sourcefolder = a file path (string) to a folder containign tapigraphy
%                sleep data with fields WakeUTC and SleepUTC in ms POSIX
%                time.
%
% d* = duration in hours of the sleep onset buffer
%
% Output: 
%
% sleepdates = cell array contining timeseries of daily datetime values for
%              each participant
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Obtain sleep data file names
tmp_sleepfiles = dir("*Sleep*.mat");
tmp_filenames = {tmp_sleepfiles.name};

% Iterate through all of the participants and get datetime for each day
for i = 1:length(tmp_filenames)
    
    x = importdata(tmp_filenames{i}); % load participant data
    
    % Calculate number of days of recording
    ndays = (x.Wake_UTC(end) - x.Sleep_UTC(1))./(1000*60*60*24); 
    
    % Get the start date
    x = x.Sleep_UTC(1)  - (d*1000*60*60); % subtract d hours
    x = floor(x / (1000*60*60*24)); % round down to day
    x = x * (60*60*24);

    % Generate daily values based on start date and length of recording
    dday = x:(24*60*60):[x+(24*60*60)*(floor(ndays)-1)];
    dday = datetime(dday,'ConvertFrom','posixtime','TimeZone','Europe/Amsterdam');
    sleepdates{i,:} = dday;

end


end