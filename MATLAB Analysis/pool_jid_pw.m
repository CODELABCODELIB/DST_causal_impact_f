function pool_jid_pw(fdr,neighbour,ncon)
% Takes structs containing the point-wise impact results of causal impact analysis
% as well as the number of contols used for each DST event and pools the point-wise impact
% results. Additionally thresholds the data based on significance with optional FDR correction 
% as well as an n neighbouring pixels threshold. Finally, re-shapes the JIDs in to a 4-D matrix 
% with data from all participants.
%
% Usage:
%
% pool_jid_pw(jidcausal,fdr,neighbour,ncon)
%
% Input:
%
% jidcausal = a cell array contining structs with output from causal impact
%   analysis
%
% fdr = a boolean which determines whether JID pixels will be thresholded
%   using FDR-corrected p-values (true) or raw p-values (false)
%
% neighbour = an integer value which is used to determine how many
%   neighbouring significant pixels are needed for a pixel to pass
%   thresholding. For example, 0 = no neighbouring pixels required (all significant pixels
%   used), 7 = the maximum number of possible surrounding pixels (3x3
%   window in 2d space)
%   
% ncon = an integer determening the minimum number of controls required
%   for each DST event to be included in pooled output
%
% Matija Čuljak, 2024

pix_pw = zeros(2500,15);

load('./JID_parameters.mat','Onset')
load('./JID_causal_shaped.mat','SeriesOutput','SummaryStatsAverage','NControls')

for i = 1:length(SeriesOutput)

    sub_ser = SeriesOutput{i};
    sub_sum = SummaryStatsAverage{i};
    sub_on = Onset{i};
    sub_con = NControls{i}(1);

    % Iterate through JID pixels
    for j = 1:2500

        pix_pw(j,:) = sub_ser{1}{1}{j}(17:end); % only keep data points after DST (idx 17 onward)

        if ~isempty(sub_on) 
            pix_p(j,:) = sub_sum{1}{15}(j); % get p-value of pixel IF onset within threhsold days found
        else
            pix_p(j,:) = NaN;
        end

    end

    if fdr == true ; pix_p = fdr_BH(pix_p,0.05)'; end % FDR correction

    % Neighbourhood search
    mat_p = reshape(pix_p,50,50);               % Get 50x50 mat of p-values
    mask_p = mat_p;                             % Create mask
    mask_p(mask_p >= 0.05 | isnan(mask_p)) = 0; % where non-sig. and nan = 0
    mask_p(mask_p ~= 0) = 1;                    % and sig. values = 1
    K = ones(3,3);                              % set convolution kernel as 3x3 window
    n_neighbour = conv2(mask_p,K,'same');       % sum up neighborhood for each pixel

    % threshold pixels without enough surrounding significant neighbors
    mat_thresh = reshape((~(mat_p < 0.05 & n_neighbour >= neighbour) | isnan(mat_p) ),1,2500);
    pix_pw(mat_thresh,:) = zeros;

    % Reshape filtered data to Nx15x50x50 matrix
    mat = reshape(pix_pw',15,50,50);

    if sub_con >= ncon % if enough controls, store in 4D matrix
        pooled_jids(i, :, :, :) = mat;
    end

end

% Store files

save('/JID_Pooled.mat','pooled_jids')


end