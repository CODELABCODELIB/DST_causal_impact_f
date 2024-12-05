function [sleepcausal] = get_sleep_causal_results(sourcefolder,splots,iplots)
% Takes a sourcefolder containing .mat files with the summary statistics
% and time series outputs of causal impact analysis and reshapes the raw
% matrices in to a struct output file for each participant. Also optionally
% plots histograms of summary statistics for all participants.
%
% Usage:
%
% [sleepcausal] = get_sleep_causal_results(sourcefolder,splots,iplots)
%
% Input:
% 
% sourcefolder = a folder path (string) contining .mat files with causal
%   impact results
%
% splots = boolean determening whether to plot histograms of summary
%   statistics (true) or not (false).
%
% iplots = boolean determening whether to plot pointwise effects for each
%   participant file (true) or not (false).
%
% Output:
%
% sleepcausal = a cell array contianing causal impact results from all
%   discovered files/participants. Each cell contains a struct with the
%   following fields:
%
%   .SummaryStatsAverage = average summary statistics output from causal
%       impact
%
%   .SummaryStatsCumulative = same as obove, but the summary statstics are
%       for cumulative impact instead of average
%
%   .SeriesOutput = the time series outputs of causal impact analysis
%
%   .NControls = the number of controls that were used for analysis
%
%   .FileName = the original name of the causal impact output file
%
% Matija Čuljak, 2024

% Get sleep causal impact reults file names
cd(sourcefolder)
sleepfiles = dir("Causalresults*Sleep*.mat");
sleepfiles = {sleepfiles.name};

for i = 1:length(sleepfiles) % loop through all found files

    % Load participant file
    sleepres = load(sleepfiles{i});

    % Get series and summary outputs
    series = sleepres.seriesresults;
    summary = sleepres.summaryresults;

    % Seperate results from each DST to seperate cells
    series = mat2cell(series,size(series,1),repelem(14,size(series,2)/14));
    summary = mat2cell(summary,size(summary,1),repelem(15,size(summary,2)/15));

    avgsum = [];
    cumsum = [];

    % Loop through each identified DST and split summary statistics
    for j = 1:length(series)

        dstser = series{j};
        dstsum = summary{j};

        % Split average and cumulative summary results
        avgsum{j} = dstsum(1:2:end,:);
        cumsum{j} = dstsum(2:2:end,:);

    end

    % Store participant results
    sleepcausal{i}.SummaryStatsAverage = avgsum;
    sleepcausal{i}.SummaryStatsCumulative = cumsum;
    sleepcausal{i}.SeriesOutput = series;
    sleepcausal{i}.NControls = sleepres.NControls;
    sleepcausal{i}.FileName = sleepfiles{i};

end

%% Optional Plots %%

if splots == true

    % Average p-value plot
    figure
    for i = 1:length(sleepfiles); plotsum(i) = sleepcausal{i}.SummaryStatsAverage{1}(15); end
    histogram(plotsum,'BinWidth',0.01)
    title("Sleep data average p-values")

    % Average absolute effect plot
    figure
    for i = 1:length(sleepfiles); plotabs(i) = sleepcausal{i}.SummaryStatsAverage{1}(6); end
    histogram(plotabs,'BinWidth',0.1)
    title("Sleep data average absolute effect")

    % Average relative effect plot
    figure
    for i = 1:length(sleepfiles); plotrel(i) = sleepcausal{i}.SummaryStatsAverage{1}(10); end
    histogram(plotrel,'BinWidth',0.1)
    title("Sleep data average relative effect")

end

if iplots == true
    for i = 1:length(sleepcausal)
        if strcmp('Autumn',sleepcausal{i}.FileName(15:20))

            % Pointwise
            figure('Name','pointwise')
            hold on
            plot(sleepcausal{i}.SeriesOutput{1}(:,9),color = "red");
            plot(sleepcausal{i}.SeriesOutput{1}(:,10),color = "black");
            plot(sleepcausal{i}.SeriesOutput{1}(:,11),color = "black");
            xline(16,'--black')
            yline(0,'--black')
            title("Pointwise effect")
            title(append("File ", num2str(i)," Autumn Pointwise Effect"))
            %saveas(gcf,append('participant_', num2str(par), '_pixel_', num2str(pixx), 'x' ,num2str(pixy),'_pointwise.png'))
            hold off

        else

            % Pointwise
            figure('Name','pointwise')
            hold on
            plot(sleepcausal{i}.SeriesOutput{1}(:,9),color = "green");
            plot(sleepcausal{i}.SeriesOutput{1}(:,10),color = "black");
            plot(sleepcausal{i}.SeriesOutput{1}(:,11),color = "black");
            xline(16,'--black')
            yline(0,'--black')
            title(append("File ", num2str(i)," Spring Pointwise Effect"))
            %saveas(gcf,append('participant_', num2str(par), '_pixel_', num2str(pixx), 'x' ,num2str(pixy),'_pointwise.png'))
            hold off
            

        end
        shg
        uiwait
        
    end

end

end