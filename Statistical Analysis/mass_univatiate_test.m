function mass_univatiate_test(jidpath,ct,fdr,neighbour,jplot)
% Takes a sourcefolder containing .mat files with pooled point-wise
% DST impact JID data and uses the number of significant DST events per season for each
% individual in order to sort individuals in to DST sensitivity groups.
%
% Usage:
%
% mass_univatiate_test(sourcefolder,fdr,neighbor)
%
% Input:
% 
% sourcefolder = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% Output:
%
% Saves a file in the same directory as the sourcefolder containing 
%
% Matija Čuljak, 2024

% Load pooled point-wise JIDs
load([jidpath,'/JID_Pooled_Pointwise.mat'],'pooled_jids_spring','pooled_jids_autumn')

p_jid = zeros(2500,1);

% Iterate through spring and autumn events
for s = 1:2

    if s == 1; ssn = pooled_jids_spring; else; ssn = pooled_jids_autumn; end

    % Obtain central tendency matrix and rehsape
    if strcmpi(ct,"median")
        m_jid = reshape(squeeze(median(ssn,1,"omitnan")),[],2500);
    else
        m_jid = reshape(squeeze(mean(ssn,1,"omitnan")),[],2500);
    end

    % Run one-sample t-test across JID and store p-values
    for i = 1:2500

        [~,p_jid(i),~,~] = ttest(m_jid(:,i));

    end

    % FDR correction
    if fdr; p_jid = fdr_BH(p_jid,0.05)'; end % FDR correction

    % Reshape back to 50x50 matrix
    p_jid = reshape(p_jid,50,50);

    % Neighbourhood filter
    if neighbour > 0
        mask_p = p_jid;                             % Create mask
        mask_p(mask_p >= 0.05 | isnan(mask_p)) = 0; % where non-sig. and nan = 0
        mask_p(mask_p ~= 0) = 1;                    % and sig. values = 1
        K = [1 1 1; 1 0 1; 1 1 1];                  % set convolution kernel as 3x3 window
        n_neighbour = conv2(mask_p,K,'same');       % sum up neighborhood for each pixel

        % Filter out pixels that are below threhsold
        p_jid(n_neighbour < neighbour) = NaN;
    end


    if s == 1; spring_results = (p_jid < 0.05); else; autumn_results = (p_jid < 0.05); end

end

% Save results matrices
save([jidpath,'/Mass_Univariate_Results.mat'],'spring_results','autumn_results')



%% Optional Plotting %%
if jplot
    tiledlayout(1,2);
    for j = 1:2

        
        nexttile

        % Plot the significance mask for each season

        if j == 1; Y = double(spring_results); else; Y = double(autumn_results); end
        hplot = heatmap(Y,'Colormap',gray);
        hplot.GridVisible = "off";

        % Change ticks
        XLabels = 1:50;

        % Convert each number in the array into a string
        CustomXLabels = string(XLabels);

        % Replace all but the fifth elements by spaces
        CustomXLabels(10) = '0.1';
        CustomXLabels(20) = '1';
        CustomXLabels(30) = '4';
        CustomXLabels(40) = '20';
        CustomXLabels(50) = ' ';
        CustomXLabels(mod(XLabels,10) ~= 0) = " ";
        hplot.XDisplayLabels = CustomXLabels;
        hplot.YDisplayLabels = CustomXLabels;
        hplot.YDisplayData=flip(hplot.YDisplayData);

        % Change axis labels
        hplot.XLabel = 'ITI(k)[s]';
        hplot.YLabel = 'ITI(k+1)[s]';
        hplot.FontSize = 16;

    end

end

end