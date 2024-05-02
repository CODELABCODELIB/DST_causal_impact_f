function [sleepshaped] = reshapesleep(sleepseries)
% Takes a nested cell array containing time series chunked around DST and
% controls for each participant and reshapes all the time series to a single cell
% per identified DST.
%
% Usage:
% [sleepshaped] = reshapesleep(sleepseries)
%
% Input:
% sleepseries = A nested cell array with length = number of participants,
%              containing cells with with nrow = number of identified DST
%              points for participant and ncol = number of controls + 1.
%              The cells contain time series of sleep data with length = chunk
%              size.
%
% Output:
%
% sleepshaped = Nested cell vector with length = number of participants and
%               cells length = number of identified DST points
%               
%
% Matija Čuljak, 2024
for i = 1:length(sleepseries)

% check there are no NaNs 
tmp_par = sleepseries{i};
tmp_shapeddst = [];
% Iterate through each row (DST)
    for j = 1:height(tmp_par)

        tmp_dst = tmp_par(j,:); % Get one row of data (DST + controls)

        if ~any( cellfun(@isempty, tmp_dst )) % If there are no empty chunks
            tmp_series = tmp_dst; 
            tmp_shaped = cell2mat(tmp_series); % Reshape the data
            tmp_shapeddst{j} = reshape(tmp_shaped,length(tmp_dst{1}),length(tmp_series));
        end
    
    end

    sleepshaped{i} = tmp_shapeddst;
end

clear i j tmp*

end