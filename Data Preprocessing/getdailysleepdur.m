function dx = getdailysleepdur(x, d);
% convert an output from tappigraphy sleep into a timeseries where there is
% a value each day, a duration of d hours is used as a buffer so that a
% sleep onset may occur within +/- d hours. 
% x contains sleep ONSET (1 x data points) and OFFSET (1 x data points)  as two seperate variables in UTC
% milliseconds 
% Usage
% dx = getdailysleepdur(x, d);
% x as indicated above, d, duration hours. 
% Arko Ghosh, Leiden University, 2024

%% What is the typical sleep onset time in terms of difference?
diffonset = median((diff(x.Sleep_UTC))./(1000*60*60), "omitmissing");

onsets_hour = median(hour(datetime(x.Sleep_UTC./1000, 'ConvertFrom', 'posixtime')), "omitmissing");

%% now go through each day and extablish sleep duration 
ndays = (x.Wake_UTC(end) - x.Sleep_UTC(1))./(1000*60*60*24);
first_min = (([floor(min(x.Sleep_UTC)./(1000*60*60*24))]*(1000*60*60*24)) + ...
    onsets_hour*(1000*60*60)) -  (d*60*60*1000); % convert to UTC day in ms and then add hours 

for i = 1:floor(ndays)
tmp_start = first_min + ((i-1)* (1000*60*60*24)); 
tmp_end = tmp_start + ((1000*60*60*24)) + (d*60*60*1000);

% Is there an onset time?  
idx = and(x.Sleep_UTC > tmp_start , x.Sleep_UTC <tmp_end);


if sum(idx)>0
    idxl = find(idx == 1);
    dx(i) = (x.Wake_UTC(idxl(1)) - x.Sleep_UTC(idxl(1)))./(1000*60*60);

else
    dx(i) = NaN;

end



end

