function pool_jid_pw(jidcausal,jidparams)
% Takes structs containing the reuslts of causal impact analysis as well
% the parameters extarcted from the point-wise impact and pools all of the 
% DST events together. Additionally re-shapes the JIDs
% from 15x50x50 cell arrays to a 4-D matrix with all participant data.
%
% Usage:
%
% pool_jid_pw(jidcausal,jidparams)
%
% Input:
%
% jidparams = a cell array contining structs with parameters extracted
%   from the point-wise impact of causal impact analysis
%
% jidcausal = a cell array contining structs with output from causal impact
%   analysis
%
% Matija Čuljak, 2024

pix_pw = zeros(2500,15);

for i = 1:length(jidcausal)

    par = jidcausal{i};

    for j = 1:2500

        pix_p = par.SummaryStatsAverage{1}{15}(j);

        if pix_p < 0.05 % if p val significant, store point-wise impact
            pix_pw(j,:) = par.SeriesOutput{1}{9}{j}(17:end); % Only keep data points after DST (idx 17 onward)
        else
            pix_pw(j,:) = NaN(15,1);
        end

    end

    mat = reshape(pix_pw',15,50,50);
    pooled_jids(i, :, :, :) = mat;

end

% Add optional FDR-corrected + neighbour thresholding

% Also add optional Ncontrol filter

% Store file
cd('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Data')

path = './PooledJID/';
mkdir(path);

save([path,'pooled_JID.mat'],'pooled_jids');


end