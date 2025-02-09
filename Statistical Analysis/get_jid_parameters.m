function get_jid_parameters(sourcefolder,onsett,pplots)
% Takes a cell array contining structs with outputs of causal impact analysis
% and uses point-wise effect in the time series outputs to obtain
% parameters measuring the onset, offset and effect of DST on JID data. 
%
% Usage:
%
% get_jid_parameters(sourcefolder,outfolder,onsett,jidparamplots)
%
% Input:
%
% sourcefolder = a folder path (string) contining .mat files with causal
%   impact results.
%
% onsett = an integer value which determines within how many days a
%   significant effect onset has to take place in order for it to be
%   considered for further analysis.
%
% pplots = boolean which determines whether to plot parametrization results
%   for each pixel of each DST event (true) or not (false).
%
% Output:
%
% Saves a JID_parameters.mat file with the following variables:
% 
%   Onset = the first onset (within onsett days threshold) (days)
%
%   Offset = last offset (days)
%
%   PositiveChange = total positive point-wise effect 
%
%   NegativeChange = total negative point-wise effect 
%
% *Uses the getparameters function for parameter extraction
%
% Matija Čuljak, 2024

% Load reshaped causal results
load([sourcefolder '/JID_causal_shaped.mat'],'SeriesOutput','FileNames')

% Loop through all parctipants
for i = 1:length(SeriesOutput)

    % Reset objects in nested loop
    ondst = []; ofdst = []; podst = []; nedst = [];
    par = SeriesOutput{i};

    % Loop through all identified DST points
    for j = 1:length(par)

        dst = par{j};
        onjid = []; ofjid = []; pojid = []; nejid = [];

        % Loop throug all JID pixels
        for k = 1:numel(dst{1})

            % Get pointwise effect and CI series
            pwdst = [dst{1}{k} dst{2}{k} dst{3}{k}];
            % Get parameters
            parameters = getparameters(pwdst,onsett,false);

            if ~isempty(parameters)
                onjid(k) = parameters.Onset;
                ofjid(k) = parameters.Offset;
                pojid(k) = parameters.PositiveChange;
                nejid(k) = parameters.NegativeChange;
            else
                onjid(k) = nan;
                ofjid(k) = nan;
                pojid(k) = nan;
                nejid(k) = nan;
            end

        end

        % Reshape back to 50x50 JIDs
        ondst{j} = reshape(onjid,50,50);
        ofdst{j} = reshape(ofjid,50,50);
        podst{j} = reshape(pojid,50,50);
        nedst{j} = reshape(nejid,50,50);

    end

    % Store all DST results for participant
    Onset{i} = ondst;
    Offset{i} = ofdst;
    PositiveChange{i} = podst;
    NegativeChange{i} = nedst;

    %% Optional Plots %% 
    if pplots == true && ~isempty(ofdst{1})
        

        % Take all parameters
        tiledlayout(2,2)

        all{1} = ondst{1};
        all{2} = ofdst{1};
        all{3} = podst{1};
        all{4} = nedst{1};
        varnames = {['Onset time (days)'] ['Offset time (days)'] ['Total positive impact'] ['Total negative impact'] };

        for j = 1:length(all)
            nexttile
            hplot = heatmap(all{j});
            hplot.GridVisible = "off";
            hplot.Colormap = gray;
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
            % Color Bar Label
            hs = struct(hplot);
            ylabel(hs.Colorbar, varnames{j});
            % Change axis labels
            hplot.XLabel = 'ITI(k)[s]';
            hplot.YLabel = 'ITI(k+1)[s]';
            hplot.FontSize = 16;
        end

        set(gcf, 'Position',  [100, 100, 800*1.5, 700*1.5])

        if strcmp('Autumn',FileNames{i}(15:20)); season = "Autumn"; 
        else ; season = "Spring";
        end
        
        sgtitle(append("File ", FileNames{i}(22:61)," ", season, " Transition"))

        uiwait
    end
end

% Save results of parametrization
save([sourcefolder '/JID_parameters.mat'],'Onset','Offset','PositiveChange','NegativeChange');

end