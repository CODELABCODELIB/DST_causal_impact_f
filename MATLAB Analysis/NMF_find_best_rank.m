function NMF_find_best_rank(n_events,minR,maxR,season)
% Follwing cross-validation, finds the best rank using the min mean
% test error for each DST event in given season.
%
% Usage:
%
% NMF_find_best_rank(n_events,minR,maxR,season)
%   
% Input:
% 
% n_events = number of DST events in given season that were run through cross-validation
%
% minR = the minimum ranks/patterns to consider for selection (integer)
%
% maxR = the maximum ranks/patterns to consider for selection (integer)
%
% season = a string determening whether to use spring DST data ('spring') or
%   autumn DST data ('autumn') sets.
% 
% Code adapted from:
% https://github.com/codelableidenvelux/Multi_dayOscillations_2022/blob/main/find_best_rank_v5.m
% by Enea Ceolini, Leiden University
%
% Matija Čuljak, 2024


% Select best rank for each participant
ranks = minR:maxR;
preferred_ranks = zeros(n_events,1);
for IDX = 1:n_events
    load([['./staNMFDicts' season '/DST'], num2str(IDX), '/CV/train_test_CV.mat'])
    [~, best_rank_idx] = min(mean(test_err(:, 1:100), 2));
    preferred_ranks(IDX) = ranks(best_rank_idx);
end

save(['./preferred_ranks_',season,'.mat'], 'preferred_ranks')

end