function get_jid_causal_results(sourcefolder,outfolder,jidplots)
% Takes a sourcefolder containing .mat files with the summary statistics
% and time series outputs of causal impact analysis and reshapes the raw
% matrices in to a struct output file for each participant. Also optionally
% plots the summary statistics across the JID for all individuals.
%
% Usage:
%
% get_jid_causal_results(sourcefolder,outfolder,jidplots)
%
% Input:
% 
% sourcefolder = a folder path (string) contining .mat files with causal
%   impact results
%
% outfolder = a folder path (string) where the reshaped jid causal results
%   should be exported
%
% jidplots = boolean which determines whethe summary statistcs will be plotted
%   across the JID (true) or not (false) for each participant/file found
%
% Output:
%
% Saves a .mat file to the sourcefolder directory in a new folder 'JID_Causal_Shaped'
%   contining the following variables:
%
%   SummaryStatsAverage = a 50x50 matrix for each average summary statistic
%       from causal impact analysis
%       
%   SummaryStatsCumulative = same as obove, but the summary statstics are
%       for cumulative impact instead of average
%
%   SeriesOutput = contains the point-wise impact time series resuts from
%           causal impact analysis in the form of a 50x50 cell array for
%           each DST event.
%
%   SeriesSource = contains the original input target time series used in 
%           causal impact analysis in the form of a 50x50 cell array for
%           each DST event.
%
%   NControls = the number of controls that were used for analysis
%
%   FileNames = the original name of the causal impact output file
%
% Matija Čuljak, 2024

% Get JID causal impact reults file names
cd(sourcefolder)
jidfiles = dir("Causalresults*JID*.mat");
jidfiles = {jidfiles.name};

for i = 1:length(jidfiles) % loop through all found files

    % Load participant file
    jidres = load(jidfiles{i});

    % Get series and summary outputs
    series = jidres.seriesresults;
    summary = jidres.summaryresults;

    % Seperate results from each DST to seperate cells
    series = mat2cell(series,size(series,1),repelem(14,size(series,2)/14));
    summary = mat2cell(summary,size(summary,1),repelem(15,size(summary,2)/15));

    % Reset objects in nested loop
    avgsums = [];
    cumsums = [];
    dstsers = [];
    dst_source = [];

    % Loop through each identified DST and reshape the causal results
    for j = 1:length(series)

        dstser = series{j};
        dstsum = summary{j};

        % Split average and cumulative summary results
        avgsum = dstsum(1:2:end,:);
        cumsum = dstsum(2:2:end,:);

        % Reshape to 50x50 cell arrays for each summary statistic
        avgsum = mat2cell(avgsum,size(avgsum,1),repelem(1,15));
        avgsum = cellfun(@(x) reshape(x,50,50),avgsum,'un',0);
        avgsums{j} = avgsum;

        cumsum = mat2cell(cumsum,size(cumsum,1),repelem(1,15));
        cumsum = cellfun(@(x) reshape(x,50,50),cumsum,'un',0);
        cumsums{j} = cumsum;

        % Reshape time series data to 50x50 cell arrays per seres output
        dstser = mat2cell(dstser,repelem(31,size(dstser,1)/31),repelem(1,14));
        dstser = mat2cell(dstser,size(dstser,1),repelem(1,14));
        dstser = cellfun(@(x) reshape(x,50,50),dstser,'un',0);
        dstsers{j} = dstser(:,9:11); % Keep the point-wise impact and CIs only
        dst_source{j} = dstser(:,1);

    end

    % Store participant results
    SummaryStatsAverage{i} = avgsums;
    SummaryStatsCumulative{i} = cumsums;
    SeriesOutput{i} = dstsers; 
    NControls{i} = jidres.NControls;
    FileNames{i} = jidfiles{i};
    SeriesSource{i} =  dst_source;

end

% Save files
mkdir(outfolder);
save([outfolder,'/JID_causal_shaped.mat'],'SummaryStatsAverage','SummaryStatsCumulative','SeriesOutput','SeriesSource','NControls','FileNames','-v7.3');



%% OPTIONAL PLOTS %%


if jidplots == true

    for i = 1:length(jidfiles)

        tiledlayout('flow')
        nexttile
        % Average p-value plot
        plotsum = SummaryStatsAverage{i}{1}{15};
        hplot = heatmap(plotsum,'ColorLimits',[0 0.05]);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        hplot.GridVisible = "off";
        title(append("File ", num2str(i)," average p-values"))

        % Average absolute effect plot
        nexttile
        plotabs = SummaryStatsAverage{i}{1}{6};
        plotabs(plotsum > 0.05) = 0;
        hplot = heatmap(plotabs);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        hplot.GridVisible = "off";
        title(append("File ", num2str(i)," average absolute effect"))

        % Average relative effect plot
        nexttile
        plotrel = SummaryStatsAverage{i}{1}{10};
        plotrel(plotsum > 0.05) = 0;
        hplot = heatmap(plotrel);
        hplot.YDisplayData=flip(hplot.YDisplayData);
        hplot.GridVisible = "off";
        title(append("File ", num2str(i)," average relative effect"))

        uiwait
    end
end

end