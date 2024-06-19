function [causalparams] = getparameters(cdata,onsett,paramplot)
% Takes a struct containing the field .SeriesOutput contining the time
% series output of causal impact analysis and outputs the first onset
% (within onsett days threshold), last offset, total positive effect, and
% total negative effect.
%
% Usage:
%
% [causalparams] = getparameters(cdata,onsett)
%
% Input:
%
% cdata = a struct contining a .SeriesOutput field with the time series
%   output of causal impact analysis
%
% onsett = the number of days following DST within which an effect onset is
%   considered for parametrization (int)
% 
% paramplot = boolean determining whether to plot the point-wise time
%   series along with the onset and offset parameters for each participant
%   (true) or not (false)
%
% Output:
%
% causalparams = a struct with the following fields:
% 
%   .Onset = the first onset (within onsett days threshold) (days)
%
%   .Offset = last offset (days)
%
%   .PositiveChange = total positive point-wise effect 
%
%   .NegativeChange = total negative point-wise effect 
%
% Matija Čuljak, 2024

% Load DST causal impact series output
tmp_dst = cdata;

% If no nans (causal impact analysis was successfull)
if ~ anynan(tmp_dst)

    % Get the point-wise impact along with confidence intervals
    tmp_pweffect = tmp_dst(:,1);
    tmp_pwlower = tmp_dst(:,2);
    tmp_pwupper = tmp_dst(:,3);

    % Find when 0 is out of CI bounds
    tmp_issig = ~(tmp_pwupper >= 0 & tmp_pwlower <= 0);

    % Find all onsets within the threshold number of days
    tmp_onset = find((diff(tmp_issig(16:(16+onsett))))==1)+1;
    
    % If sample 1 is significant, add as first onset
    if tmp_issig(16) == 1 ; tmp_onset = [1 ; tmp_onset] ; end

    % If any onsets found, obtain parameters
    if ~isempty(tmp_onset)

        % Parameter 1: effect onset
        tmp_fonset = tmp_onset(1);

        % Parameter 2 : effect offset
        tmp_offset = find((diff(tmp_issig(16:end))==-1))+1; % Find all offsets
        % If effect still significant at last time point, set offset as end
        if tmp_issig(end) == 1 ; tmp_offset = [tmp_offset ; length(tmp_issig)] ; end
        % Take last valid onset and retrieve it's corresponding offset
        tmp_loffset = tmp_offset(length(tmp_onset));

        % Parameters 3-4 : Total positive effect and total negative effect

        % Pool all the positive and negative effects together
        tmp_allsig = tmp_pweffect(tmp_issig);
        tmp_possig = tmp_allsig(tmp_allsig>0);
        tmp_negsig = tmp_allsig(tmp_allsig<0);

        % Summing up all the time points
        tmp_negsum = sum(tmp_negsig);
        tmp_possum = sum(tmp_possig);

        % Store parameters
        causalparams.Onset = tmp_fonset;
        causalparams.Offset = tmp_loffset;
        causalparams.PositiveChange = tmp_possum;
        causalparams.NegativeChange = tmp_negsum;

        % Plot results of parametrization
        if paramplot == true
            hold on
            plot(tmp_pweffect)
            plot(tmp_pwlower)
            plot(tmp_pwupper)
            plot(tmp_issig)
            xline(tmp_fonset+15)
            xline(tmp_loffset+15)
            hold off
            shg
            uiwait
        end

    else
        causalparams = []; % If no onsets found, return empty
    end

else
    causalparams = [];
end

end