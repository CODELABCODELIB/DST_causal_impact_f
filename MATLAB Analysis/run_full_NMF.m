function run_full_NMF(sourcefolder,minR,maxR,season,idxF,idxL)
% Runs through full non-negative matrix factorization process for given
% season (spring or autumn DST events), using defined minumum and maximum
% ranks. The outputs are saved in directories created in the sourcefolder,
% with the final outputs giving the best meta-JID and meta-series
% decompositions for each DST event. 
% The NNMF process consists of the following steps:
% 1) Cross-validation, where dictionaries are generated for each NNMF rank 
%   and test error is genrated for each one
% 2) The best rank is selected based on minmum test error
% 3) Using the best ranks for each DST event, the most stable decompositions 
%   of meta JIDs and meta series are then generated.
%
% Usage:
%
% run_full_NMF(sourcefolder,minR,maxR,season,idxF,idxL)
%
% Input:
%
% sourcefolder = folder where 4-D matrices contianing point-wise impact
%   outputs from causal impact for each DST event are stored.
%
% minR = the minimum number of ranks/patterns used for running NNMF
%
% maxR = the maximum number of ranks/patterns used for running NNMF
% 
% idxF = the DST event idx to start from 
%
% Dependencies:
% - Statistics and machine learning toolbox for random sampling
% - SPAMS package for generating dictionaries 
% 
% Code adapted from:
% https://github.com/codelableidenvelux/Multi_dayOscillations_2022/blob/main/generate_best_D_short.m 
% by Enea Ceolini, Leiden University 
%
% Matija Čuljak, 2024

cd(sourcefolder)

% Iterate through selected seasons

for i = idxF:idxL
    % Cross-validation
    NMF_CV(i,minR,maxR,season)
end

% Find best rank
NMF_find_best_rank(idxF,minR,maxR,season)

for i = idxF:idxL
% Find best decomposition
NMF_generate_best_decomp(i,season)
end

% Find best rank
NMF_find_best_rank(idxF,minR,maxR,season)
