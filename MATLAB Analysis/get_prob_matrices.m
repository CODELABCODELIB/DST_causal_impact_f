function get_prob_matrices(sourcefolder,min_n,probplots)
% Goes through the binary matrices contining significant pixels for general
% effect, positive effect, and negative effect of DST and the corresponding first onset of DST
% effect matrices and creates probability matrices indicating how likely
% signficant DST impact is for each pixel. Additionally creates corresponding mean
% matrices using the first onset (in days) parameter. 
%
% Usage:
%
% get_prob_matrices(min_n,probplots)
%
% Input:
%
% sourcefolder = a folder path (string) where .mat files with pooled
%   causal impact JID data are stored
%
% min_n = the minimum number of observations required per pixel in order for
%   the probability value to be included in probability matrices
%
% probplots = optional plotting of probability and mean onset plots for
%   spring and autumn DST events
%
%
% Matija Čuljak, 2024

mats = load([sourcefolder '/JID_Pooled_Effect.mat']);
f_names = fieldnames(mats);
binary_idx = [1 2 3 7 8 9]; % field name indices of binary matrices 
onset_idx = [4 5 6 10 11 12]; % field name indices of first onset matrices

for i = 1:length(binary_idx)

    % Get current mat
    cur_mat = mats.(f_names{binary_idx(i)});
    ons_mat = mats.(f_names{onset_idx(i)});

    % Sum up all DST events
    sum_mat = sum(cat(3,cur_mat{:}),3,"omitnan");
    sum_mat(sum_mat<min_n) = 0; % Ignore pixels with less than 10 values
    
    % Get number of NaNs per pixel
    nans_mat = zeros(50,50);
    for j = 1:length(cur_mat)
        nans_mat = nans_mat + double(isnan(cur_mat{j}));
    end

    % Get probability matrix (subtracting NaNs)
    prob_mat = sum_mat./(repelem(length(cur_mat),50,50) - nans_mat);
    prob_mats.(f_names{binary_idx(i)}) = prob_mat;

    % Get mean matrices for first onset JIDs
    onset_mats.(f_names{onset_idx(i)}) = mean(cat(3,ons_mat{:}),3,"omitnan");


end

save([sourcefolder '/probability_matrices.mat'],"prob_mats",'onset_mats');

if probplots
    %% Plots to check binary matrices results
    for i = 1:2

        if i == 1
            season = 'Spring';
            d = 0;
        else
            season = 'Autumn';
            d = 3;
        end

        figure

        for j = 1:3

            subplot(2,3,j)
            hplot = heatmap(prob_mats.(f_names{binary_idx(j+d)}),'Colormap',gray);
            hplot.GridVisible = "off";
            % Change ticks
            XLabels = 1:50;
            % Convert each number in the array into a string
            CustomXLabels = string(XLabels);
            % Replace all but the fifth elements by spaces
            CustomXLabels(10) = '0.1';
            CustomXLabels(20) = '1';
            CustomXLabels(30) = '4';
            CustomXLabels(40) = '20';

            CustomXLabels(50) = ' ';
            CustomXLabels(mod(XLabels,10) ~= 0) = " ";
            hplot.XDisplayLabels = CustomXLabels;
            hplot.YDisplayLabels = CustomXLabels;
            hplot.YDisplayData=flip(hplot.YDisplayData);
            % Change axis labels
            hplot.XLabel = 'ITI(k)[s]';
            hplot.YLabel = 'ITI(k+1)[s]';
            hplot.FontSize = 16;


            subplot(2,3,j+3)
            hplot = heatmap(onset_mats.(f_names{onset_idx(j+d)}),'Colormap',gray);
            hplot.GridVisible = "off";
            % Change ticks
            XLabels = 1:50;
            % Convert each number in the array into a string
            CustomXLabels = string(XLabels);
            % Replace all but the fifth elements by spaces
            CustomXLabels(10) = '0.1';
            CustomXLabels(20) = '1';
            CustomXLabels(30) = '4';
            CustomXLabels(40) = '20';

            CustomXLabels(50) = ' ';
            CustomXLabels(mod(XLabels,10) ~= 0) = " ";
            hplot.XDisplayLabels = CustomXLabels;
            hplot.YDisplayLabels = CustomXLabels;
            hplot.YDisplayData=flip(hplot.YDisplayData);
            % Change axis labels
            hplot.XLabel = 'ITI(k)[s]';
            hplot.YLabel = 'ITI(k+1)[s]';
            hplot.FontSize = 16;

            sgtitle([season,' Porbability + Onset '])

        end
        set(gcf, 'Position',  [100, 100, 800*2, 400*2])
    end
end

end