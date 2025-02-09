%% SET INPUT AND OUTPUT PATHS %%

% Path containing all of the functions used for statistical analysis
functionpath = '.../DST_causal_impact_f/MATLAB Analysis';
% Folder containing the processed data used as input for causal impact
prefolder = '';
% Folder containing the output of causal impact analysis
causalfolder = '';

addpath(functionpath)

% Output folders
jidout = '.../JID_Output';
sleepout = '.../Sleep_Output';


%% SET FUNCTION PARAMETERS %%

% Set within how many days following DST there has to be an effect in order to count as significant
onsett = 5;

% Set significance criteria for JID pooling
fdr = true;         % FDR correction across the JID
neighbour = 5;      % # of significant pixels in neighbourhood needed
ncon = 1;           % Minimum number of controls available for the DST event
nsource = 20;       % Number of non-zero values in pre-causal impact input time series

% Settings for JID probability plots
min_n = 10; 
probplots = false;

% Global plotting options for sleep and JID data
jplots = false;
splots = false;

% Determines whether to generate central tendencty instead of individual plots in video function
mplots = true; 
ct = 'median';


%% SLEEP ANALYSIS %%

% Load and re-shape the raw causual imapct outputs
[sleepcausal] = get_sleep_causal_results(causalfolder,splots,splots);

% Extract parameters for sleep data
[sleepparams] = get_sleep_parameters(sleepcausal,onsett,splots);

% Pool results from all DST events
pool_sleep_param(sleepparams,sleepcausal,sleepout);


%% JID ANALYSIS  %%

% Compile JID results
get_jid_causal_results(causalfolder,jidout,jplots);

% Extract parameters
get_jid_parameters(jidout,onsett,jplots);

% Pool all participant data, threshold and reshape
pool_jid_pw(jidout,fdr,neighbour,nsource,ncon)

% Determine which individuals are sensitive or insensitie to DST
assign_dst_sensitivity(jidout);

% Get probability matrices showing the chance of sig. effect across JID
get_prob_matrices(jidout,min_n,jplots);

% Reshape pooled JIDS for LIMO
pool_limo_jids(jidout,prefolder);

% Get additional parameters for LIMO JIDs
pool_limo_parameters(jidout);


%% OPTIONAL DATA VISUALIZATION %%

% Generate video plots of point-wise impact for days following DST
generate_jid_videos(jidout,plot_out,mplots)
