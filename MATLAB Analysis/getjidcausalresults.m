function [jidcausal] = getjidcausalresults(sourcefolder,plots)
% Takes a sourcefolder containing .mat files with the summary statistics
% and time series outputs of causal impact analysis and reshapes the raw
% matrices in to a struct output file for each participant. Also optionally
% plots the summary statistics across the JID for a chosen participant.
%
% Usage:
%
% [jidcausal] = getjidcausalresults(sourcefolder,plotidx)
%
% Input:
% 
% sourcefolder = a folder path (string) contining .mat files with causal
%   impact results
%
% plots = boolean which determines whethe summary statistcs will be plotted
%   across the JID (true) or not (false) for each participant/file found
%
% Output:
%
% jidcausal = a cell array contianing causal impact results from all
%   discovered files/participants. Each cell contains a struct with the
%   following fields:
%
%   .SummaryStatsAverage = contains a 50x50 matrix for each average summary statistic
%       from causal impact analysis
%       
%   .SummaryStatsCumulative = same as obove, but the summary statstics are
%       for cumulative impact instead of average
%
%   .SeriesOutput = contains a 50x50 cell array for each time series output
%       with each cell having length = DST chunk size
%
%   .NControls = the number of controls that were used for analysis
%
%   .FileName = the original name of the causal impact output file
%
% Matija Čuljak, 2024

% Get JID causal impact reults file names
cd(sourcefolder)
tmp_jidfiles = dir("Causalresults*JID*.mat");
tmp_jidfiles = {tmp_jidfiles.name};

for i = 1:length(tmp_jidfiles) % loop through all found files

    % Load participant file
    tmp_jidres = load(tmp_jidfiles{i});

    % Get series and summary outputs
    tmp_series = tmp_jidres.seriesresults;
    tmp_summary = tmp_jidres.summaryresults;

    % Seperate results from each DST to seperate cells
    tmp_series = mat2cell(tmp_series,size(tmp_series,1),repelem(14,size(tmp_series,2)/14));
    tmp_summary = mat2cell(tmp_summary,size(tmp_summary,1),repelem(15,size(tmp_summary,2)/15));

    % Reset objects in nested loop
    tmp_avgsums = [];
    tmp_cumsums = [];
    tmp_dstsers = [];

    % Loop through each identified DST and reshape the causal results
    for j = 1:length(tmp_series)

        tmp_dstser = tmp_series{j};
        tmp_dstsum = tmp_summary{j};

        % Split average and cumulative summary results
        tmp_avgsum = tmp_dstsum(1:2:end,:);
        tmp_cumsum = tmp_dstsum(2:2:end,:);

        % Reshape to 50x50 cell arrays for each summary statistic
        tmp_avgsum = mat2cell(tmp_avgsum,size(tmp_avgsum,1),repelem(1,15));
        tmp_avgsum = cellfun(@(x) reshape(x,50,50),tmp_avgsum,'un',0);
        tmp_avgsums{j} = tmp_avgsum;

        tmp_cumsum = mat2cell(tmp_cumsum,size(tmp_cumsum,1),repelem(1,15));
        tmp_cumsum = cellfun(@(x) reshape(x,50,50),tmp_cumsum,'un',0);
        tmp_cumsums{j} = tmp_cumsum;

        % Reshape time series data to 50x50 cell arrays per seres output
        tmp_dstser = mat2cell(tmp_dstser,repelem(31,size(tmp_dstser,1)/31),repelem(1,14));
        tmp_dstser = mat2cell(tmp_dstser,size(tmp_dstser,1),repelem(1,14));
        tmp_dstser = cellfun(@(x) reshape(x,50,50),tmp_dstser,'un',0);
        tmp_dstsers{j} = tmp_dstser;
    end

    % Store participant results
    jidcausal{i}.SummaryStatsAverage = tmp_avgsums;
    jidcausal{i}.SummaryStatsCumulative = tmp_cumsums;
    jidcausal{i}.SeriesOutput = tmp_dstsers;
    jidcausal{i}.NControls = tmp_jidres.NControls;
    jidcausal{i}.FileName = tmp_jidfiles{i};

end

% Optionally plot heatmaps of summary statistic averages for all
% participants
for i = 1:length(tmp_jidfiles)
if plots == true

    tiledlayout('flow')
    nexttile
    % Average p-value plot
    plotsum = jidcausal{i}.SummaryStatsAverage{1}{15};
    hplot = heatmap(plotsum,'ColorLimits',[0 0.05]);
    hplot.YDisplayData=flip(hplot.YDisplayData);
    hplot.GridVisible = "off";
    title(append("File ", num2str(i)," average p-values"))

    % Average absolute effect plot
    nexttile
    plotabs = jidcausal{i}.SummaryStatsAverage{1}{6};
    plotabs(plotsum > 0.05) = 0;
    hplot = heatmap(plotabs);
    hplot.YDisplayData=flip(hplot.YDisplayData);
    hplot.GridVisible = "off";
    title(append("File ", num2str(i)," average absolute effect"))

    % Average relative effect plot
    nexttile
    plotrel = jidcausal{i}.SummaryStatsAverage{1}{10};
    plotrel(plotsum > 0.05) = 0;
    hplot = heatmap(plotrel);
    hplot.YDisplayData=flip(hplot.YDisplayData);
    hplot.GridVisible = "off";
    title(append("File ", num2str(i)," average relative effect"))

    uiwait
end

clear i j tmp*

end