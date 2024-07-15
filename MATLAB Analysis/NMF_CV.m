function NMF_CV(IDX,minR,maxR,season)
% DST event-level cross-validation for finding the best rank for NNMF.
% Creates new folder structure in current directory with results of
% cross-validation for each rank.
%
% Usage:
%
% NMF_CV(IDX,minR,maxR,season)
%
% Input:
% 
% IDX = index of DST event for which to perform cross-validation
%
% minR = the minimum ranks/patterns to run cross validation for as integer
%
% maxR = the maximum ranks/patterns as integer
%
% ex: minR = 1 and maxR = 4 will run cross-validation for ranks 1 through 4
%
% season = a string determening whether to run CV on spring DST data ('spring') or
%   autumn DST data ('autumn') sets.
%
% Dependencies:
% - Statistics and machine learning toolbox for random sampling
% - SPAMS package for generating dictionaries
% 
% Code adapted from:
% https://github.com/codelableidenvelux/Multi_dayOscillations_2022/blob/main/subject_level_CV_short.m 
% by Enea Ceolini, Leiden University 
%
% Matija Čuljak, 2024
%
% Log Run 14/06/2024
%
% %% Add all function paths
% functionpath = '/home/matija/GitRepos/DST_causal_impact_f-main/MATLAB Analysis';
% causalfolder = '/mnt/BETA1T/Matija/Gatherlongitudinal_JID24h_2024_out/CausalImpactROut';
% addpath(functionpath)
% 
% onsett = 10;
% plots = false;
% jidplots = false;
% fdr = true; neighbour = 5; ncon = 1;
% minR = 1; maxR = 3;
% 
% % Compile JID results
% get_jid_causal_results(causalfolder,plots);
% 
% % Extract parameters
% get_jid_parameters(onsett,jidplots);
% 
% % Pool all participant data, threshold and reshape to prep for NNMF
% pool_jid_pw(fdr,neighbour,ncon)
% 
% cd('/mnt/BETA1T/Matija/JID_NNMF_out')
% 
% % Non-Negative Matrix Factorization (spring dataset)
% for i = 159:869
% 
%     % Cross-validation
%     NMF_CV(i,minR,maxR,'spring')
% 
% end
% 
% % Find best rank
% NMF_find_best_rank(869,minR,maxR,'spring')
% 
% for i = 320:869
%     % Find best decomposition
%     NMF_generate_best_decomp(i,'spring')
% end
% 
% % Non-Negative Matrix Factorization (autumn dataset)
% for i = 1:795
%     % Cross-validation
%     NMF_CV(i,minR,maxR,'autumn')
% end
% 
% % Find best rank
% NMF_find_best_rank(795,minR,maxR,'autumn')
% 
% 
% for i = 1:795
%    % Find best decomposition
%     NMF_generate_best_decomp(i,'autumn')
% end
% 
% %


if strcmp('spring',season)
    load('./JID_Pooled_Pointwise.mat','pooled_jids_spring');
    pooled_jids = pooled_jids_spring;
elseif strcmp('autumn',season)
    load('./JID_Pooled_Pointwise.mat','pooled_jids_autumn');
    pooled_jids = pooled_jids_autumn;
end


fprintf("Received %d\n", IDX)

% SPAMS installation paths
addpath('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Packages\spams-matlab-v2.6');
addpath('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Packages\spams-matlab-v2.6\build\');

%% intiialization
n_scales = size(pooled_jids, 2);

numPatterns = minR:maxR; % dictionary sizes
numRep = 100;
lambda = 0;         % sparsity control for the coefficients alpha
gamma1 = 0;         % sparsity control on the dictionary patterns

train_err = zeros(length(numPatterns), numRep);
test_err = zeros(length(numPatterns), numRep);

split = 0.9;

% Reshape 15x50x50 matrix to 15x2500
masked_a = reshape(squeeze(pooled_jids(IDX, :, :, :)), n_scales, 2500);

% Take out NaNs and save their idx
nan_idx = all(isnan(masked_a),1);
masked_a(:,nan_idx) = [];

% Make matrix non-negative
mm = min(masked_a, [], 1); % get matrix minimum for each day (column)
masked_a = masked_a - min(mm); % Add global minimum to matrix

X = masked_a;
[~,n] = size(X);

for k = 1:length(numPatterns)
    
    K = numPatterns(k); % randomly select K columns
    ind = randsample(1:size(X,2),K); % from the data matrix X
    D0 = X(:,ind);
    path = [['./staNMFDicts' season '/DST'],num2str(IDX),'/CV/K=',num2str(K),'/'];
    mkdir(path);

    param.mode = 2;
    param.K=K;
    param.lambda=lambda;
    param.numThreads=-1;
    param.batchsize=min(1024,n);
    param.posD = true;   % positive dictionary
    param.iter = 500;  % number of iteration
    param.modeD = 0;
    param.verbose = 0; % print out update information?
    param.posAlpha = 1; % positive coefficients
    param.gamma1 = gamma1; % penalizing parameter on the dictionary patterns
    param.D = D0; % set initial values

    % For each fixed dictionary K, repeat NMF for 100 times, each with a different initial value
    for i = 1:numRep

        fprintf("DST %d - RANK %d - rep %d \n", IDX, K, i);
        mask = rand(size(X)) > (1 - split);
        m_a = X .* mask;
        
        ind = randsample(1:size(m_a,2),K);
        D0 = m_a(:,ind);
        param.D = D0;
        tic
        D = mexTrainDL(m_a, param);
        toc
        % save the dictionary for future use
        save([path,'rep',num2str(i),'Dict.mat'],'D');

        for kk = 1:k
            D(:,kk) = D(:,kk)/max(D(:,kk));
        end

        % nonnegative least squares
        alpha = mexLasso(m_a, D, param);
        recon_a = D * alpha;

        train_err(k, i) = sum(((recon_a - X) .* mask) .^ 2, [1, 2]) / sum(mask, [1,2]);
        test_err(k, i) = sum(((recon_a - X) .* ~mask) .^ 2, [1, 2]) / sum(~mask, [1,2]);

    end
end

path = [['./staNMFDicts' season '/DST'],num2str(IDX),'/CV/'];
save([path,'train_test_CV.mat'], 'train_err', 'test_err');
save([['./staNMFDicts' season '/DST'],num2str(IDX),'/nan_idx.mat'],'nan_idx')


end