function [] = pool_sleep_param(sleepparams,sleepcausal)
% Takes structs containing the reuslts of causal impact analysis as well
% the parameters extarcted from the point-wise impact and pools all of the 
% results into spring and autumn datasets. Additionally calculates the 
% FDR corrected p-values using the average p-values obtained from causal
% impact analysis. 
%
% Usage:
%
% pool_sleep_param(sleepparams,sleepcausal)
%
% Input:
%
% sleepparams = a cell array contining structs with parameters extracted
%   from the point-wise impact of causal impact analysis
%
% sleepcausal = a cell array contining structs with output from causal impact
%   analysis
%
% Matija Čuljak, 2024

onset_autumn = []; offset_autumn = []; pos_autumn = []; neg_autumn = [];
onset_spring = []; offset_spring = []; pos_spring = []; neg_spring = [];
pw_autumn = []; pw_spring =[];
p_spring = []; p_autumn = []; ncon_autumn = []; ncon_spring = [];
original_idx_spring = []; original_idx_autumn = [];

for i = 1:length(sleepparams)

    tmp_par = sleepparams{i};
    tmp_pw = sleepcausal{i};

    for j = 1:length(tmp_par)

        tmp_dst = tmp_par{j};

        if ~isempty(tmp_dst)

            % Check whether current DST event is spring or autumn
            if strcmp('Autumn',sleepcausal{i}.FileName(15:20))

                p_autumn = [p_autumn tmp_pw.SummaryStatsAverage{j}(:,15)];
                ncon_autumn = [ncon_autumn tmp_pw.NControls(j)];
                onset_autumn = [onset_autumn tmp_dst.Onset];
                offset_autumn = [offset_autumn tmp_dst.Offset];
                pos_autumn = [pos_autumn tmp_dst.PositiveChange];
                neg_autumn = [neg_autumn tmp_dst.NegativeChange];
                pw_autumn = [pw_autumn tmp_pw.SeriesOutput{j}(:,9)];
                original_idx_autumn = [original_idx_autumn i];

            else

                p_spring = [p_spring tmp_pw.SummaryStatsAverage{j}(:,15)];
                ncon_spring = [ncon_spring tmp_pw.NControls(j)];
                onset_spring = [onset_spring tmp_dst.Onset];
                offset_spring = [offset_spring tmp_dst.Offset];
                pos_spring= [pos_spring tmp_dst.PositiveChange];
                neg_spring = [neg_spring tmp_dst.NegativeChange];
                pw_spring = [pw_spring tmp_pw.SeriesOutput{j}(:,9)];
                original_idx_spring = [original_idx_spring i];

            end

        end

    end

end

% FDR adjustment
padjust = fdr_BH([p_spring p_autumn],0.05);

p_fdr_spring = padjust(1:length(p_spring));
p_fdr_autumn = padjust(length(p_spring)+1:end);

cd('C:\Users\matij\Desktop\DST PROJECT')

path = './pooledSleepDat/';
mkdir(path);

save([path,'pooled_sleep_parameters.mat'], 'onset_autumn', 'offset_autumn', ...
    'pos_autumn', 'neg_autumn', 'onset_spring', 'offset_spring', 'pos_spring', 'neg_spring');

save([path,'pooled_sleep_pointwise.mat'], 'pw_autumn', 'pw_spring', ...
    'p_spring', 'p_autumn', 'p_fdr_spring', 'p_fdr_autumn', 'ncon_autumn', 'ncon_spring','original_idx_spring','original_idx_autumn');

end