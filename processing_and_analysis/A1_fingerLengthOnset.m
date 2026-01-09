%
% Written by Samar Alqatari on 08.31.22
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% loading analysis data

clear all 

load([dataDirPath,dirAnalysis,'matlab_interfaceAnalysis_exp',expt,'_',char(datetime('now','Format','MMddyy')),'.mat'])

%% Load directories (if need be) 

[~, dirCentroid, ~, ~, dirLf,~,dirMATLAB] = getSubDirectories(expt);

%% Plotting "raw" processed/analyzed data 


figure; 
plot(ts, Ros, ts,Ris)
xlabel('ts')
ylabel('Ros')


font_size = 16; 

xlabel('$t$','FontSize', font_size,'Interpreter','latex')
ylabel('$r$','FontSize', font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);


%% Choosing segment of data I want to use 

data_range =  Ros > 0 & Ris > 0; % | Rf < 6; % & Ros < 43; %ts > 19.6 & ts < 45.5;

data_range_string = 'Ros > 0 & Ris > 0'; 


t = ts(data_range); % [s] 
%t = ts(data_range) * 1e3; % [ms] 
fi = frames(data_range); 

lamc = lamcs(data_range);
lamm = lamms(data_range); 
lamerr = lamerrs(data_range); 

Rf = Rfs(data_range); 
Ri = Ris(data_range); 
Ro = Ros(data_range); 

%%

save([dataDirPath,dirMATLAB,expt,'_plottingData.mat'],'data_range', ...
    't','data_range_string','fi','lamc','lamerr',"Rf",'Ri',"Ro")


%% 1- Finger length Rf vs. time 

font_size = 16; 

figure('Position', [123 350 660 384]); 
plot(t,Rf,'-o') % time in ms (division by 1000) vs. Rf = Ro-Ri

xlabel('Time [s]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*max(t))])
%xlim([0,1.1*max(t)])
ylim([0,ceil(1.1*max(Rf))]) % Rf = avg finger length = Ro - Ri 

title(['Experiment ' expt],'FontSize',font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

exportgraphics(gcf,[dataDirPath,dirAnalysis,'exp',expt,'_Rf_vs_time.tif'],'Resolution',200)



%% 2- Ri & Ro vs. time  


figure('Position', [123 350 660 384]); 

%plot(t,Ri,'-o',t,Ro,'-o') % time in ms 
plot(ts,Ris,'-o',ts,Ros,'-o') % time in ms 

xlabel('Time [s]','FontSize', font_size,'Interpreter','latex')
ylabel('Radius $R$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*max(Ro))]) % Rf = avg finger length = Ro - Ri 

xlim([0, 20])
ylim([0, 20])

title(['Experiment ' expt],'FontSize',font_size,'Interpreter','latex')

legend('$R_i$','$R_o$','Interpreter','latex','FontSize', font_size,'location','northwest') 

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'exp',expt,'_Ri&Ro_vs_time_unfiltered.tif'],'Resolution',200)



%% 3- Rf vs. Ro 


figure('Position', [123 150 660 384]); 

%plot(Ro,Rf,'-o')
plot(Ros,Ros-Ris,'-o')


xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*(max(Rf)))]) % Rf = avg finger length = Ro - Ri 

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

title(['Experiment ' expt],'FontSize',font_size,'Interpreter','latex')

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'exp',expt,'_Rf_vs_Ro.tif'],'Resolution',200)



%% 4- Linear fit to Rf vs. Ro to extract Ronset [expts in VF regime]

lin_range = Ro > 28; 


lin_range_string = '$R_o > 28$';


% range I want to use for linear fitting 
Ro_lin = Ro(lin_range); 
Rf_lin = Rf(lin_range); 
f_lin = fi(lin_range); 


[m, S] = polyfit(Ro_lin,Rf_lin,1); % fit Ro vs. Rf to a first-order polynomial
% structure of linear fit will be: y = p(1)*x + p(2)


% Ronset is the intercept 
Ronset = -m(2)/m(1); 

% growth rate GR is the slope, p(1) 
GR = m(1); 

% getting R^2 as a measure of goodness-of-fit
yfit = m(1)*Ro_lin + m(2);
Rsq = 1 - sum((Rf_lin - yfit).^2)/sum((Rf_lin - mean(Rf_lin)).^2);
Ron_err = 0.07*Ronset + Ronset*(1-Rsq);
GR_err = 0.07*GR + GR*(1-Rsq);


% plotting result + fit 

figure('Position', [123 500 800 500]); 

% data Rf vs Ro 
plot(Ro,Rf,'-o','LineWidth',1,'MarkerSize',8)
hold on
%scatter(Ro_lin,Rf_lin,'MarkerSize',8)
scatter(Ro_lin,Rf_lin,'filled', ...
                   'MarkerEdgeColor',[0 0.4470 0.7410],...
                   'MarkerEdgeAlpha',0, ... 
                   'MarkerFaceColor',[0 0.4470 0.7410], ...
                   'MarkerFaceAlpha',0.5)

% linear fit 
x1 = linspace(0,1.1*Ro_lin(end),length(Ro)); 
y1 = polyval(m,x1); 
plot(x1,y1,'--','LineWidth',1)

% location of fit intercept = R_onset
x2 = Ronset*ones(1,100); 
y2 = linspace(-1,0.5*Rf(end),100); 
plot(x2,y2,'--','LineWidth',3,'Color',[0.8500 0.3250 0.0980])

xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*(Rf(end)))]) % Rf = avg finger length = Ro - Ri 


title({['Experiment ' expt], ...
       ['Linear-fit range: ' lin_range_string],...
       ['Onset radius $R_{on}=$ ' num2str(round(Ronset,2)) ' $\pm$ ' num2str(round(Ron_err,2)) ' mm'], ...
       ['Finger growth rate $\Lambda_f =$ ' num2str(round(GR,3)) ' $\pm$ ' num2str(round(GR_err,4))]}, ...
        'FontSize', font_size,'Interpreter','latex')

legend('Data','Data for linear fit','Linear fit','$R_{onset}$','FontSize', font_size,'Interpreter','latex','Location','northwest')

xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')



set(gca,'TickLabelInterpreter','latex','FontSize', font_size);
hold off


exportgraphics(gcf,[dataDirPath,dirAnalysis,'exp',expt,'_Ronset_linearFitMethod.tif'],'Resolution',200)

%save([dataDirPath,dirMATLAB,'linear_range_onset.mat'],'lin_range','Ronset','lin_range_string')

Ron_csv = [Ro' Rf' x1' y1'];
% writematrix(Ron_csv,[dataDirPath,dirAnalysis,'exp',expt,'_Ron.csv']) 



%% 5- Rf vs. frame  


f_lin = fi(lin_range); 


p2 = polyfit(f_lin,Rf_lin,1); % fit Ro vs. Rf to a first-order polynomial
% structure of linear fit will be: y = p(1)*x + p(2)


% Ronset is the intercept 
frame_on = -p2(2)/p2(1); 
%t_on = (frame_on - f0_idx) * frameT * 1e3; % [ms]
t_on = (frame_on - f0_idx) * frameT * 1e-3; % [s]

% getting R^2 as a measure of goodness-of-fit
yfit2 = p2(1)*f_lin + p2(2);
Rsq2 = 1 - sum((Rf_lin - yfit2).^2)/sum((Rf_lin - mean(Rf_lin)).^2);
fon_err = frame_on*(1-Rsq2);
ton_err = (fon_err/frame_on) * t_on; 


figure('Position', [123 150 800 500]); 

plot(fi,Rf,'-o')

hold on
plot(f_lin,Rf_lin,'-o')


linear fit 
x1 = linspace(0,1.1*fis(end)); 
y1 = polyval(p2,x1); 
plot(x1,y1,'--','LineWidth',1)


xlabel('Frame','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*fis(end))])
ylim([0,ceil(1.1*(Rfs(end)))]) % Rf = avg finger length = Ro - Ri 


title(['Onset frame $f_i=$ ' num2str(round(frame_on,2)) '$\pm$' num2str(round(fon_err,2)) ...
       ' $\sim t_{on} =$ ' num2str(t_on,3) '$\pm$' num2str(ton_err,2) '~s'], ...
       'FontSize', font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

hold off

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'OnsetFrame.tif'],'Resolution',200)



%% 6- Rf vs. Ro + region on which I average onset (by eye)


% Ron_region = Ro > 30 & Ro < 38; 
% Ron_region_string = 'Ro > 30 & Ro < 38';  '$23.9 < R_o < 31$'

Ron_region = Rf > 0.48 & Rf < 0.52; 
Ron_region_string = '$R_o(0.48 < R_f < 0.52)$ (matching by eye)';
%Ron_region = Ro > 27 & Ro < 33; 
%Ron_region_string = '$27 < R_o < 33$ (strictly by eye)';


Ronset = mean(Ro(Ron_region));
Ron_err = (max(Ro(Ron_region)) - min(Ro(Ron_region)))/2;

GR_region = Ro > 28;
GR_region_string = '$R_o > 28$';

Ro_GR = Ro(GR_region); 
Rf_GR = Rf(GR_region); 


% Set up fittype and options.
%ft = fittype( 'poly1' );
opts = fitoptions( 'Method', 'LinearLeastSquares' );
opts.Lower = [-Inf -Inf];
opts.Upper = [Inf Inf];

% Fit model to data
[xData, yData] = prepareCurveData( Ro_GR, Rf_GR );
[fitresult, gof] = fit( xData, yData, 'poly1' );
%[fitresult, gof] = fit(Ro_GR', Rf_GR', 'poly1', opts);
gof

m = fitresult.p1; 
% growth rate GR is the slope, m
GR = m; 
b = fitresult.p2; 
fit_bounds = confint(fitresult,0.5); 
m_err = fit_bounds(2) - m; 
%m_err = 0.1*m; 


%GR_err = 0.15*m; 

% getting R^2 as a measure of goodness-of-fit
yfit = m*Ro_GR + b;
Rsq = 1 - sum((Rf_GR - yfit).^2)/sum((Rf_GR - mean(Rf_GR)).^2);
GR_err = 0.07*GR + GR*(1-Rsq);


figure('Position', [123 500 800 500]); 

x2 = Ronset*ones(1,100); 
y2 = linspace(-1,max(Rf),100); 

% creating shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_err,0, 2 * Ron_err,Rf(end)], ...
          'FaceColor',[0.8500 0.3250 0.0980 0.1], 'EdgeColor','none')
hold on 

% plotting vertical line marking location of Ronset
plot(x2,y2,'--','LineWidth',3,'Color',[0.8500 0.3250 0.0980 0.8])


% plotting shaded data points over which Ron was averaged 
scatter(Ro(Ron_region),Rf(Ron_region),'filled', ...
                   'MarkerEdgeColor',[0 0.4470 0.7410],...
                   'MarkerEdgeAlpha',0, ... 
                   'MarkerFaceColor',[0 0.4470 0.7410], ...
                   'MarkerFaceAlpha',0.5)


% plotting all data Rf vs Ro 
plot(Ro,Rf,'-o','LineWidth',1,'MarkerSize',8,'Color',[0 0.4470 0.7410])

% plotting linear fit for steady-ish growth regime after onset
x1 = linspace(0,1.1*Ro_GR(end),length(Ro)); 
y1 = m * x1 + b; 
plot(x1,y1,'--','LineWidth',1)

legend('$R_{onset}$','Data averaged for onset','$R_f$ data','Growth Rate fit','FontSize', font_size,'Interpreter','latex','Location','northwest')

title({['Experiment ' expt], ...
       ['Onset radius region: ' Ron_region_string '; Growth rate region: ' GR_region_string], ...
       ['Onset radius $R_{on}=$ ' num2str(round(Ronset,2)) ' $\pm$ ' num2str(round(Ron_err,2)) ' mm'], ...
       ['Finger growth rate $\Lambda_f =$ ' num2str(round(GR,3)) ' $\pm$ ' num2str(round(GR_err,4))]}, ...
        'FontSize', font_size,'Interpreter','latex')

xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*max(Rf))]) 

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

hold off 

exportgraphics(gcf,[dataDirPath,dirAnalysis,'exp',expt,'_Ronset_thresholdMethod.tif'],'Resolution',200)

%%

save([dataDirPath dirMATLAB 'exp' expt '_onset_data.mat'],'Ron_region', ... 
    'Ron_region_string','GR_region','GR_region_string','Ro_GR','Rf_GR', ...
    'Ronset','Ron_err','GR','GR_err','expt')

