function [jidcausal] = getjidcausalresults(sourcefolder,plotidx)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
% Could have it so you select which participants you want plots from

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
    jidcausal{i}.FileName = tmp_jidfiles{i};

    % Optionally plot heatmaps of summary statistic averages
    
    if i == plotidx
    % P-value plot
    plotsum = reshape(tmp_avgsum{1}(:,15),50,50);
    hplot = heatmap(plotsum,'ColorLimits',[0 0.05]);
    hplot.YDisplayData=flip(hplot.YDisplayData);
    

    % Absolute effect plot (thresholded for significance)

    % Relative effect plot (thresholded for significance)
    

    end
    
end
clear i j tmp*

end