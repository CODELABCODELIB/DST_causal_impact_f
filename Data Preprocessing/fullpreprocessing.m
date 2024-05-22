function [sleepspringdata, sleepautumndata, jidspringdata, jidautumndata] = fullpreprocessing(functionpath,sourcefolder,outputfolder,sleepbuffer,controls,chunkdays)
% Runs the entire preprocessing step for sleep and JID data, taking
% folder paths for the processing function, a source folder where the raw
% tapigraphy sleep and JID data are, and an outputfolder where the
% processed data will be saved. Also has options for the sleep onset buffer
% used to get daily sleep times, the controls that will be extracted
% surrounding the DST transition points, and how many days will be used
% surrouding each DST transition point and control in chunking. 
%
% Usage:
%
% [sleepspringdata, sleepautumndata, jidspringdata, jidautumndata] = fullpreprocessing(functionpath,sourcefolder,outputfolder,sleepbuffer,controls,chunkdays)
%
% Input:
% 
% functionpath = a folder path (string) where all functions usedin
%   pre-processing for causal imapct analysis are stored.
%
% sourcefolder = a folder path (string) where all raw sleep and JID
%   data is contained
%
% sourcefolder = a folder path (string) where processed data for each
%   participant will be stored
%
% sleepbuffer  = a buffer (in hours) within which the daily sleep onset may occur
%   when determining daily sleep onset time (integer)
%
% controls = a vector containing intiger values with length = number of 
%   controls to extract for each identified DST point. Each value in the vector determines how
%   many calendar months (rounded to nearest sunday) a control will be from DST.
%   Negative values will subtract calendar months while positive values
%   will add them.
%
% chunkdays = the number of days to use before and after a dst transition
%   (and controls) in the chunking of the time series
%
% Output: 
%
% sleepspringdataset = a nested cell array containing sleep data chunked
%   aroudn DST points and controls with length = total number of
%   participants with identified spring DST transition points in dataset
%
% sleepautumndataset = same as above, but with DST transitions occuring in
%   autumn.
%
% jidpringdataset = same as above, but for JID data with DST transitions
%   occuring in spring
%
% jidautumndataset = same as above, but for JID data occuring in autumn.
%
% Log run 16/05/2024 codelabgamma 
% functionpath = 'G:\GitHub\Paper_specific\DST_causal_impact_f\Data Preprocessing';
% sourcefolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024';
% outputfolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out';
% sleepbuffer = 8; 
% controls = [-1 -2 1 2]; % surrounding 4 days
% chunkdays = 15; % days surrounding event  
%
%
% 
% Matija Čuljak, 2024

% Add folder path containing functions
addpath(functionpath);

% SLEEP DATA PROCESSING %

% Get daily sleep times for each participant
[sleepdata, sleepfilenames] = getdailysleepseries(sourcefolder,sleepbuffer);

% Get corresponding dates for daily sleep data
sleepdates = getdailysleepdates(sourcefolder,sleepbuffer);

% Extract DST information for sleep times
[sleepdstidx, sleepconidx, sleepdstseason, sleepdstdate] = getdstinfo(sleepdates,controls);

% Extract sleep times chunked around DST points
[sleepseries, sleepfilterinfo] = getchunkedseries(sleepdata,sleepdstidx,sleepconidx,chunkdays);

% Reshape the sleep data and filter for NaNs
[sleepshaped, sleepreshapefilterinfo] = reshapesleep(sleepseries);

% Save data processing info for sleep data
getdatasummary([sleepdstidx' sleepconidx' sleepdstseason' sleepdstdate'], ...
    {sleepfilterinfo sleepreshapefilterinfo} ,sleepfilenames,outputfolder);

% Split datasets in to spring and autumn and export to output folder
splitseasons(sleepshaped,sleepdstseason,outputfolder,sleepfilenames);

[sleepspringdata, sleepautumndata] = splitseasons(sleepshaped,sleepdstseason,outputfolder,sleepfilenames);

% JID DATA PROCESSING % 

% Load JID data for all participants
[jiddata, djid, jidfilenames] = getjiddata(sourcefolder);

% Get daily dates for JID series
jiddates = getdailyjiddates(jiddata);

% Extract DST information for daily JIDs
[jiddstidx, jidconidx, jidstseason, jidstdate] = getdstinfo(jiddates,controls);


%Temporary code to shorten the daily JIDs to their Ndays of recording
% for i = 1:length(jiddata)
% 
%   tmp_jid = jiddata{i}.JID;
% 
%    for j = 1:jiddata{i}.NDays
% 
%       tmp_djid{j} = tmp_jid{j};
%    end
% 
%    djid{i} = tmp_djid;
% 
% clear tmp_djid
% 
% 
% end

%clear tmp* i j



% Extract daily JIDs chunked around DST points
[jidseries, jidfilterinfo] = getchunkedseries(djid,jiddstidx,jidconidx,chunkdays);

% Filter and re-shape the JID data
jidshaped = reshapejids(jidseries);

% Save data processing info for JID data
getdatasummary([jiddstidx' jidconidx' jidstseason' jidstdate'], ...
    jidfilterinfo ,jidfilenames,outputfolder);

% Split Datasets in to spring and autumn and export to output folder
splitseasons(jidshaped,jidstseason,outputfolder,jidfilenames);

[jidspringdata, jidautumndata] = splitseasons(jidshaped,jidstseason,outputfolder,jidfilenames);

end