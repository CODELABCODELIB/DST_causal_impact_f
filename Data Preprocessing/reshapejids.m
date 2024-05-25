function [shapedjids] = reshapejids(jiddst)
% Takes a nested cell array of data for each participant 
% containing daily JID series chunked around DST transition points
% and outputs a cell array containing chunked time series for each pixel
% of the JID for each participant. 
%
% Usage:
% [shapedjids] = reshapejids(jiddst)
%
% Input:
% 
% jiddst = A nested cell array containing chunked DST data for each participant.
%   Each cell array within has dimensions rows = number of identified DST
%   and columns = number of control time series + 1 containing chunked daily
%   50x50 JIDs
%
% Output: 
%
% shapedjids = a cell array with rows = 2500 for each pixel of the JID and
%   columns = number of participants that contains matrices with nrow = length
%   of chunked time series and ncol = number of controls + 1.
%
% Matija Čuljak, 2024

for i = 1:length(jiddst)

    % Iterate through each participant
    tmp_par = jiddst{i};
    tmp_cell = [];
    
    % If participant not filtered out by previous steps (not empty)
    if ~isempty(tmp_par)
    for j = 1:length(tmp_par(:,1)) % Iterate through all found DST transition points
        
        tmp_dst = tmp_par(j,:);
        tmp_joined = [];

        % Iterate through all chunked time series (DST + controls) per
        % identified DST transition if they are not empty (had enough data
        % surrounding DST for chunking)
        tmp_dstempty = cellfun(@isempty,tmp_dst);

        % If there is at least 1 control that is not empty, reshape the data
        if sum(tmp_dstempty(:) == 0) >= 2

            tmp_dst(tmp_dstempty) = []; % remove empty (excluded data)
            
            for k = 1:length(tmp_dst)
                 
                tmp_chunk = tmp_dst{k};

                % Now reshape chunklengthx50x50 JIDs to 2500xchunklength
                tmp_mat = cell2mat(tmp_chunk');
                tmp_shaped = reshape(tmp_mat,2500,length(tmp_chunk));

                % Append the control time series to the DST time series
                tmp_joined = [tmp_joined, tmp_shaped];

            end

            % Now reshape to get cell array of 2500 x number of controls 
            % cell arrays for each chunked series
            tmp_celled = mat2cell(tmp_joined,[ones(1,2500)],[repelem(length(tmp_chunk),length(tmp_dst))]);
            tmp_cat = cell(1,length(tmp_celled));
            
            for l = 1:length(tmp_celled)
                
                % Concatinate the columns for the DST and controls for each
                % JID pixel to one cell array
                tmp_cat{l} = cat(1, tmp_celled{l,:})';

            end

            % Store reshaped data for identified DST transition point
            tmp_cell{j} = tmp_cat';
            
        else
            
            tmp_cell{j} = [];

        end
    end
    
    % Store all reshaped data for participant
    shapedjids{i} = tmp_cell;
    else

    shapedjids{i} = []; % If participant was previously filtered, set as empty

    end

end

clear tmp* i j k

end