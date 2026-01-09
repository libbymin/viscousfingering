%
% Script to generate figures for velocities for an experiment 
%
% Created by Samar on 01.26.23 (copied from previously written code)
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%% A2-0

t = [4.632, 4.723, 4.814, 4.905, 4.996, 5.087, 5.178, ]; 


%% A2-1 - vr_i & vr_o vs t using finite difference 

font_size = 16; 

dt = t(2)-t(1); 

vr_o = (Ro(2:end) - Ro(1:end-1))/dt; 
vr_i = (Ri(2:end) - Ri(1:end-1))/dt; 

ts = t(1:end-1)+dt/2; 

figure('Position', [123 150 800 500]);  
plot(ts,vr_o,'-o',ts,vr_i,'-o')

xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity [mm/s]','Interpreter','latex','FontSize', font_size)

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*max(vr_o))])

%  (because $r \sim t^{1/2}), then $\dot{r} = (a/2) x^{-1/2}$

title({['Experiment ' expt], ...
       'Radial velocities using finite difference on $R_o$ and $R_i$'},'FontSize', font_size,'Interpreter','latex')

legend('$v_{r,o}$', '$v_{r,i}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_vr_i&vr_o_vs_time.tif'],'Resolution',200)


%% vr_i & vr_o vs t after smoothing 


font_size = 16; 


% Smoothing radius data by taking rolling average
window_size = 8; 
Ri_smooth = movmean(Ri,window_size); 
Ro_smooth = movmean(Ro,window_size); 
R_smooth = 0.5 * (Ri_smooth + Ro_smooth); 

% Radial velocity using finite difference 
dt = t(2)-t(1);
vr_i = (Ri_smooth(2:end) - Ri_smooth(1:end-1))/dt; 
vr_o = (Ro_smooth(2:end) - Ro_smooth(1:end-1))/dt;

% Smoothing velocity data also using a rolling average
window_size = 5; 
vri_smooth = movmean(vr_i,window_size); 
vro_smooth = movmean(vr_o,window_size); 

% Replacing outliers using linear interpolation 
vri_smooth(15:80) = filloutliers(vri_smooth(15:80),'linear',"percentiles",[0 65]);
vro_smooth(15:80) = filloutliers(vro_smooth(15:80),'linear',"percentiles",[0 65]);


% Centering radial & temporal data data for plotting velocities 
R_shifted = R_smooth(1:end-1) + 0.5 * (R_smooth(2:end)-R_smooth(1:end-1));
ts = t(1:end-1)+dt/2; 


figure('Position', [123 150 800 500]);  

plot(ts,vri_smooth,'-o',ts,vro_smooth,'-o')

xlim([0,ceil(1.1*ts(end))])
ylim([0,ceil(1.1*max(vro_smooth))])

title({['Experiment ' expt], ...
       'Radial velocities using finite difference after \textit{smoothing}'},'FontSize', font_size,'Interpreter','latex')

xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity [mm/s]','Interpreter','latex','FontSize', font_size)

legend('$v_{r,o}$', '$v_{r,i}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_vr_i&vr_o_vs_time_smoothed.tif'],'Resolution',200)



%% A2-2 - plot v_r vs. r (and mark Ron_noShear)

%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
% onset radius in no-shear expt 
Ron_noShear = 18.64; % Ronset;  % [mm]
Ron_noShear_err = 1.94; % 3.92; % [mm]

% Ron_noShear = Ronset; 
% Ron_noShear_err = 3.92; 

% bounds 
RonNS_low = Ron_noShear - Ron_noShear_err; 
RonNS_high = Ron_noShear + Ron_noShear_err; 


% onset radius of actual expt (if unstable) 
Ron_unstable = 28.05; 
Ron_unstable_err = 2.23; 

% bounds 
RonUNS_low = Ron_unstable - Ron_unstable_err;
RonUNS_high = Ron_unstable + Ron_unstable_err; 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



figure('Position', [123 350 900 500]); 

% plotting them
alpha_val = 0.5; % to make solid lines more transparent - alpha_val+0.25
line_width = 2; 

% color matrix = [x y z alpha], where x y z are the 3-elements of RGB
% triplet
% matlab default colors https://www.mathworks.com/help/matlab/creating_plots/specify-plot-colors.html


% interpolating the midpoint between each two points for Ro to use for
% plotting velocity 
% ie: the factor of 0.5 term is to make the interpolated velocity at r_i
% to align halfway between the radii corresponding to the two frames it was
Ro_shifted = Ro_smooth(1:end-1) + 0.5 * (Ro_smooth(2:end)-Ro_smooth(1:end-1)); 
Ri_shifted = Ri_smooth(1:end-1) + 0.5 * (Ri_smooth(2:end)-Ri(1:end-1));

% plotting v_r vs. r (for peaks & valleys)
plot(Ri_shifted,vri_smooth,'-o',Ro_shifted,vro_smooth,'-o')

% interpolated from 

hold on 

% plotting no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)


% creating shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_noShear_err,y2(1), 2 * Ron_noShear_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


% % find v_c; interface velocity at the onset (with errors) 
%v_c = mean([vr_i(Ri > RonNS_low & Ri < RonNS_high), vr_o(Ro > RonNS_low & Ro < RonNS_high)]);
%v_c_err = std([vr_i(Ri > RonNS_low & Ri < RonNS_high), vr_o(Ro > RonNS_low & Ro < RonNS_high)]);

vr_onNS = mean([vri_smooth(Ri_smooth > RonNS_low & Ri_smooth < RonNS_high), vro_smooth(Ro_smooth > RonNS_low & Ro_smooth < RonNS_high)]);
vr_onNSerr = std([vri_smooth(Ri_smooth > RonNS_low & Ri_smooth < RonNS_high), vro_smooth(Ro_smooth > RonNS_low & Ro_smooth < RonNS_high)]);

vr_onUNS = mean([vri_smooth(Ri_smooth > RonUNS_low & Ri_smooth < RonUNS_high), vro_smooth(Ro_smooth > RonUNS_low & Ro_smooth < RonUNS_high)]);
vr_onUNSerr = std([vri_smooth(Ri_smooth > RonUNS_low & Ri_smooth < RonUNS_high), vro_smooth(Ro_smooth > RonUNS_low & Ro_smooth < RonUNS_high)]);


title({['Experiment ' expt], ...
       ['$R_{on,NS} = $' num2str(Ron_noShear,4) '$\pm$' num2str(Ron_noShear_err) ...
        '~mm, $v_{r,on,NS} =$' num2str(round(vr_onNS,2)) '$\pm$' num2str(round(vr_onNSerr,2)) '~mm/s']}, ...
        'Interpreter','latex','FontSize', font_size)


xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)

%xlim([0,ceil(1.1*t(end))])
% xlim([0,20])
ylim([0,ceil(1.1*max(vro_smooth))])

legend('$v_{r,i}$', '$v_{r,o}$','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_vr_vs_r_onNS.tif'],'Resolution',200)

vrData = [Ri_shifted', vr_i', vri_smooth', Ro_shifted',vr_o',vro_smooth'];
writematrix(vrData,[dataDirPath,dirAnalysis,'exp',expt,'_vrData.csv']) 




%% A2-3 - plot both velocities vs. r at Ron NO SHEAR 

%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%

dtheta_deg = 10.09; 
dtheta_err_deg = 0.21; % estimated 5% of shearAmp (bc 95% confidence interval on dtheta vs. step linear fit)

omega_deg = 11.21; 
omega_err_deg = 2.35; 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

omega = deg2rad(omega_deg); % ± 4.43 % rad/s
omega_err = deg2rad(omega_err_deg);

dtheta = deg2rad(dtheta_deg); 
dtheta_err = deg2rad(dtheta_err_deg); 


figure('Position', [123 350 900 500]); 


% plotting mean v_r vs. r (for peaks & valleys)
plot(mean([Ri_shifted;Ro_shifted]),mean([vri_smooth;vro_smooth]),'-o')
hold on 


% Plot v_t 
r = linspace(0,max(Ro_shifted),length(vr_o));
vt = r * omega; 
vt_err = r * omega_err; 
errorbar(r,vt,vt_err,'^','Color',"#77AC30") % green color 


% Find vt_on at no-shear onset
vt_onNS = mean([vt(Ri_smooth > RonNS_low & Ri_smooth < RonNS_high), vt(Ro_smooth > RonNS_low & Ro_smooth < RonNS_high)]);
vt_onNSerr = std([vt_err(Ri_smooth > RonNS_low & Ri_smooth < RonNS_high), vt_err(Ro_smooth > RonNS_low & Ro_smooth < RonNS_high)]);



% Plot no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)

% Create shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_noShear_err,y2(1), 2 * Ron_noShear_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


% Make figure pretty 
title({['Experiment ' expt], ...
       ['$\Delta\theta = $' num2str(dtheta_deg) '$\pm$' num2str(dtheta_err_deg) '$^{\circ}$, $\omega =$ ' num2str(omega_deg) ...
        '$\pm$' num2str(omega_err_deg) ' $^{\circ}$/s'], ...
       ['$R_{on,NS} = $' num2str(Ron_noShear) '$\pm$' num2str(Ron_noShear_err) ...
        '~mm, $v_{\theta,on,NS} =$' num2str(round(vt_onNS,2)) '$\pm$' num2str(round(vt_onNSerr,2)) '~mm/s, $v_{r,on,NS} =$' ...
        num2str(round(vr_onNS,2)) '$\pm$' num2str(round(vr_onNSerr,2)) '~mm/s']}, ...
        'Interpreter','latex','FontSize', font_size)

xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)


xlim([0,ceil(1.1*Ro(end))])
% xlim([0,20])
ylim([0,ceil(1.1*vt(end))])

legend('Interface velocity $v_r$', 'Shear velocity $v_\theta = r\omega$','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_v_vs_r_RonNS.tif'],'Resolution',200)


%% A2-3 - plot both velocities vs. r at Ron UNSTABLE EXPT ONSET 



figure('Position', [123 350 900 500]); 


% plotting mean v_r vs. r (for peaks & valleys)
plot(mean([Ri_shifted;Ro_shifted]),mean([vri_smooth;vro_smooth]),'-o')
hold on 


% Plot v_t 
r = linspace(0,max(Ro_shifted),length(vr_o));
vt = r * omega; 
vt_err = r * omega_err; 
errorbar(r,vt,vt_err,'^','Color',"#77AC30") % green color 


% Find vt_on at current unstable expt onset
vt_onUNS = mean([vt(Ri_smooth > RonUNS_low & Ri_smooth < RonUNS_high), vt(Ro_smooth > RonUNS_low & Ro_smooth < RonUNS_high)]);
vt_onUNSerr = std([vt_err(Ri_smooth > RonUNS_low & Ri_smooth < RonUNS_high), vt_err(Ro_smooth > RonUNS_low & Ro_smooth < RonUNS_high)]);



% Plot no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_unstable*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)

% Create shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_unstable_err,y2(1), 2 * Ron_unstable_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


% Make figure pretty 
title({['Experiment ' expt], ...
       ['$\Delta\theta = $' num2str(dtheta_deg) '$\pm$' num2str(dtheta_err_deg) '$^{\circ}$, $\omega =$ ' num2str(omega_deg) ...
        '$\pm$' num2str(omega_err_deg) ' $^{\circ}$/s'], ...
       ['$R_{on,unstable} = $' num2str(Ron_unstable) '$\pm$' num2str(Ron_unstable_err) ...
        '~mm, $v_{\theta,on,unstable} =$' num2str(round(vt_onUNS,2)) '$\pm$' num2str(round(vt_onUNSerr,2)) '~mm/s, $v_{r,on,unstable} =$' ...
        num2str(round(vr_onUNS,2)) '$\pm$' num2str(round(vr_onUNSerr,2)) '~mm/s']}, ...
        'Interpreter','latex','FontSize', font_size)

xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)


xlim([0,ceil(1.1*Ro(end))])
% xlim([0,20])
ylim([0,ceil(1.1*vt(end))])

legend('Interface velocity $v_r$', 'Shear velocity $v_\theta = r\omega$','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_v_vs_r_RonUNSTBL.tif'],'Resolution',200)




%% A2-4 - plot Ron,NS * dtheta * omega vs. r


% %%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
% dtheta_deg = 17.13; 
% dtheta_err_deg = 0.01;
% dtheta = deg2rad(dtheta_deg); 
% %dtheta = deg2rad(16); 
% dtheta_err = deg2rad(dtheta_err_deg); 
% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


figure('Position', [123 350 900 550]); 


% plotting mean v_r vs. r (for peaks & valleys)
plot(mean([Ri_shifted;Ro_shifted]),mean([vr_i;vr_o]),'-o')
hold on 


% plotting quantity  
quant = dtheta * omega * mean([Ri_shifted;Ro_shifted]); 
quant_err = sqrt(omega_err^2 + dtheta_err^2) * ones(size(quant)); 


errorbar(mean([Ri_shifted;Ro_shifted]),quant,quant_err,'^','Color',"#77AC30") % green color 


% plotting no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)

% creating shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_noShear_err,y2(1), 2 * Ron_noShear_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


title({['Experiment ' expt], ...
       ['$\Delta\theta = $' num2str(dtheta_deg) '$\pm$' num2str(dtheta_err_deg) '$^{\circ}$, $\omega =$ ' num2str(omega_deg) ...
        '$\pm$' num2str(omega_err_deg) ' $^{\circ}$/s'], ...
       ['$R_{on,NS} = $' num2str(Ron_noShear) '$\pm$' num2str(Ron_noShear_err) ...
        '~mm, $v_c =$' num2str(round(vr_onNS,2)) '$\pm$' num2str(round(vr_onNSerr,2)) '~mm/s']}, ...
        'Interpreter','latex','FontSize', font_size)


xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)


xlim([0,ceil(1.1*Ro(end))])
% xlim([0,20])
% ylim([0,ceil(1.1*quant(end))])
ylim([0,15])

legend('$v_r$', '$r \omega \Delta\theta$','$R_{on,NS}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_quant_vs_r_onNS.tif'],'Resolution',200)

vthetaData = [r', vt', vt_err', quant',quant_err'];
writematrix(vrData,[dataDirPath,dirAnalysis,'exp',expt,'_vthetaData.csv']) 
