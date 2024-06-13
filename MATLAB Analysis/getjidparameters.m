function [jidparams] = getjidparameters(jidcausal,onsett,paramplot);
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

% Loop through all parctipants
for i = 1:length(jidcausal)

    tmp_ondst = []; tmp_ofdst = []; tmp_podst = []; tmp_nedst = [];
    tmp_par = jidcausal{i}.SeriesOutput;

    % Loop through all identified DST points
    for j = 1:length(tmp_par)
        notempty = false;
        tmp_dst = tmp_par{j};
        % Loop throug all JID pixels
        for k = 1:numel(tmp_dst{1})
            % Get pointwise effect and CI series
            tmp_pwdst = [tmp_dst{9}{k} tmp_dst{10}{k} tmp_dst{11}{k}];
            % Get parameters
            tmp_parameters = getparameters(tmp_pwdst,onsett,paramplot);
            % If not empty, store
            if ~isempty(tmp_parameters)

                tmp_onjid(k) = tmp_parameters.Onset;
                tmp_ofjid(k) = tmp_parameters.Offset;
                tmp_pojid(k) = tmp_parameters.PositiveChange;
                tmp_nejid(k) = tmp_parameters.NegativeChange;
                notempty = true;
            end
        end
        
        if notempty
        tmp_ondst{j} = reshape(tmp_onjid,50,50);
        tmp_ofdst{j} = reshape(tmp_ofjid,50,50);
        tmp_podst{j} = reshape(tmp_pojid,50,50);
        tmp_nedst{j} = reshape(tmp_nejid,50,50);
        end
        
    end

    jidparams{i}.Onset = tmp_ondst;
    jidparams{i}.Offset = tmp_ofdst;
    jidparams{i}.PositiveChange = tmp_podst;
    jidparams{i}.NegativeChange = tmp_nedst;

end


end