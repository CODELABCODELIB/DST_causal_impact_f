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

rawp = 'G:\Data_deposit\Smartphone_pool\raw'; 
tmp_tbl = parquetread([rawp, '\1aeb7b4d-9dde-4377-9738-b42be454dc0e_metadata.parquet']);
tmp_tbl(ismember(tmp_tbl.os_type, "ios"),:) = []; % remove iOS
warning('iOS data removed')

%% Go through each candidate subject and create a .mat containing sleep and JID respectively

for i = 1:size(tmp_tbl,1)
clear tmp_Data tmp_taps tmp_start tmp_end exObj*; 
try
    legacy_id = ['138e', replace(tmp_tbl.participation_id{i}, '-', ''),'28eb'];
    tmp_Data= getTapDataParsed(legacy_id,'deviceType', 'Phone', 'OS', 'Win' ...
        ,'RawDataDir', [phonepath,'\raw'], ...
        'ParsedDataDir',[phonepath,'\parsed'],  'Refresh', 0);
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
exObj = matfile([outpath,'\', legacy_id , '_JID.mat']);
exObj.Properties.Writable = true;

exObjS = matfile([outpath,'\', legacy_id , '_Sleep.mat']);
exObjS.Properties.Writable = true;

%% Gather sleep data 
            [Sleeptap.Sleep_UTC,Sleeptap.Wake_UTC] = getresttimesphone_v2(tmp_Data, 60, 0, 0, 2, 10); close all % remove on-off

exObjS.Sleep = Sleeptap; 
%% obtain JID at 24 hourl resolution
    tmp_24hours = [tmp_end - tmp_start]./(1000*60*60*24);
    % Note the starting time
    exObj.Starttime(1,1) =  tmp_start;
    % Note the number of days
    exObj.NDays(1,1) = tmp_24hours;
    tic
    for h = 1:(floor(tmp_24hours))
        begin = tmp_start + [(h-1)*(24*60*60*1000)];
        ending = begin + [(24*60*60*1000)]; % 24 hour steps

        
        win_taps = tmp_Data.taps((tmp_Data.taps.start >= begin) & (tmp_Data.taps.stop <= ending), :); % spot the 24 hour bin

        idxE = cellfun(@isempty, win_taps.taps);
        win_tapst = cell2mat([win_taps(~idxE, :).taps]); clear idxE

        if size(win_tapst,1) > 10;
            try
            daily{h,1} = FullJID(win_taps.taps);
            catch
            daily{h,1} = reshape(zeros(2500,1),50,50);
            end
        else
            daily{h,1} = reshape(zeros(2500,1),50,50);
        end
        %clear hourly win_taps begin ending tmp_hours
    end
            exObj.JID = daily; 

            
    clc; fprintf('Finishped JID participant %d ...', i); toc
    clear win_taps idxE win_tapst daily Sleeptap

end


end
