function pool_jid_pw(sourcefolder,fdr,neighbour,nsource,ncon)
% Takes structs containing the point-wise impact results of causal impact analysis
% as well as the number of contols used for each DST event and pools the point-wise impact
% results. Additionally thresholds the data based on significance with optional FDR correction 
% as well as an n neighbouring pixels threshold. Finally, re-shapes the JIDs in to a 4-D matrix 
% with data from all participants.
%
% Usage:
%
% pool_jid_pw(jidcausal,fdr,neighbour,ncon)
%
% Input:
%
% sourcefolder = path of folder where the compiled causal impact
%   JID results are stored.
%
% fdr = a boolean which determines whether JID pixels will be thresholded
%   using FDR-corrected p-values (true) or raw p-values (false)
%
% neighbour = an integer value which is used to determine how many
%   neighbouring significant pixels are needed for a pixel to pass
%   thresholding. For example, 0 = no neighbouring pixels required (all significant pixels
%   used), 8 = the maximum number of possible surrounding pixels (3x3
%   window in 2d space)
%
%   Note: setting neighbour value higher than 3 will exclude all corner pixels,
%   and higher than 5 will exclude all other edge pixels.
%
% nsource = an integer value which determines how many non-zero values
%   there has to be in the original input series for a pixel
%   in order to include that pixel in the significance mask.
%
% ncon = an integer determening the minimum number of controls required
%   for each DST event to be included in pooled output
%
% Dependencies:
% - Requires the Multiple Testing Toolbox for FDR correction
% 
%
% Matija Čuljak, 2024

% Initialization
pix_pw = zeros(2500,16);
sc = 0;
ac = 0;
sc_pw = 0;
ac_pw = 0;
filter_idx_autumn = [];
filter_idx_spring = [];
rep_dat = [];

% Load JID data and extracted parameters
load([sourcefolder '/JID_parameters.mat'],'Onset','Offset','NegativeChange','PositiveChange')
load([sourcefolder '/JID_causal_shaped.mat'],'SummaryStatsAverage','NControls','SeriesOutput','SeriesSource','FileNames')

% Iterate through all DST events
for i = 1:length(SeriesOutput)
    
    % DST events tallying
    n_sig_spring = 0;
    n_sig_autumn = 0;
    n_autumn = 0;
    n_spring = 0;

    for j = 1:length(SeriesOutput{i})

        dst_ser = SeriesOutput{i}{j}{1};
        dst_sum = SummaryStatsAverage{i}{j}{15};
        dst_pos = PositiveChange{i}{j};
        dst_neg = NegativeChange{i}{j};
        dst_on = Onset{i}{j};
        dst_off = Offset{i}{j};
        dst_con = NControls{i}(j);
        dst_source = SeriesSource{i}{j}{1};

        if ~all(dst_sum(:)==dst_sum(end))

            % Iterate through JID pixels
            for k = 1:2500

                pix_pw(k,:) = dst_ser{k}(16:end); % only keep data points after DST (idx 16 onward)

                if ~isempty(dst_on) & nnz(dst_source{k}) > nsource
                    pix_p(k,:) = dst_sum(k); % get p-value of pixel IF onset within threhsold days found
                else
                    pix_p(k,:) = NaN;
                end

            end

            % Create filtering mask
            if fdr == true ; pix_p = fdr_BH(pix_p,0.05)'; end % FDR correction

            % Neighbourhood search
            mat_p = reshape(pix_p,50,50);               % Get 50x50 mat of p-values
            mask_p = mat_p;                             % Create mask
            mask_p(mask_p >= 0.05 | isnan(mask_p)) = 0; % where non-sig. and nan = 0
            mask_p(mask_p ~= 0) = 1;                    % and sig. values = 1
            K = [1 1 1; 1 0 1; 1 1 1];                  % set convolution kernel as 3x3 window
            n_neighbour = conv2(mask_p,K,'same');       % sum up neighborhood for each pixel

            % Get logi matrix with only pixels that pass all filtering criteria
            mat_thresh = ~(mat_p < 0.05 & n_neighbour >= neighbour) | isnan(mat_p);

            % Get significance masks for probability matrices
            mat_effect = double(~mat_thresh);
            mat_effect(isnan(mat_p)) = NaN;
            % Pos. effect
            mat_pos_effect =  double(~mat_thresh  & dst_pos + dst_neg > 0);
            mat_pos_effect(isnan(mat_p)) = NaN;
            % Neg. effect
            mat_neg_effect =  double(~mat_thresh  & dst_pos + dst_neg < 0);
            mat_neg_effect(isnan(mat_p)) = NaN;
            % Onset of significant effect
            mat_effect_onset = dst_on;
            mat_effect_onset(mat_thresh) = 0;
            mat_effect_onset(isnan(mat_p)) = NaN;
            % Offset of significant effect
            mat_effect_offset = dst_off;
            mat_effect_offset(mat_thresh) = 0;
            mat_effect_offset(isnan(mat_p)) = NaN;
            % Onset of positive effect
            mat_pos_onset = dst_on;
            mat_pos_onset(mat_thresh & dst_pos + dst_neg < 0) = 0;
            mat_pos_onset(isnan(mat_p)) = NaN;
            % Onset of negative effect
            mat_neg_onset = dst_on;
            mat_neg_onset(mat_thresh & dst_pos + dst_neg > 0) = 0;
            mat_neg_onset(isnan(mat_p)) = NaN;

            mat_pw = reshape(pix_pw',16,50,50); % reshape pw back to matrix

            if dst_con >= ncon
                % Check whether current DST event is spring or autumn
                if strcmp('Autumn',FileNames{i}(15:20))

                    ac = ac + 1;
                    jid_autumn_effect{ac} = mat_effect;
                    jid_autumn_pos{ac} = mat_pos_effect;
                    jid_autumn_neg{ac} = mat_neg_effect;
                    jid_autumn_onset{ac} = mat_effect_onset;
                    jid_autumn_offset{ac} = mat_effect_offset;
                    jid_autumn_pos_onset{ac} = mat_pos_onset;
                    jid_autumn_neg_onset{ac} = mat_neg_onset;

                    % If more than one pixel passed filtering, store pw
                    % for all pixels
                    if sum(mat_effect,'all','omitnan') >= 1
                        
                        ac_pw = ac_pw + 1;
                        pooled_jids_autumn(ac_pw, :, :, :) = mat_pw;
                        original_idx_autumn(ac_pw,:) = [i j]; % store original sub idx
                        ncon_autumn(ac_pw) = dst_con;

                        % Tally number of sig. events per individual
                        n_sig_autumn = n_sig_autumn + 1;

                    else
                        filter_idx_autumn = [filter_idx_autumn ac];
                    end

                    n_autumn = n_autumn + 1;

                    original_idx_effect_autumn{ac} = [i j];

                else

                    sc = sc + 1;
                    jid_spring_effect{sc} = mat_effect;
                    jid_spring_pos{sc} = mat_pos_effect;
                    jid_spring_neg{sc} = mat_neg_effect;
                    jid_spring_onset{sc} = mat_effect_onset;
                    jid_spring_offset{sc} = mat_effect_offset;
                    jid_spring_pos_onset{sc} = mat_pos_onset;
                    jid_spring_neg_onset{sc} = mat_neg_onset;

                    if sum(mat_effect,'all','omitnan')
                        sc_pw = sc_pw + 1;
                        pooled_jids_spring(sc_pw, :, :, :) = mat_pw;
                        original_idx_spring(sc_pw,:) = [i j];
                        ncon_spring(sc_pw) = dst_con;

                        n_sig_spring = n_sig_spring + 1;

                    else
                        filter_idx_spring = [filter_idx_spring sc];
                    end

                    n_spring = n_spring + 1;

                    original_idx_effect_spring{sc} = [i j];

                end

            end

        else
            rep_dat = [rep_dat {i,j}];
        end

    end

    % Store number of significant spring and autumn events per individual
    dst_sens_count(i,:) = [n_sig_spring n_spring n_sig_autumn n_autumn];

end



% Store files
save([sourcefolder,'/JID_Pooled_Pointwise.mat'],'pooled_jids_autumn','pooled_jids_spring','original_idx_spring','original_idx_autumn','filter_idx_spring','filter_idx_autumn','ncon_spring','ncon_autumn')

save([sourcefolder,'/JID_Pooled_Effect.mat'],'jid_autumn_effect','jid_autumn_pos', ...
    'jid_autumn_neg','jid_autumn_onset','jid_autumn_offset','jid_autumn_pos_onset', ...
    'jid_autumn_neg_onset','jid_spring_effect','jid_spring_pos', ...
    'jid_spring_neg','jid_spring_onset','jid_spring_offset','jid_spring_pos_onset','jid_spring_neg_onset')

save([sourcefolder,'/Error_Rep_JID_IDX.mat'],'rep_dat')

save([sourcefolder,'/DST_Sensitivity.mat'],'dst_sens_count')

end