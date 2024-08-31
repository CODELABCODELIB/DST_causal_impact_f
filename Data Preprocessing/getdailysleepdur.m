function [dx, ddayutc]= getdailysleepdur(x, d);
% convert an output from tappigraphy sleep into a timeseries where there is
% a value each day, a duration of d hours is used as a buffer so that a
% sleep onset may occur within +/- d hours. 
% x contains sleep ONSET (1 x data points) and OFFSET (1 x data points)  as two seperate variables in UTC
% milliseconds 
% Usage
% [dx ddayutc]= getdailysleepdur(x, d);
% x as indicated above, d, duration hours. note, sleep d > 14 hours is set
% to NaN
% the corresponding onset times in UTC
% Arko Ghosh, Leiden University, 2024
%edit to use circulat stats for typical sleep time. 

%% What is the typical sleep onset time in terms hour of sleep?

%
%onsets_hour = nanmedian(hour(datetime(x.Sleep_UTC./1000, 'ConvertFrom', 'posixtime')));

shours = hour(datetime(x.Sleep_UTC./1000, 'ConvertFrom', 'posixtime')); 
alpha = (shours*((2*pi)./24));
if circ_median(alpha', 1)<0
    onsets_hour = 24+ [circ_median(alpha', 1) * (24/(2*pi))];
else
    onsets_hour = [circ_median(alpha', 1) * (24/(2*pi))];
end

display(['onsethour is ' num2str(onsets_hour)]);

%% now go through each day and extablish sleep duration 
ndays = (x.Wake_UTC(end) - x.Sleep_UTC(1))./(1000*60*60*24);
first_min = (([floor(min(x.Sleep_UTC)./(1000*60*60*24))]*(1000*60*60*24)) + onsets_hour*(1000*60*60)) -  (d*60*60*1000); % convert to UTC day in ms and then add hours 

for i = 1:floor(ndays)
tmp_start = first_min + ((i-1)* (1000*60*60*24)); 
%tmp_end = tmp_start + ((1000*60*60*24)) + (d*60*60*1000);
tmp_end = tmp_start + (2*d*60*60*1000); % achieve a range of -/+ d hours 

% Is there an onset time? surrounding the typical sleep?   

idx = and(x.Sleep_UTC > tmp_start , x.Sleep_UTC <tmp_end);

if sum(idx)>0
    idxl = find(idx == 1);
    dx(i) = (x.Wake_UTC(idxl(1)) - x.Sleep_UTC(idxl(1)))./(1000*60*60);
    if dx(i) > 14
        dx(i) = NaN; 
    end
    ddayutc(i) = tmp_start; 
else
    dx(i) = NaN;
    ddayutc(i) = tmp_start;
end



end

