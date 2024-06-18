function [sleepparams] = getsleepparameters(sleepcausal,onsett,paramplot)
% Takes a cell array contining structs with outputs of causal impact analysis
% and uses point-wise effect in the time series outputs to obtain four 
% parameters measuring the onset, offset and effect of DST on sleep data. 
%
% Usage:
%
% getsleepparameters(sleepcausal,onsett,paramplot)
%
% Input:
%
% sleepcausal = a cell array contining structs with output from causal impact
%   analysis of sleep data.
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
% sleepparams = For each participant, outputs a struct with the following fields:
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

% Iterate through all participants
for i = 1:length(sleepcausal)
    
    tmp_params = [];
    tmp_par = sleepcausal{i}.SeriesOutput;

    for j = 1:length(tmp_par)

        tmp_dst = tmp_par{j};
        tmp_dst = [tmp_dst(:,9) tmp_dst(:,10) tmp_dst(:,11)];
        tmp_params{j} = getparameters(tmp_dst,onsett,paramplot);

    end

    sleepparams{i} = tmp_params;

end

% Optional summary plots of all parameters


end

