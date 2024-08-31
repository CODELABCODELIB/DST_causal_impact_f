%% Gather JID using 24 hour JID data & Sleep trajectories 
% Load smartphone tap data from agestudy nl 
% Check if there is at least 15 days of data surrounding DST
% Gather and store sleep data 
% Gather and store JIDs. 
% Depends on G:\GitHub\Long_term_sleep_log_specific in addition 

%% input path 

phonepath = 'G:\Data_deposit\Smartphone_pool';

%% Output data

% store data as PID_sleep.mat PID_JID.mat

outpath = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024';

%% Load potential data table

rawp = 'G:\Data_deposit\Smartphone_pool\raw\folder2';
tmp_tbl = parquetread([rawp, '\1aeb7b4d-9dde-4377-9738-b42be454dc0e_metadata.parquet']);
tmp_tbl(ismember(tmp_tbl.os_type, "ios"),:) = []; % remove iOS
warning('iOS data removed')

%% Hack to truncate table (ses summary output from previous run)
% for j = 1:size(tmp_tbl,1)
% hack_legacy_id{j} = ['138e', replace(tmp_tbl.participation_id{j}, '-', ''),'28eb'];
% end
% 
% for j = 1:length(datainfo.Filenames)
% done_id{j} = datainfo.Filenames{1,j}(1:end-10);
% end
% 
% tmp_done = ismember(hack_legacy_id, done_id);
% tmp_tbl(tmp_done,:) = []; % remove done IDs

%% Go through each candidate subject and create a .mat containing sleep and JID respectively

for i = 1:size(tmp_tbl,1)
    clear tmp_Data tmp_taps tmp_start tmp_end exObj*;
    try
        legacy_id = ['138e', replace(tmp_tbl.participation_id{i}, '-', ''),'28eb'];
        tmp_Data= getTapDataParsed(legacy_id,'deviceType', 'Phone', 'OS', 'Win' ...
            ,'RawDataDir', [phonepath,'\raw\folder2'], ...
            'ParsedDataDir',[phonepath,'\parsed'],  'Refresh', 1);
    catch ME % possible there is no data giving an error by getTapDataParsed
        tmp_Data = [];
        warning(ME.message);
        continue
    end
    if isempty(tmp_Data.taps)

        continue
    end

    idxE = cellfun(@isempty, tmp_Data.taps.taps);
    tmp_taps = cell2mat([tmp_Data.taps(~idxE, :).taps]); clear idxE

    % remove any values which are impossibole, as in smaller than 1st of Jan
    % 2016 and greater than now.
    boundaryt1 = posixtime(datetime('01/01/2016', 'Format', 'MM/dd/yyyy'))*1000;
    boundaryt2 = posixtime(datetime("now"))*1000;
    tmp_taps(tmp_taps<boundaryt1) = [];
    tmp_taps(tmp_taps>boundaryt2) = [];


    tmp_start = min(tmp_taps);
    tmp_start = (floor(tmp_start./(1000*60*60*24)))*(1000*60*60*24); % floor to midnight UTC
    tmp_end = max(tmp_taps);


    % Is there 15 days of data surrounding DST?

    tmp_dstpresence = isdst(datetime(tmp_start./1000,'ConvertFrom', 'posixtime', 'TimeZone','Europe/Amsterdam'):day(1):datetime(tmp_end./1000,'ConvertFrom', 'posixtime', 'TimeZone','Europe/Amsterdam'));
    tmp_dstdays = and(sum(tmp_dstpresence == true)>15, sum(tmp_dstpresence == false)>15);


    if tmp_dstdays

        % Files to store the output

        exObjS = matfile([outpath,'\', legacy_id , '_Sleep.mat']);
        exObjS.Properties.Writable = true;

        %% Gather sleep data
        [Sleeptap.Sleep_UTC,Sleeptap.Wake_UTC] = getresttimesphone_v2(tmp_Data, 60, 0, 0, 2, 10); close all % remove on-off

        exObjS.Sleep = Sleeptap;
        
        clc; fprintf('Finishped sleep participant %d ...', i); toc
        clear win_taps idxE win_tapst daily Sleeptap

    end


end
