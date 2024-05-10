function[chunkedseries] = getchunkedseries(tseries,dstidx,conidx,basedays)
% Function which symetrically chunks time series around identified DST 
% points and controls from surrounding months using a set number of base
% days
%
% Usage:
%
% [chunkedseries] = getchunkedseries(tseries,dstidx,conidx,basedays)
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
%   containing time series data from tseries chunked around DST transition 
%   points and controls from previous months. Each cell has rows = number of
%   DST transition points foun and columns = number of controls + 1
%
% Matija Čuljak, 2024

% Iterate through all participants in tseries
for i = 1:length(tseries)
    
    tmp_chunked = [];
    % Store participant dst and control data
    tmp_ts = tseries{i};
    tmp_dstidx = dstidx{i};
    tmp_conidx = conidx{i};

    % Iterate through all identified DST points
    for j = 1:length(tmp_dstidx)

        skiprest = false; 
        % If participant has any DST transition points, loop through them
        if ~isempty(tmp_dstidx) 
            
            tmp_idexs = [tmp_dstidx(j) tmp_conidx{j,:}];
            
            % Iterate through DST + control indices
            for n = 1:length(tmp_idexs)
            
                % Get baseline and endpoint indices
                tmp_baseline = tmp_idexs(n) - basedays;
                tmp_endpoint = tmp_idexs(n) + basedays;
        
                % if there is enought data around the index point store the chunked data
                if tmp_baseline >= 1 && tmp_endpoint <= width(tmp_ts) && ~skiprest == true
                    tmp_chunked{j,n} = tmp_ts(:,tmp_baseline:tmp_endpoint);
                else
                    tmp_chunked{j,n} = []; % If there arent enough days in either direction, set as nan
                    skiprest = true; % Skip the rest of the indices for this DST point
                end 

            end

        else

            chunkedseries{i} = nan;

        end

    end

% Store all of the chunked time series
chunkedseries{i,:} = tmp_chunked; 

end


clear tmp* i j n

end