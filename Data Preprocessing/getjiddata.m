function [jiddata, jidseries] = getjiddata(filename,sourcefolder)
% Function which searches a target sourcefolder using a filename (string)
% for JID data. Outputs the found JID data in to a jidseries cell array
% containing daily compiled JIDs as well as a jiddata struct cotaining
% fields for recording duration of JIDs as well as the start time.
% 
% Usage:
%
% [jiddata, jidseries] = getjiddata(filename,sourcefolder)
%
% Input:
% 
% sourcefolder = a filepath (string) to a folder containing .mat files with
%   JID data
% 
% Output: 
%
% jidseries = a cell array of length = number of days of smarthone
%   recording containing daily compiled JIDs. 
%
% jiddata = a struct array with fields:
%   .Ndays = (int) number of days of daily JID data recording
%   .Starttime = start time of smarthone recording in ms posix time
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Load data for current file/participant in to a JID daily series
% array and a JIDdata struct
tmp_jiddata = importdata(filename);

% Data is nested in a cell array of length 1 in order to be compatible 
% with sleep data code that expects each paticipant/file as a nested cell
jidseries{1} = tmp_jiddata.JID; 
jiddata{1}.NDays = tmp_jiddata.NDays;
jiddata{1}.Starttime = tmp_jiddata.Starttime;

clear tmp*

end