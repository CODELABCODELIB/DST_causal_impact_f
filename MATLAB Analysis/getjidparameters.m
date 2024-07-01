function [jidparams] = getjidparameters(jidcausal,onsett,jidplots)
% Takes a cell array contining structs with outputs of causal impact analysis
% and uses point-wise effect in the time series outputs to obtain
% parameters measuring the onset, offset and effect of DST on JID data. 
%
% Usage:
%
% [jidparams] = getjidparameters(jidcausal,onsett,paramplot)
%
% Input:
%
% jidcausal = a cell array contining structs with output from causal impact
%   analysis of sleep data.
%
% onsett = the number of days following DST within which an effect onset is
%   considered for parametrization (int)
%
% jidplots = boolean determining whether to plot parameters across JID for
%   each participant (true) or not (false)
%
% Output:
%
% jidparams = For each participant, outputs a struct with the following fields:
% 
%   .Onset = the first onset (within onsett days threshold) (days)
%
%   .Offset = last offset (days)
%
%   .PositiveChange = total positive point-wise effect 
%
%   .NegativeChange = total negative point-wise effect 
%
% *Uses the getparameters function for parameter extraction
%
% Matija Čuljak, 2024

% Loop through all parctipants
for i = 1:length(jidcausal)

    % Reset objects in nested loop
    tmp_ondst = []; tmp_ofdst = []; tmp_podst = []; tmp_nedst = [];
    tmp_par = jidcausal{i}.SeriesOutput;

    % Loop through all identified DST points
    for j = 1:length(tmp_par)

        tmp_dst = tmp_par{j};
        tmp_onjid = []; tmp_ofjid = []; tmp_pojid = []; tmp_nejid = [];

        % Loop throug all JID pixels
        for k = 1:numel(tmp_dst{1})

            % Get pointwise effect and CI series
            tmp_pwdst = [tmp_dst{9}{k} tmp_dst{10}{k} tmp_dst{11}{k}];
            % Get parameters
            tmp_parameters = getparameters(tmp_pwdst,onsett,false);

            if ~isempty(tmp_parameters)
                tmp_onjid(k) = tmp_parameters.Onset;
                tmp_ofjid(k) = tmp_parameters.Offset;
                tmp_pojid(k) = tmp_parameters.PositiveChange;
                tmp_nejid(k) = tmp_parameters.NegativeChange;
            else
                tmp_onjid(k) = nan;
                tmp_ofjid(k) = nan;
                tmp_pojid(k) = nan;
                tmp_nejid(k) = nan;
            end

        end

        % Reshape back to 50x50 JIDs
        tmp_ondst{j} = reshape(tmp_onjid,50,50);
        tmp_ofdst{j} = reshape(tmp_ofjid,50,50);
        tmp_podst{j} = reshape(tmp_pojid,50,50);
        tmp_nedst{j} = reshape(tmp_nejid,50,50);

    end

    % Store all DST results for participant
    jidparams{i}.Onset = tmp_ondst;
    jidparams{i}.Offset = tmp_ofdst;
    jidparams{i}.PositiveChange = tmp_podst;
    jidparams{i}.NegativeChange = tmp_nedst;

    if jidplots == true && ~isempty(tmp_ofdst{1})
        %% Plot all paramaters across JID

        % Take all parameters
        tiledlayout(2,2)

        tmp_all{1} = tmp_ondst{1};
        tmp_all{2} = tmp_ofdst{1};
        tmp_all{3} = tmp_podst{1};
        tmp_all{4} = tmp_nedst{1};
        tmp_varnames = {['Onset time (days)'] ['Offset time (days)'] ['Total positive impact'] ['Total negative impact'] };

        for j = 1:length(tmp_all)
            nexttile
            hplot = heatmap(tmp_all{j});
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
            ylabel(hs.Colorbar, tmp_varnames{j});
            % Change axis labels
            hplot.XLabel = 'ITI(k)[s]';
            hplot.YLabel = 'ITI(k+1)[s]';
            hplot.FontSize = 16;
        end

        set(gcf, 'Position',  [100, 100, 800*1.5, 700*1.5])

        if strcmp('Autumn',jidcausal{i}.FileName(15:20)); tmp_season = "Autumn"; 
        else ; tmp_season = "Spring";
        end
        
        sgtitle(append("File ", jidcausal{i}.FileName(22:61)," ", tmp_season, " Transition"))

        uiwait
    end
end





end