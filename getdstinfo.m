function[dstinfo] = getdstinfo(dailyseries,ncontrol)
% Takes a cell array with one cell per participant containing dates of daily 
% smartphone recordings and outputs a cell array containig the sample
% indices of each DST transition point, the dates of the transition points,
% a binary indicating if transitions are in spring (1) or fall (0), as well
% as indices of time points (number of controls = ncontrol)
% to be used as controls (1 month prior to DST).
%
% Usage:
%
% [dstinfo] = getdstinfo(dailyseries,ncontrol)
%
% Input: 
%
% dailyseries* = a vertical cell array containing a time series 
%               of daily datetime corresponding to each daily sample
%
% ncontrol = number of control indices to be extracted from the time series
%
% Output: 
%
% dstinfo = a cell array with length = number of participants containing the
% following columns:
%
% dstinfoindex = the indices (in terms of recording days) at which
%                DST transitions took place.
%
% dstinfoseason = For each detected dst index, shows whether the transition
%                 point is in March (1) or October (0)
%
% dstinfodate = For each DST transition, gives a datetime variable showing the
%               exact date and time of the dst transitions
%
% dstconidx = the indices of days prior to DST points to be used as
%             controls 
%
% Matija Čuljak, 2024

% Input = dateseries
for i = 1:length(dailyseries)

    % Convert to datetime with correct region 
    tmp_dates = dailyseries{i};
    
    % Get DST info
    tmp_dstID = isdst(tmp_dates); % mark which samples are in summer or winter time
    tmp_dstmarks = abs(diff(tmp_dstID)); % locate dst transition points
    tmp_dstindex = find(tmp_dstmarks==1); % extract the indices of the transition points
    tmp_dstdate = tmp_dates(tmp_dstindex); % store the exact date of the transition points
    
    tmp_dstseason = [];
    tmp_conindex = [];
    
    for n = 1:length(tmp_dstindex)
        % Mark whether DST transiton is onset or offset
        if month(tmp_dstdate(n)) == 3
            tmp_dstseason(n) = 1; % March DST shift = 1
        else
            tmp_dstseason(n) = 0; % October DST shift = 0
        end
        
        % Now get the control series index points
        if ncontrol >= 1
            for j = 1:ncontrol
                % Subtract calendar month from DST point per control
                tmp_condate = tmp_dstdate(n) - calmonths(j);
                % If the day of the week is not sunday, shift date to nearest
                if weekday(tmp_condate) ~= 1
                    tmp_condate = dateshift(tmp_condate,'dayofweek','Sunday','nearest');
                end
                % Find index of control date and store
                tmp_conidx = find(tmp_dates == tmp_condate);
                tmp_conindex{n,j} = tmp_conidx;
            end
        end
    end

    dstinfo{i,1} = tmp_dstindex;
    dstinfo{i,2} = tmp_dstdate;
    dstinfo{i,3} = tmp_dstseason;
    dstinfo{i,4} = tmp_conindex;

end

clear tmp* i n

end
