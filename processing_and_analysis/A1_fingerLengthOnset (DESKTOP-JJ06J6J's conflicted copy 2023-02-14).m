%
% Written by Samar Alqatari on 08.31.22
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% loading analysis data

clear all 

load([dataDirPath,dirAnalysis,'matlab_interfaceAnalysis_exp',expt,'_',char(datetime('now','Format','MMddyy')),'.mat'])


%% Plotting "raw" processed/analyzed data 


figure; 
plot(ts, Ros, ts,Ris)
xlabel('ts')
ylabel('Ros')



%% Choosing segment of data I want to use 

data_range =  Ros > 0 & Ris > 0; % | Rf < 6; % & Ros < 43; %ts > 19.6 & ts < 45.5;

data_range_string = 'Ros > 0 & Ris > 0'; 

%%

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

save([dataDirPath,dirAnalysis,expt,'_data_range.mat'],'data_range','t', ...
     'fi','lamc','lamerr',"Rf",'Ri',"Ro","data_range_string")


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

exportgraphics(gcf,[dataDirPath,dirAnalysis,'Rf_vs_time.tif'],'Resolution',200)



%% 2- Ri & Ro vs. time  


figure('Position', [123 350 660 384]); 

plot(t,Ri,'-o',t,Ro,'-o') % time in ms 

xlabel('Time [s]','FontSize', font_size,'Interpreter','latex')
ylabel('Radius $R$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*max(Ro))]) % Rf = avg finger length = Ro - Ri 

title(['expt ' expt],'FontSize',font_size,'Interpreter','latex')

legend('$R_i$','$R_o$','Interpreter','latex','FontSize', font_size,'location','northwest') 

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

exportgraphics(gcf,[dataDirPath,dirAnalysis,'Ri&Ro_vs_time.tif'],'Resolution',200)



%% 3- Rf vs. Ro 


figure('Position', [123 150 660 384]); 

plot(Ro,Rf,'-o')


xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*(max(Rf)))]) % Rf = avg finger length = Ro - Ri 

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

exportgraphics(gcf,[dataDirPath,dirAnalysis,'Rf_vs_Ro.tif'],'Resolution',200)



%% 4- Linear fit to Rf vs. Ro to extract Ronset

lin_range = Ro > 30.5 & Ro < 39.9; %t > 7.7 & t < 20; 

lin_range_string = "Ro > 31 & Ro < 42";


% range I want to use for linear fitting 
Ro_lin = Ro(lin_range); 
Rf_lin = Rf(lin_range); 
f_lin = frames(lin_range); 


p = polyfit(Ro_lin,Rf_lin,1); % fit Ro vs. Rf to a first-order polynomial
% structure of linear fit will be: y = p(1)*x + p(2)


% Ronset is the intercept 
Ronset = -p(2)/p(1); 

% getting R^2 as a measure of goodness-of-fit
yfit = p(1)*Ro_lin + p(2);
Rsq = 1 - sum((Rf_lin - yfit).^2)/sum((Rf_lin - mean(Rf_lin)).^2);
Ron_err = 0.07*Ronset + Ronset*(1-Rsq);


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
x1 = linspace(0,1.1*Ro_lin(end)); 
y1 = polyval(p,x1); 
plot(x1,y1,'--','LineWidth',1)

% location of fit intercept = R_onset
x2 = Ronset*ones(1,100); 
y2 = linspace(-1,0.5*Rf(end),100); 
plot(x2,y2,'--','LineWidth',3,'Color',[0.8500 0.3250 0.0980])

xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*(Rf(end)))]) % Rf = avg finger length = Ro - Ri 

legend('Data','Data for linear fit','Linear fit','$R_{onset}$','FontSize', font_size,'Interpreter','latex','Location','northwest')

title(['Onset radius $R_{onset}=$ ' num2str(round(Ronset,2)) ' $\pm$ ' num2str(round(Ron_err,2)) '~mm'], ...
    'FontSize', font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);
hold off


exportgraphics(gcf,[dataDirPath,dirAnalysis,'Ronset.tif'],'Resolution',200)


save([dataDirPath,dirAnalysis,'linear_range_onset.mat'],'lin_range','Ronset','lin_range_string')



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


% linear fit 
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




