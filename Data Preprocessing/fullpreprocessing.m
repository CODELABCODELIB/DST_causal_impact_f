function [sleepspringdata, sleepautumndata] = fullpreprocessing(datatype,sleepbuffer,controls,chunkdays,sourcefolder,outputfolder,printprogress)
% Runs the entire preprocessing step for sleep and JID data, taking
% a datatype to process (sleep, JID or all), a source folder where the raw 
% tapigraphy sleep and JID data are, and an outputfolder where the processed
% data will be saved. Also has options for the sleep onset buffer used to get
% daily sleep times, the controls that will be extracted surrounding the DST 
% transition points, and how many days will be used surrouding each DST transition point and 
% control in chunking. 
%
% Usage:
%
% [sleepspringdata, sleepautumndata] = fullpreprocessing(functionpath,sourcefolder,outputfolder,sleepbuffer,controls,chunkdays)
%
% Input:
% 
% datatype = a string which determines whether all data types will be
%   processed (datatype == "all"), only JIDs will be processed
%   ("JID") or if only sleep data will be processed ("sleep")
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
% sourcefolder = a folder path (string) where all raw sleep and JID
%   data is contained
%
% outputfolder = a folder path (string) where processed data for each
%   participant will be stored
%
% printprogress = a boolian determening if function will print progress
%   of processing (true) or not (false)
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
% *Final JID datasets are not used as output variables due to their high memory
% usage
%
% Log run 16/05/2024 codelabgamma 
% functionpath = 'G:\GitHub\Paper_specific\DST_causal_impact_f\Data Preprocessing';
% sourcefolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024';
% outputfolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out';
% sleepbuffer = 8; 
% controls = [-1 -2 1 2]; % surrounding 4 days
% chunkdays = 15; % days surrounding event  
%
% Log run 30/05/2024 codelabgamma
% addpath(genpath('G:\GitHub\Paper_specific\DST_causal_impact_f'))
% cd ('G:\GitHub\Paper_specific\DST_causal_impact_f')
% sourcefolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024';
% outputfolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out';
% datatype = "all";
% sleepbuffer = 8;
% controls = [-3 -2 -1 1 2 3];
% chunkdays = 15;
% functionpath = cd;
% printprogress = true;
% [sleepspringdata, sleepautumndata] = fullpreprocessing(datatype,sleepbuffer,controls,chunkdays,sourcefolder,outputfolder,printprogress);
%
% Log run 19/06/2024 codelabgamma
% addpath(genpath('G:\GitHub\Paper_specific\DST_causal_impact_f'))
% cd ('G:\GitHub\Paper_specific\DST_causal_impact_f')
% sourcefolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024';
% outputfolder = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out';
% datatype = "sleep";
% sleepbuffer = 8;
% controls = [-3 -2 -1 1 2 3];
% chunkdays = 15;
% functionpath = cd;
% printprogress = true;
% [sleepspringdata, sleepautumndata] = fullpreprocessing(datatype,sleepbuffer,controls,chunkdays,sourcefolder,outputfolder,printprogress);
% Log run 
% Matija Čuljak, 2024

% If datatype either sleep or all, run sleep data preprocessing
if strcmpi(datatype,"sleep") || strcmpi(datatype,"all")

    % SLEEP DATA PROCESSING %

    % Get daily sleep times for each participant
    [sleepdata, sleepfilenames] = getdailysleepseries(sourcefolder,sleepbuffer);

    % Get corresponding dates for daily sleep data
    sleepdates = getdailysleepdates(sourcefolder,sleepbuffer);

    % Extract DST information for sleep times
    [sleepdstidx, sleepconidx, sleepdstseason, sleepdstdate] = getdstinfo(sleepdates,controls,-1);

    % Extract sleep times chunked around DST points
    [sleepseries, sleepfilterinfo] = getchunkedseries(sleepdata,sleepdstidx,sleepconidx,chunkdays);

    % Reshape the sleep data and filter for NaNs
    [sleepshaped, sleepreshapefilterinfo] = reshapesleep(sleepseries);

    % Save data processing info for sleep data
    getdatasummary([sleepdstidx' sleepconidx' sleepdstseason' sleepdstdate'], ...
        {sleepfilterinfo sleepreshapefilterinfo} ,sleepfilenames,outputfolder);

    % Split datasets in to spring and autumn and export to output folder
    [sleepspringdata, sleepautumndata] = splitseasons(sleepshaped,sleepdstseason,outputfolder,sleepfilenames);
    
    if printprogress
        disp(append("Sleep data processing complete, ", num2str(length(sleepfilenames)), " total files found."))
    end


end

% If datatype either JID or all, run JID data preprocessing
if strcmpi(datatype,"JID") || strcmpi(datatype,"all")

    % JID DATA PROCESSING %

    % Set source folder as current directory
    cd(sourcefolder)

    % Get file names of all JID data
    jidfiles = dir("*JID*.mat");
    jidfilenames = {jidfiles.name};

    % Preallocate preprocessing summary array sizes
    jiddstinfo = cell(length(jidfilenames),4);
    jidfilters = cell(1,length(jidfilenames))';

    % Perform preprocessing for each JID file found
    for i = 1:length(jidfilenames)

        % Load JID data for all participants
        [jiddata, jiddaily] = getjiddata(jidfilenames{i},sourcefolder);

        % Get daily dates for JID series
        jiddates = getdailyjiddates(jiddata);

        % Extract DST information for daily JIDs
        [jiddstidx, jidconidx, jiddstseason, jiddstdate] = getdstinfo(jiddates,controls,0);

        % Extract daily JIDs chunked around DST points
        [jidseries, jidfilterinfo] = getchunkedseries(jiddaily,jiddstidx,jidconidx,chunkdays);

        % Filter and re-shape the JID data
        jidshaped = reshapejids(jidseries);

        % Split Datasets in to spring and autumn and export to output folder
        splitseasons(jidshaped,jiddstseason,outputfolder,jidfilenames{i});

        % Store filtering info
        jiddstinfo(i,1) = jiddstidx; jiddstinfo(i,2) = jidconidx;
        jiddstinfo(i,3) = jiddstseason; jiddstinfo(i,4) = jiddstdate;
        jidfilters{i} = jidfilterinfo;

        if printprogress
            disp(append("Processed JID file ", jidfilenames{i} , " ", num2str(i), " of ", num2str(length(jidfilenames))));
        end

    end
    
    % Save data processing info for all JID data
    getdatasummary(jiddstinfo,jidfilters,jidfilenames',outputfolder);

end

end