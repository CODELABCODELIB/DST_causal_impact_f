function[dstidx, conidx, dstseason, dstdate] = getdstinfo(dailyseries,controls,idxfix)
% Takes a cell array with one cell per participant containing dates of daily 
% smartphone recordings and outputs a cell array containig the sample
% indices of each DST transition point, the dates of the transition points,
% a binary indicating if transitions are in spring (1) or fall (0), as well
% as indices of time points from surrounding months to be used as controls
% (number of controls = length of contorls vector). 
%
% Usage:
%
% [dstidx, conidx, dstseason, dstdate] = getdstinfo(dailyseries,controls,idxfix)
%
% Input: 
%
% dailyseries = a vertical cell array containing a time series 
%   of daily datetime corresponding to each daily sample of either sleep
%   or JID data
%
% controls = a vector containing intiger values with length = number of 
%   controls to extract for each identified DST point. Each value in the vector determines how
%   many calendar months (rounded to nearest sunday) a control will be from DST.
%   Negative values will subtract calendar months while positive values
%   will add them.
%
% idxfix = optional integer used to adjust the idx of all identified DST
%   transiton points (for example, if sleep daily date values are attributed to
%   night instead of morning, then use -1 to be able to study the impact
%   of the sunday of the DST transition)
%
%
% Output: 
%
% All output variables are cell arrays with length = number of
% participants.
%
% dstidx = each cell contains the indices (in terms of recording days) 
%   at which DST transitions took place.
%
% conidx = each cell contains the indices of days surrounding DST points to be used as
%   controls, with rows = number of identified DST point and columns =
%   number of controls.
%
% dstseason = For each detected dst transition index, shows whether the transition
%   point took place in March (1) or October (0)
%
% dstdate = For each DST transition, gives a datetime variable showing the
%   exact date of the DST transition point.
%
%
% Matija Čuljak, 2024

% Loop through all participants
for i = 1:length(dailyseries)

    tmp_dates = dailyseries{i};
    
    if ~isempty(tmp_dates)
    % Get DST info
    tmp_dstID = isdst(tmp_dates); % mark which samples are in summer or winter time
    tmp_dstmarks = abs(diff(tmp_dstID)); % locate dst transition points
    tmp_dstindex = find(tmp_dstmarks==1)+idxfix; % extract the indices of the transition points
    tmp_dstindex(tmp_dstindex==0) = []; 
    % Optional idx fix used to adjust idx for sleep data 
    tmp_dstdate = tmp_dates(tmp_dstindex); % store the exact date of the transition points
    
    tmp_dstseason = [];
    tmp_conindex = [];
    
    % Loop through all identified DST points to obtain season and controls
    for n = 1:length(tmp_dstindex)
        % Mark whether DST transiton is onset or offset
        if month(tmp_dstdate(n)) == 3
            tmp_dstseason(n) = 1; % March DST shift = 1
        else
            tmp_dstseason(n) = 0; % October DST shift = 0
        end
        
        % Now  loop through controls (if any)
        if length(controls) >= 1

            for j = 1:length(controls)

                % Subtract or add calendar month from DST point per control
                if controls(j) < 0
                    tmp_condate = tmp_dstdate(n) - calmonths(abs(controls(j)));
                elseif controls(j) > 0
                    tmp_condate = tmp_dstdate(n) + calmonths(abs(controls(j)));
                end

                % If the day of the week is not sunday, shift date to nearest
                if weekday(tmp_condate) ~= 1
                    tmp_condate = dateshift(tmp_condate,'dayofweek','Sunday','nearest');
                end

                % Find index of control date and store
                tmp_conidx = find(floor(datenum(tmp_dates)) == floor(datenum(tmp_condate)));
                
                % If control idx is out of time series bounds, set as NaN
                if isempty(tmp_conidx) 
                    tmp_conidx = nan;
                end
                tmp_conindex{n,j} = tmp_conidx;
            end
        end

    end

    % Store data for all participants
    dstidx{:,i} = tmp_dstindex;
    conidx{:,i} = tmp_conindex;
    dstseason{:,i} = tmp_dstseason;
    dstdate{:,i} = tmp_dstdate;
    else
        continue
    end

end

clear tmp* i j n

end
