function [causalparams] = getparameters(cdata,onsett)
% Takes a struct containing the field .SeriesOutput contining the time
% series output of causal impact analysis and outputs the first onset
% (within onsett days threshold), last offset, % total positive effect, and %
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
% Matija Čuljak, 2024

% Load participant data
tmp_testpar = cdata.SeriesOutput{:};

% Get the point-wise impact along with confidence intervals
tmp_pweffect = tmp_testpar(:,9);
tmp_pwlower = tmp_testpar(:,10);
tmp_pwupper = tmp_testpar(:,11);

% Find when 0 is out of CI bounds
tmp_issig = ~(tmp_pwupper >= 0 & tmp_pwlower <= 0);

% Parameter 1: effect onset

% Find all onsets within the threshold number of days
tmp_onset = find((diff(tmp_issig(16:(16+onsett))))==1)+1;
% Store the first onset
tmp_fonset = tmp_onset(1);

% Parameter 2 : effect offset

% Find all offsets
tmp_offset = find((diff(tmp_issig)==-1))+1;
% If effect still significant at last time point, set offset as end
if tmp_issig(end) == 1 ; tmp_offset = [tmp_offset ; length(tmp_issig)] ; end
% Take last valid onset and retrieve its corresponding offset
tmp_loffset = tmp_offset(length(tmp_onset));

% Parameter 3-4 : Total positive % effect and total % effect

% Pool all the positive and negative effects together
tmp_allsig = tmp_pweffect(tmp_issig);
tmp_possig = tmp_allsig(tmp_allsig>0);
tmp_negsig = tmp_allsig(tmp_allsig<0);

% Determine the % change for both

% Store parameters
causalparams.Onset = tmp_fonset;
causalparams.Offset = tmp_loffset;
causalparams.PositiveChange = tmp_possig;
causalparams.NegativeChange = tmp_negsig;

% Plot results for checking
hold on
plot(tmp_pweffect)
plot(tmp_pwlower)
plot(tmp_pwupper)
plot(tmp_issig)
xline(tmp_fonset+15)
xline(tmp_loffset)
hold off

end