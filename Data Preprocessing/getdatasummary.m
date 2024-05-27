function [datainfo] = getdatasummary(dstinfo,filteringinfo,filenames,outputfolder)
% Takes information on DST identification, filtering, and the filenames of the original
% files and stores them in a single data strucutre and saves (exports) the
% resulting summary file
%
% Usage:
% [datainfo] = getdatasummary(dstinfo,filteringinfo,filenames,outputfolder)
%
% Input:
%
% dstinfo = A cell array with four columns for each participant, with columns
%   (in order) containing the indices of found DST transition
%   points, indices of controls from surrounding months, the season 
%   at which DST transition occured, and the exact datetime of each
%   DST transition.
%
% filteringinfo = Struct containing information on which participants, DST transition
%   points and controls were excluded from the dataset
%   and why
%
% filenames = the original filenames for each participant given in the
%   same order that they were originally in when data was
%   imported
%
% outputfolder = folder where summary file will be saved
%
% Output:
%
% datainfo = a struct file summarizing data processing results with the
%   following structs:
%
%   .DST_Info = For each participant, contains the indices of found DST transition
%       points, indices of controls from surrounding months, the season 
%       at which DST transition occured, and the exact datetime of each
%       DST transition
%
%   .Filtering_Info = Information on which participants, DST transition
%                     points and controls were excluded from the dataset
%                     and why
%
%   .Filenames = the original filenames for each participant given in the
%                same order that they were originally in when data was
%                imported
%             
% Matija Čuljak, 2024

% Store all summary inputs as structs
datainfo.DST_Info = dstinfo;
datainfo.Filtering_Info = filteringinfo;
datainfo.Filenames = filenames;

cd(outputfolder)
% Export summary file, with different file naming for sleep and JID data
if contains([filenames{:}],"Sleep")
save('Summary_Info_Sleep.mat', 'datainfo')
else
save('Summary_Info_JID.mat', 'datainfo')
end

end