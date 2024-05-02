function [jiddata] = getjiddata(sourcefolder)
% Function which searches a target sourcefolder for JID data and stores all
% of the data in a single variable
% 
% Usage:
% [jiddata] = getjiddata(sourcefolder)
%
% Input:
% 
% sourcefolder = a filepath (string) to a folder containing .mat files with
%                JID data
% Output: 
%
% jiddata = a struct array with length = number of found JID data files. 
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

end

clear tmp* i 

end