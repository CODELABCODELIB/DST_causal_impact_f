function generate_jid_videos(jidpath,outpath,mplot)
% Takes a sourcefolder containing .mat files with pooled point-wise
% DST impact JID data and corresponding pixel significance masks and outputs 
% video files in given destination folder showing the pointwise JID plots
% for each post-DST daily sample. Also optionally plots only the median
% point-wise impact across all DST events for all post-dst daily samples.
%
% Usage:
%
% generate_jid_videos(jidpath,outpath,mplot)
%
% Input:
% 
% jidpath = a folder path (string) where .mat files with pooled
%   JID data are stored
%
% outpath = a folder path (string) where video files will be
%   exported
%
% mplot = logical which determines whether to generate videos of central tendency
%   for spring and autumn (true) or individual videos for each DST event
%   (false)
%   
%
% Output:
%
% Creates a "Videos" folder in the choesen output directory containing 
% sub-folders for videos of spring and autumn DST transition data.
%
% Matija Čuljak, 2024

load([jidpath,'/JID_Pooled_Pointwise.mat'],'pooled_jids_spring','pooled_jids_autumn','filter_idx_spring','filter_idx_autumn');
load([jidpath,'/JID_Pooled_Effect.mat'],'jid_spring_effect','jid_autumn_effect');

% Create output folders
outpath = [outpath '/Videos'];
mkdir(outpath);
mkdir([outpath, '/Spring'])
mkdir([outpath, '/Autumn'])

if mplot == true; n_tiles = 1; else; n_tiles = 2; end
tiledlayout(1,n_tiles)
nexttile(1)

% Plot first DST event to set up figure properties
Y = jid_spring_effect{1};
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

% Iterature through all DST events and generate video

for s = 1:2
    
    % Loop through spring and autumn datasets
    if s == 1 
        ssn = pooled_jids_spring; 
        mask = jid_spring_effect;
        mask(filter_idx_spring) = []; % Remove events that were filtered for pw
        season = 'Spring';
    else
        ssn = pooled_jids_autumn;
        mask = jid_autumn_effect;
        mask(filter_idx_autumn) = [];
        season = 'Autumn';
    end
    
    
    
    % If median plot true, get global median from all DST events in season
    if mplot == true
        dst = squeeze(median(ssn,1,"omitnan"));
        n = 1;
    else
        n = size(ssn,1);
    end

    
    % Iterate through all DST events
    for i = 1:n
        
        if mplot == false; dst = squeeze(ssn(i,:,:,:)); end

        % Initialize video writer
        if mplot == true; vtitle = '_median_'; else; vtitle = ['_par_',num2str(i)]; end
        writerObj = VideoWriter([outpath,'/',season,'/pointwise_',season,vtitle,'.avi']);
        writerObj.FrameRate = 1;
        open(writerObj);

        % Get global minumum and maximum for heatmap color limits
        cmax = max(dst,[],"all",'omitmissing');
        cmin = min(dst,[],"all",'omitmissing');
        
        % Iterate through all post-DST daily samples and generate frames
        for j = 1:size(dst,1)

            nexttile(1)
           
            Y = squeeze(dst(j,:,:));

            % Take inital plot and set new input data and limits
            set(hplot,'ColorData',Y);
            set(hplot,'ColorLimits',[cmin cmax])
            sgtitle(['day ', num2str(j)])
            
            if mplot == false
            nexttile(2)

            % Now do the same for the significance mask
            splot = heatmap(mask{i});
            test = get(hplot);
            fields = {'ColorData','SourceTable','XVariable','YVariable','ColorVariable','ColorDisplayData','Parent','Layout'};
            test = rmfield(test,fields);
            set(splot,test);
            set(splot,'ColorLimits',[0 1])
            
            end
            
            set(gcf, 'Position',  [100, 100, 500*n_tiles, 400])
            % Save current plot as frame
            F(j) = getframe(gcf);
            drawnow

        end
        
        % Write stored frames to video
        writeVideo(writerObj,F)
        close(writerObj);

    end

end

end