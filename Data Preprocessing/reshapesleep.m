function [sleepshaped, shapefilterinfo] = reshapesleep(sleepseries)
% Takes a nested cell array containing time series chunked around DST and
% controls for each participant and reshapes all the time series to a single cell
% per identified DST. Additionally, fills in NaN missing values using
% linear interpolation for each time series for each DST unless there are 2
% or more consecutive NaNs.
%
% Usage:
%
% [sleepshaped, shapefilterinfo] = reshapesleep(sleepseries)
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
% shapefilterinfo = struct containing information about chunked series that
%   were either excluded or interpolated due to nans, with
%   the following structs:
%
%   .HasDST = boolean indicating for each identified DST point
%       if it was was excluded due to the DST
%       series having consecutive nans (1) or not (0)
%
%   .NControls = same as above, but instead provides an integer for each
%                identified DST point indicating how many controls are
%                left at the end of the filtering process
%
%   .FilteredControls = nested cell array containing the exact indices of
%       control time series that were filtered out of
%       dataset due to consecutive nans
%
%   .InterpolatedSeries = same as obove, but instead containing the indices of
%       time series that had non-consecutive nans and were linearly interpolated
%
% Matija Čuljak, 2024

interpinfo = [];
for i = 1:length(sleepseries) % loop through all participants

tmp_par = sleepseries{i};
tmp_shapeddst = [];
tmp_interpdst = [];
tmp_hascontrols = [];
tmp_hasdst = [];
% Iterate through each row (DST) if participant has not been filtered out by previous step (not empty)
if ~isempty(tmp_par)
    for j = 1:height(tmp_par)

        tmp_interpinfo = [];
        tmp_filter = false;
        tmp_dst = tmp_par(j,:); % Get one row of data (DST + controls)
        tmp_dstempty = cellfun(@isempty,tmp_dst); % Check for empty series

        % If there is at least 1 control that is not empty, reshape the data
        if sum(tmp_dstempty(:) == 0) >= 2

            tmp_dst(tmp_dstempty) = []; % remove empty (excluded data)
            tmp_series = tmp_dst; 
            tmp_shaped = cell2mat(tmp_series); % Reshape the data
            tmp_shaped = reshape(tmp_shaped,length(tmp_dst{1}),length(tmp_series));

            % Reset variables in nested loop
            tmp_finalcontrols = [];
            tmp_nancols = [];
            tmp_filterinfo = [];
            tmp_interpinfo = [];
            tmp_hasdst{j}  = false;
            

            % If any nans found in reshaped data, iterate through each column to check for NaNs
            if anynan(tmp_shaped)
                for k = 1:width(tmp_shaped) 
                    
                    if tmp_filter == true; break; end % stop looping if DST series filtered
                    tmp_col = tmp_shaped(:,k);
                    
                    if anynan(tmp_col)
                        % if column contains more than 1 consecutive nan
                        if (~isempty(strfind( isnan(tmp_col'), true(1,2) )))
                            % if DST series, filter out whole DST
                             if k == 1; tmp_filter = true; tmp_hasdst{j} = false;
                            % if one of the controls, store the index
                            else; tmp_nancols = [tmp_nancols k];
                            end
                        else 
                            % if not consecutive, fill using linear interp
                            tmp_shaped(:,k) = fillmissing(tmp_col, 'linear');
                            tmp_interpinfo = [tmp_interpinfo k];
                        end
                    end
                end

                % Remove controls that had consecutive nans
                tmp_shaped(:,tmp_nancols) = [];
                tmp_filterinfo{j} = tmp_nancols;
                
                % If there are no controls left, filter out current DST
                if width(tmp_shaped) < 2
                tmp_filter = true;
                end
                
            end
            
            % If filtering conditions met, store reshaped DST and controls
            if tmp_filter == false
            tmp_shapeddst{j} = tmp_shaped;
            tmp_interpdst{j} = tmp_interpinfo;
            tmp_finalcontrols{j} = width(tmp_shaped);
            else
            tmp_shapeddst{j} = [];
            tmp_interpdst{j} = [];
            tmp_finalcontrols{j} = [];
            end

        end
    end
else
    % If participant data was empty (filtered by previous step)
    tmp_shapeddst = [];
    tmp_hasdst = nan;
    tmp_finalcontrols = nan;
    tmp_filterinfo = nan;
    tmp_interpdst = nan;
end

    
    % Store results of reshaping for each participant
    sleepshaped{i} = tmp_shapeddst;
    
    % Store filtering info
    shapefilterinfo.HasDST{i,:} = tmp_hasdst;
    shapefilterinfo.FilteredControls{i,:} = tmp_filterinfo;
    shapefilterinfo.InterpolatedSeries{i,:} = tmp_interpdst;
    shapefilterinfo.NControls{i,:} = tmp_finalcontrols;

end

clear i j tmp*

end