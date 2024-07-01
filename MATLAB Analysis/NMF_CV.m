function NMF_CV(d,IDX)
% Subject level cross-validation for finding the best rank for NNMF.
% Creates new folder in current directory with results for each participan.
%
% Usage:
%
% NMF_CV(d,IDX)
%
% Input:
%
% d = a 4-D matrix containing 50x50 JID matrices for each participant, with
%   each JID pixel having 31 days of point-wise impact data from causal
%   impact analysis
% 
% IDX = index of participant to perform cross-validation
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


fprintf("Received %d\n", IDX)

% SPAMS installation paths
addpath('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Packages\spams-matlab-v2.6');
addpath('C:\Users\matij\Desktop\DST PROJECT\Analysis Stuff\Packages\spams-matlab-v2.6\build\');

%% intiialization
n_scales = size(d, 2);

numPatterns = 3:14; % dictionary sizes
numRep = 100;
lambda = 0;         % sparsity control for the coefficients alpha
gamma1 = 0;         % sparsity control on the dictionary patterns

train_err = zeros(length(numPatterns), numRep);
test_err = zeros(length(numPatterns), numRep);

split = 0.9;

% Reshape 15x50x50 matrix to 15x2500
masked_a = reshape(squeeze(d(IDX, :, :, :)), n_scales, 2500);

% nan-guard
masked_a(isnan(masked_a)) = 0;

% Make matrix non-negative
mm = min(masked_a, [], 1); % get matrix minimum for each day (column)
masked_a = masked_a - min(mm); % Add global minimum to matrix

X = masked_a;
[~,n] = size(X);

for k = 1:length(numPatterns)
    
    K = numPatterns(k); % randomly select K columns
    ind = randsample(1:size(X,2),K); % from the data matrix X
    D0 = X(:,ind);
    path = ['./staNMFDicts/SUB',num2str(IDX),'/CV/K=',num2str(K),'/'];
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
        fprintf("SUB %d - RANK %d - rep %d \n", IDX, K, i);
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

path = ['./staNMFDicts/SUB',num2str(IDX),'/CV/'];
save([path,'train_test_CV.mat'], 'train_err', 'test_err');


end