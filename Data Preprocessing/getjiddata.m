function [jiddata, djid, filenames] = getjiddata(sourcefolder)
% Function which searches a target sourcefolder for daily JID data and stores all
% of the data in to a single variable and an additional variable (djid)
% just for the JID data itself. Also outputs all file names (string) used
% for extracting data as a cell array.
% 
% Usage:
%
% [jiddata] = getjiddata(sourcefolder)
%
% Input:
% 
% sourcefolder = a filepath (string) to a folder containing .mat files with
%   JID data
% 
% Output: 
%
% jiddata = a struct array with length = number of found JID data files. 
%
% djid = a cell array of length = number of found JID data files,
%   containing daily jid values for recording duration of participant
%
% filenames = a cell array containing the file names of all of the JID
%   files found
%
% Matija Čuljak, 2024

% Set source folder as current directory
cd(sourcefolder)

% Get file names of all JID data
tmp_jidfiles = dir("*JID*.mat");
tmp_filenames = {tmp_jidfiles.name};

for i = 1:length(tmp_filenames)
% Load data for each participant
jiddata{i} = importdata(tmp_filenames{i});
djid{i} = jiddata{i}.JID;

end

filenames = tmp_filenames;

clear tmp* i 

end