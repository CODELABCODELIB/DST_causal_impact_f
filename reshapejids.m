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
%          Each cell array within has dimensions nrow = number of identified DST
%          and ncol = number of control time series + 1 containing chunked daily
%          50x50 JIDs
%
% Output: 
%
% shapedjids = a cell array with nrow = 2500 for each pixel of the JID and
% ncol = number of participants that contains matrices with nrow = length
% of chunked time series and ncol = number of controls + 1.
%
% Matija Čuljak, 2024

for i = 1:length(jiddst)
    % Iterate Through all participants
    tmp_par = jiddst{i};
    tmp_cell = [];
    for j = 1:length(tmp_par(:,1))
        % Iterate through all found DST transition points
        tmp_dst = tmp_par(j,:);
        tmp_joined = [];

        % Iterate through all chunked time series (DST + controls) per
        % identified DST transition if they are not empty (had enough data
        % surrounding DST for chunking)
        if ~any( cellfun(@isempty, tmp_dst ))
           
            for k = 1:length(tmp_dst)
                 
                tmp_chunk = tmp_dst{k};
                % Now reshape 32x50x50 JIDs to 2500x31
                tmp_mat = cell2mat(tmp_chunk);
                tmp_shaped = reshape(tmp_mat,2500,31);
                % Append the control time series the DST time series
                tmp_joined = [tmp_joined, tmp_shaped];

            end
            % Now reshape to get cell array of 2500 x number of conrols 
            % cell array for each chunked series
            tmp_celled = mat2cell(tmp_joined,[ones(1,2500)],[31 31 31 31 31]);

            for l = 1:length(tmp_celled)
                % Concatinate the columns for the DST and controls for each
                % JID pixel to one cell array
                tmp_cat{l} = cat(1, tmp_celled{l,:})';

            end
            tmp_cell{j} = tmp_cat';
            
        else
            
            tmp_cell{j} = [];

        end
    end

    shapedjids{i} = tmp_cell;

end

end