function NMF_find_best_rank(n_subs)
% Follwing cross-validation, finds the best rank using the min mean
% test error.
%
% Usage:
%
% NMF_find_best_rank(n_subs)
%   
% Input:
% 
% n_subs = number of subjects that were run through cross-validation
%
% Code adapted from:
% https://github.com/codelableidenvelux/Multi_dayOscillations_2022/blob/main/find_best_rank_v5.m
% by Enea Ceolini, Leiden University 

% Select best rank for each participant
ranks = 3:14;
preferred_ranks = zeros(n_subs,1);
for IDX = 1:n_subs
    load(['./staNMFDicts/SUB', num2str(IDX), '/CV/train_test_CV.mat'])
    [~, best_rank_idx] = min(mean(test_err(:, 1:100), 2));
    preferred_ranks(IDX) = ranks(best_rank_idx);
end

save('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Data\preferred_ranks.mat', 'preferred_ranks')

end