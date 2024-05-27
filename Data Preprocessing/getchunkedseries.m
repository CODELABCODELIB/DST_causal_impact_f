function[chunkedseries,filterinfo] = getchunkedseries(tseries,dstidx,conidx,basedays)
% Symetrically chunks time series around identified DST transition points and
% controls from surrounding months using a set number of base days. Additionally
% filters out DST transition points and controls that do not have enough
% surrounding data points to be chunked.
%
% Usage:
%
% [chunkedseries, filterinfo] = getchunkedseries(tseries,dstidx,conidx,basedays)
%
% Input:
% 
% tseries = a cell column contaning time series data with 
%   length = number of participants
%
% dstidx = a cell column of same length as tseries containing the indices
%   for identified DST transition points in the time series
%
% condidx = a cell column of same length as tseries containing the indices
%   for control points in the time series with rows =
%   number of DST points and columns = number of controls
%
% basedays = the number of days to use before and after a dst transition
%   in the chunking of the time series
%
% Output: 
%
% chunkedseries = a cell array with length the same as tseries
%   containing time series data chunked around DST transition 
%   points and controls from surrounding months. Each cell has rows = number of
%   DST transition points foun and columns = number of controls + 1
%
% filterinfo = struct containing information about DST transition points
% and controls that were excluded from the dataset due to not having enough
% surrounding data. 
%
%   .HasDST = boolean array indicating for each participant (cell in t-series)
%       whether they have any identified DST points in their data (1) or
%       not (0)
%
%   .HasDSTChunk = nested cell array with boolean for each identified DST point
%       indicating if it had enough data surroundig the DST index for
%       for chunking (1) or not (0)
%
%   .FilteredControls = nested cell array containing the indices of
%       control time series that were filtered out of
%       dataset due to not having enough surrounding data for chunking
%
% Matija Čuljak, 2024

% Iterate through all participants in tseries
for i = 1:length(tseries)
    % Reset variables in nested loop
    tmp_filterpar = false;
    tmp_chunked = [];
    tmp_dstfiltercon = [];
    
    % Store participant dst and control data
    tmp_ts = tseries{i};
    tmp_dstidx = dstidx{i};
    tmp_conidx = conidx{i};
    
    % If participant has any DST transition points, loop through them
    if ~isempty(tmp_dstidx) 
        for j = 1:length(tmp_dstidx)
            
            % Reset variables
            tmp_filtercon = [];
            tmp_filterdst = false; 
            tmp_hasdstchunk{j} = true;

            % Get DST series and controls for identified DST transition
            tmp_idexs = [tmp_dstidx(j) tmp_conidx{j,:}]; 
            
            % Iterate through DST + control indices
            for k = 1:length(tmp_idexs)

                % Get baseline and endpoint indices
                tmp_baseline = tmp_idexs(k) - basedays;
                tmp_endpoint = tmp_idexs(k) + basedays;

                % if there is enough data around the index point store the chunked data
                if ~isnan(tmp_idexs(k)) && tmp_baseline >= 1 && tmp_endpoint <= length(tmp_ts) && tmp_filterdst == false

                    tmp_chunked{j,k} = tmp_ts(tmp_baseline:tmp_endpoint);

                else

                    tmp_chunked{j,k} = []; % If there are not enough days in either direction, set as empy

                    if k == 1 % If DST point could not be chunked, skip the rest of the indices
                        tmp_filterdst = true;
                        tmp_hasdstchunk{j} = false;
                    else
                        % Store the indices of controls that were filtered out
                        tmp_filtercon = [tmp_filtercon k-1]; 
                    end
                    
                end
            end

           tmp_dstfiltercon{j} = tmp_filtercon;

        end 

    else
        tmp_filterpar = true; % If there were no identifie DSTs, filter out
        filterinfo.HasDST{i,:} = false;
    end

% Store participant chunked series if filtering criteria met
if tmp_filterpar == false
    chunkedseries{i,:} = tmp_chunked; 
    % Store data filtering info
    filterinfo.HasDST{i,:} = true;
    filterinfo.HasDSTChunk{i,:} = tmp_hasdstchunk;
    filterinfo.FilteredControls{i,:} = tmp_dstfiltercon;
else
    chunkedseries{i,:} = [];
end

end

clear tmp* i j k

end