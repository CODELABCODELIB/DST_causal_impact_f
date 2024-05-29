function [jidcausal] = getjidcausalresults(sourcefolder,plotidx)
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
% plotidx = a intiger value which determines what participant of the found
%   files will have summary statistics plots across the JID.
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
    tmp_avgsum = [];
    tmp_cumsum = [];
    tmp_dstsers = [];

    % Loop through each identified DST and reshape the causal results
    for j = 1:length(tmp_series)

        tmp_dstser = tmp_series{j};
        tmp_dstsum = tmp_summary{j};

        % Split average and cumulative summary results
        tmp_avgsum{j} = tmp_dstsum(1:2:end,:);
        tmp_cumsum{j} = tmp_dstsum(2:2:end,:);

        % Create cell array of VariableXCausalOutput from series output matrix
        tmp_dstsers{j} = mat2cell(tmp_dstser,repelem(31,size(tmp_dstser,1)/31),repelem(1,14));

    end

    % Store participant results
    jidcausal{i}.SummaryStatsAverage = tmp_avgsum;
    jidcausal{i}.SummaryStatsCumulative = tmp_cumsum;
    jidcausal{i}.SeriesOutput = tmp_dstsers;
    jidcausal{i}.NControls = tmp_jidres.NControls;
    jidcausal{i}.FileName = tmp_jidfiles{i};

    % Optionally plot heatmaps of summary statistic averages

    if i == plotidx

        % Average p-value plot
        figure
        plotsum = reshape(tmp_avgsum{1}(:,15),50,50);
        hplot = heatmap(plotsum,'ColorLimits',[0 0.05]);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        title(append("File ", num2str(i)," average p-values"))

        % Average absolute effect plot
        figure
        plotabs = reshape(tmp_avgsum{1}(:,6),50,50);
        hplot = heatmap(plotabs);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        title(append("File ", num2str(i)," average absolute effect"))
        
        % Average relative effect plot
        figure
        plotrel = reshape(tmp_avgsum{1}(:,10),50,50);
        hplot = heatmap(plotrel);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        title(append("File ", num2str(i)," average relative effect"))

    end
end

clear i j tmp*

end