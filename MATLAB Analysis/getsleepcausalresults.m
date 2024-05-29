function [sleepcausal] = getsleepcausalresults(sourcefolder,plots)
% Takes a sourcefolder containing .mat files with the summary statistics
% and time series outputs of causal impact analysis and reshapes the raw
% matrices in to a struct output file for each participant. Also optionally
% plots histograms of summary statistics for all participants.
%
% Usage:
%
% [sleepcausal] = getsleepcausalresults(sourcefolder,plots)
%
% Input:
% 
% sourcefolder = a folder path (string) contining .mat files with causal
%   impact results
%
% plots = boolean determening whether to plot histograms of summary
%   statistics (true) or not (false).
%
% Matija Čuljak, 2024

% Get sleep causal impact reults file names
cd(sourcefolder)
tmp_sleepfiles = dir("Causalresults*Sleep*.mat");
tmp_sleepfiles = {tmp_sleepfiles.name};

for i = 1:length(tmp_sleepfiles) % loop through all found files

    % Load participant file
    tmp_sleepres = load(tmp_sleepfiles{i});

    % Get series and summary outputs
    tmp_series = tmp_sleepres.seriesresults;
    tmp_summary = tmp_sleepres.summaryresults;

    % Seperate results from each DST to seperate cells
    tmp_series = mat2cell(tmp_series,size(tmp_series,1),repelem(14,size(tmp_series,2)/14));
    tmp_summary = mat2cell(tmp_summary,size(tmp_summary,1),repelem(15,size(tmp_summary,2)/15));

    tmp_avgsum = [];
    tmp_cumsum = [];

    % Loop through each identified DST and split summary statistics
    for j = 1:length(tmp_series)

        tmp_dstser = tmp_series{j};
        tmp_dstsum = tmp_summary{j};

        % Split average and cumulative summary results
        tmp_avgsum{j} = tmp_dstsum(1:2:end,:);
        tmp_cumsum{j} = tmp_dstsum(2:2:end,:);

    end

    % Store participant results
    sleepcausal{i}.SummaryStatsAverage = tmp_avgsum;
    sleepcausal{i}.SummaryStatsCumulative = tmp_cumsum;
    sleepcausal{i}.SeriesOutput = tmp_series;
    sleepcausal{i}.NControls = tmp_sleepres.NControls;
    sleepcausal{i}.FileName = tmp_sleepfiles{i};

end

if plots == true

    % Average p-value plot
    figure
    for i = 1:length(tmp_sleepfiles); plotsum(i) = sleepcausal{i}.SummaryStatsAverage{1}(15); end
    histogram(plotsum,'BinWidth',0.01)
    title("Sleep data average p-values")

    % Average absolute effect plot
    figure
    for i = 1:length(tmp_sleepfiles); plotabs(i) = sleepcausal{i}.SummaryStatsAverage{1}(6); end
    histogram(plotabs,'BinWidth',0.1)
    title("Sleep data average absolute effect")

    % Average relative effect plot
    figure
    for i = 1:length(tmp_sleepfiles); plotrel(i) = sleepcausal{i}.SummaryStatsAverage{1}(10); end
    histogram(plotrel,'BinWidth',0.1)
    title("Sleep data average relative effect")
end

clear i j tmp*

end