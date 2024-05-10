function [sleepshaped, interpinfo] = reshapesleep(sleepseries)
% Takes a nested cell array containing time series chunked around DST and
% controls for each participant and reshapes all the time series to a single cell
% per identified DST. Additionally, fills in NaN missing values using
% linear interpolation for each time series for each DST unless there are 2
% or more consecutive NaNs, in which case the DST and all of its controls
% are filtered from the output.
%
% Usage:
%
% [sleepshaped] = reshapesleep(sleepseries)
%
% Input:
%
% sleepseries = A nested cell array with length = number of participants,
%   containing cells with with rows = number of identified DST
%   points for participant and columns = number of controls + 1.
%   The cells contain time series of daily sleep time data with 
%   length = chunk size.
%
% Output:
%
% sleepshaped = Nested cell vector with length = number of participants and
%   cells length = number of identified DST points
%
% interpinfo = Nested cell vector with length = number of participants with
%   each cell containing indices of the dst and control time series
%   which were linearly interpolated.
% 
% Matija Čuljak, 2024

interpinfo = [];
for i = 1:length(sleepseries) % loop through all participants

tmp_par = sleepseries{i};
tmp_shapeddst = [];
tmp_interpdst = [];
% Iterate through each row (DST)
    for j = 1:height(tmp_par)
        tmp_interpinfo = [];
        filter = false;
        tmp_dst = tmp_par(j,:); % Get one row of data (DST + controls)

        if ~any( cellfun(@isempty, tmp_dst )) % If there are no empty chunks
            tmp_series = tmp_dst; 
            tmp_shaped = cell2mat(tmp_series); % Reshape the data
            tmp_shaped = reshape(tmp_shaped,length(tmp_dst{1}),length(tmp_series));
            
            % If any nans found in reshaped data, iterate through each column to check for NaNs
            if anynan(tmp_shaped)
               
                for k = 1:width(tmp_shaped) 
                    
                    if filter == true; break
                    end

                    tmp_col = tmp_shaped(:,k);

                    if anynan(tmp_col)
                        % if column contains more than 1 consecutive nan
                        % filter this identified DST out of output
                        if (~isempty(strfind( isnan(tmp_col'), true(1,2) )))
                            filter = true;
                        else 
                            % if not consecutive, fill using linear interp
                            tmp_shaped(:,k) = fillmissing(tmp_col, 'linear');
                            tmp_interpinfo = [tmp_interpinfo k];
                    
                        end
                    end
                end
            end
            
            % If filtering conditions not met, store DST transition data.
            if filter == false
            tmp_shapeddst{j} = tmp_shaped;
            tmp_interpdst{j} = tmp_interpinfo;

            end
        end
    end

    interpinfo{i} = tmp_interpdst;
    sleepshaped{i} = tmp_shapeddst;
end

clear i j tmp*

end