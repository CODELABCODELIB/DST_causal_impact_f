function [jiddates] = getdailyjiddates(jiddata)
% Takes a cell array continaing a data struct for each participant with
% fields that contain a cell array of daily recorded JIDs, the total number
% of recording days and the start time of recording. 
%
% Usage:
%
% [jiddates] = getdailyjiddates(jiddata)
%
% Input: 
%
% jiddata = cell array continaing a data struct for each participant with
%           fields JID (a cell array of daily compiled JID data) Ndays (total number
%           of recording days as intiger) and Starttime (start time of daily JIDs in
%           ms POSIX time)
%
% Output: 
%
% jiddates = cell array contining timeseries of daily datetime values for
%              each participant
%
% Matija Čuljak, 2024

% Now get daily dates for jids and shorten the jid to Ndays
for i = 1:length(jiddata)
    
    % Get start time and recording duration
    tmp_start = jiddata{i}.Starttime;
    tmp_recduration = jiddata{i}.NDays;
    
    % Create vector by adding a day to start time for each day of recording
    tmp_days = tmp_start:(24*60*60*1000):[tmp_start+(1000*24*60*60)*tmp_recduration];

    % Convert to datetime from ms POSIX
    tmp_dday = datetime(tmp_days./1000,'ConvertFrom','posixtime','TimeZone','Europe/Amsterdam');
    jiddates{:,i} = tmp_dday';


end

clear tmp*

end