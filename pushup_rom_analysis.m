
%% BMEG 230 Lab 6

clear; clc; close all;

folder = fileparts(mfilename('fullpath'));
if isempty(folder), folder = pwd; end

file = fullfile(folder,'data','Lab 6 Data.xlsx');
if ~exist(fullfile(folder,'results'),'dir'), mkdir(fullfile(folder,'results')); end
if ~exist(fullfile(folder,'figures'),'dir'), mkdir(fullfile(folder,'figures')); end
C = readcell(file,'Sheet',1,'Range','A7:AI3000');
D = nan(size(C));

for k = 1:numel(C)
    if isnumeric(C{k}) && isscalar(C{k})
        D(k) = C{k};
    elseif ischar(C{k}) || (isstring(C{k}) && isscalar(C{k}))
        D(k) = str2double(C{k});
    end
end

names = {'Fast','Medium','Slow'};
target = [1 2 4];

% start and end times selected from the plots
startTime = [4.95 18.95 31.00;
             2.50 18.50 34.84;
             10.80 27.18 43.20];

endTime = [6.08 20.23 32.35;
           4.80 20.55 36.60;
           15.10 31.18 47.12];

% store trial results
R = nan(9,6);
condition = repelem(string(names(:)),3);
trial = repmat((1:3)',3,1);

blue = [0.13 0.40 0.67];
orange = [0.70 0.35 0.02];

figTrace = figure('Color','w','Position',[100 100 950 750]);
tl = tiledlayout(figTrace,3,1,'TileSpacing','compact');

for j = 1:3

    % extract marker data
    marker = cell(1,3);

    for m = 1:3
        cols = (j-1)*12+(m-1)*4+(1:3);
        B = D(:,cols);
        B = B(all(isfinite(B),2),:);
        [~,ia] = unique(B(:,1),'stable');
        marker{m} = B(ia,:);
    end

    % match marker timestamps
    t = marker{2}(:,1);
    first = max(cellfun(@(b)b(1,1),marker));
    last = min(cellfun(@(b)b(end,1),marker));
    t = t(t>=first & t<=last);

    shoulder = interp1(marker{1}(:,1),marker{1}(:,2:3),t,'linear');
    elbow = interp1(marker{2}(:,1),marker{2}(:,2:3),t,'linear');
    wrist = interp1(marker{3}(:,1),marker{3}(:,2:3),t,'linear');

    % elbow angles
    u = shoulder-elbow;
    v = wrist-elbow;

    thetaRaw = atan2d(abs(u(:,1).*v(:,2)-u(:,2).*v(:,1)),sum(u.*v,2));

    % identify push-up phases, calculate ROM and plot results
    theta = movmedian(thetaRaw,5); % reduce tracking noise

    ax = nexttile(tl);
    hold(ax,'on');

    plot(ax,t,theta,'Color',[.25 .25 .25]); % elbow angle against time

    for k = 1:3

        [~,a] = min(abs(t-startTime(j,k)));
        [~,c] = min(abs(t-endTime(j,k)));

        [~,offset] = min(theta(a:c));
        b = a+offset-1; % maximum elbow flexion = bottom of push-up

        assert(a<b && b<c,'Invalid phase boundaries.');

        ecc = theta(a:b);
        con = theta(b:c);

        romE = max(ecc)-min(ecc);
        romC = max(con)-min(con);

        R((j-1)*3+k,:) = [t(a) t(b) t(c) romE romC t(c)-t(a)];

        plot(ax,t(a:b),ecc,'Color',blue,'LineWidth',2);
        plot(ax,t(b:c),con,'Color',orange,'LineWidth',2);
        scatter(ax,t([a b c]),theta([a b c]),16,'k','filled');

    end

    title(ax,sprintf('%s (%g s/rep)',names{j},target(j)));
    xlabel(ax,'Time (s)');
    ylabel(ax,'Elbow angle (deg)');
    ylim(ax,[65 185]);
    grid(ax,'on');

end

% individual trial results
T = array2table(R,'VariableNames', ...
    {'Start_s','Bottom_s','End_s','ROM_E_deg','ROM_C_deg','Duration_s'});

T = addvars(T,condition,trial,'Before',1);
disp(T);

% means and standard deviations
M = zeros(3,3);
SD = zeros(3,3);

for j = 1:3
    X = R((j-1)*3+(1:3),4:6);
    M(j,:) = mean(X,1);
    SD(j,:) = std(X,0,1);
end

% summary results
S = table(string(names(:)), ...
    M(:,1),SD(:,1), ...
    M(:,2),SD(:,2), ...
    M(:,3),SD(:,3), ...
    'VariableNames',{'Condition', ...
    'ROM_E_mean','ROM_E_SD', ...
    'ROM_C_mean','ROM_C_SD', ...
    'Duration_mean','Duration_SD'});

disp(S);

writetable(T,fullfile(folder,'results','Lab6_trial_results.csv'));
writetable(S,fullfile(folder,'results','Lab6_summary_results.csv'));

% plot ROM
fig = figure('Color','w','Position',[100 100 650 450]);
ax = axes(fig);
hold(ax,'on');

bars = bar(ax,M(:,1:2),'grouped');

bars(1).FaceColor = blue;
bars(2).FaceColor = orange;

% standard deviations and individual trials
for phase = 1:2

    xp = bars(phase).XEndPoints;

    errorbar(ax,xp,M(:,phase),SD(:,phase), ...
        'k','LineStyle','none','CapSize',6);

    for j = 1:3
        scatter(ax,xp(j)+[-.045 0 .045], ...
            R((j-1)*3+(1:3),phase+3)', ...
            12,'k','filled','HandleVisibility','off');
    end

end

xticks(ax,1:3);
xticklabels(ax,{'Fast (1 s)','Medium (2 s)','Slow (4 s)'});

xlabel(ax,'Push-up tempo');
ylabel(ax,'Elbow ROM (deg)');

ylim(ax,[0 110]);

grid(ax,'on');
box(ax,'off');

legend(ax,bars,{'Eccentric','Concentric'},'Location','northwest');

% export figures
exportgraphics(fig,fullfile(folder,'figures','Lab6_ROM_MATLAB.png'),'Resolution',300);
exportgraphics(figTrace,fullfile(folder,'figures','Lab6_angle_time_MATLAB.png'),'Resolution',300);
