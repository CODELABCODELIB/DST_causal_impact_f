%% Set up LIMO to perform regression on DST data 

% load data spring / autumn 
load('\\codelabbeta\BETA1T\Matija\JID_Output\LIMO_JID.mat')
agestudynlpath = 'G:\Data_deposit\Studies_w_EEG\agestudynl\psytoolkit';

%% One sample t-test establishing the locations of behavioral change for
%% spring and autumn DST


% Make LIMO template for Spring 
LIMO.dir = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\OneSamplettest\Spring';
mkdir(LIMO.dir); 
LIMO.design.bootstrap = 0; 
LIMO.Analysis = 'one_sample_ttest';
LIMO.Type = 1; 
LIMO.design.method = 'Trimmed Mean';
cd(LIMO.dir); save LIMO LIMO; 
data = limo_jids_spring; %(dim channels, time or freq, subjects)
limo_random_robust(1,data,1,LIMO);


% Make LIMO template for autumn 
LIMO.dir = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\OneSamplettest\autumn';
mkdir(LIMO.dir); 
LIMO.design.bootstrap = 0; 
LIMO.Analysis = 'one_sample_ttest';
LIMO.Type = 1; 
LIMO.design.method = 'Trimmed Mean';
cd(LIMO.dir); save LIMO LIMO; 
data = limo_jids_autumn; %(dim channels, time or freq, subjects)
limo_random_robust(1,data,1,LIMO);

%% Make LIMO template for paired t test
LIMO.dir = 'G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\pairedttest';
mkdir(LIMO.dir); 
LIMO.design.bootstrap = 0; 
LIMO.Analysis = 'paired_ttest';
LIMO.Type = 3; 
LIMO.design.method = 'Trimmed Mean';
LIMO.design.tfce = 0; 
cd(LIMO.dir); save LIMO LIMO; 
nboot = 1000; 

% find matchin subjects
allids = intersect(limo_id_spring,limo_id_autumn);

for d = 1:length(allids)
sidx = find(ismember(limo_id_spring, allids(d)) ==1);
aidx = find(ismember(limo_id_autumn, allids(d)) ==1);
datas(:,:,d) = mean(limo_jids_spring(:,1:3,sidx),2); %limo_jids_spring(:,:,sidx);%mean(limo_jids_spring(:,1:5,sidx),2);
dataa(:,:,d) = mean(limo_jids_autumn(:,1:3,aidx),2); %limo_jids_autumn(:,:,aidx);%mean(limo_jids_autumn(:,:5,aidx),2);
end
limo_random_robust(3,datas,dataa,1,LIMO);


% Boot for paired statistics 
dataall(:,1,1:size(dataa,3)) = dataa;
dataall(:,1,size(dataa,3)+1:size(dataa,3)+size(datas,3)) = datas;
for b = 1:nboot
LIMO.dir = ['G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\pairedttest\boot',num2str(b)];
mkdir(LIMO.dir); 

bidx = shuffle([1:size(dataall,3)]); 
dataallb = dataall(:,:,bidx); 
datasb = dataallb(:,:,1:length(bidx)/2); 
dataab = dataallb(:,:,(length(bidx)/2)+1:end); 

limo_random_robust(3,datasb,dataab,1,LIMO);
display(num2str(b))
end

% Create a mask 
load('G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\pairedttest\paired_samples_ttest_parameter_1.mat')
t =  size(paired_samples,2);% number of time points
for i = 1:t
realvals(:,:,i) =  reshape(paired_samples(:,i,5),50,50);
end

for i = 1:b
load(['G:\Processed_data\Gatherlongitudinal_JID24h_2024_out\CausalImpactROut\pairedttest\boot',num2str(i), '\paired_samples_ttest_parameter_1.mat'])
for ii = 1:t
bootvals(:,:,ii,i) =  reshape(paired_samples(:,ii,5),50,50);
end
end


nM = find_adj_matrix(50, 1); % neighbourhood matrix 
data = limo_jids_spring; %(dim channels, time or freq, subjects)

% Adjust LIMO template 



%% Get age, gender [sleep etc]
Session_info = [agestudynlpath, '\session_info.csv'];

STable = readtable(Session_info, 'Delimiter', ',');
STable = sortrows(STable,"birthyear","ascend");
% Get psytoolkit IDs from STable
for i = 1:size(STable,1)
    Demoinfo.PsyID(i) = generate_id(STable.user_id(i));
    Demoinfo.DoB(i) = STable.birthyear(i);
    Demoinfo.gender(i) = STable.gender(i) ;% 1 female, 2 male, any other number means either not reported or does not identify
    Demoinfo.pIDAll{i} =  STable.participation_id{i};
    Demoinfo.Exp(i) = STable.time_sign_up(i);
end

Demoinfo.gender(Demoinfo.gender>2) = deal(NaN);

for s = 1:size(limo_id_spring,1)

tmp_idx = find(ismember(Demoinfo.pIDAll, limo_id_spring{s,1}) == 1);

if sum(tmp_idx) > 0
Age_signup(s) = years(datetime(Demoinfo.Exp{tmp_idx}(5:end-4),'InputFormat' ,'dd MMM yyyy HH:mm:ss') - datetime(Demoinfo.DoB{tmp_idx}(5:end-4),'InputFormat' ,'dd MMM yyyy HH:mm:ss'));
Gender_signup(s) = Demoinfo.gender(tmp_idx); 
else
Age_signup(s) = NaN; 
Gender_signup(s) = NaN; 
end

end

for s = 1:size(limo_id_autumn,1)

tmp_idx = find(ismember(Demoinfo.pIDAll, limo_id_autumn{s,1}) == 1);

if sum(tmp_idx) > 0
Age_signupa(s) = years(datetime(Demoinfo.Exp{tmp_idx}(5:end-4),'InputFormat' ,'dd MMM yyyy HH:mm:ss') - datetime(Demoinfo.DoB{tmp_idx}(5:end-4),'InputFormat' ,'dd MMM yyyy HH:mm:ss'));
Gender_signupa(s) = Demoinfo.gender(tmp_idx); 
else
Age_signupa(s) = NaN; 
Gender_signupa(s) = NaN; 
end

end

tmp_var_all_spring  = [Age_signup' Gender_signup']; 
tmp_var_all_autm  = [Age_signupa' Gender_signupa']; 


%% setup regression 


for d = 1

for b = 1:2500

tmp_mdl = fitlm(tmp_var_all_spring, squeeze(limo_jids_spring(b,d,:)), 'RobustOpts', 'on');

tmp_t(b) = tmp_mdl.Coefficients.tStat(2);

end

end

for d = 1

for b = 1:2500

tmp_mdl = fitlm(tmp_var_all_autm, squeeze(limo_jids_autumn(b,d,:)), 'RobustOpts', 'on');

tmp_t(b) = tmp_mdl.Coefficients.tStat(2);

end

end


a