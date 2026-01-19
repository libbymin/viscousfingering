
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%% Finding expt centroid %%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Run this script after running loadingDirectory_and_preProcessing.m first
% this script assumes all directory paths have been loaded & an initial 
% sweep over preprocessing parameters has been done 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%

addpath('data_processing_functions');
addpath('centroid_functions');

[dirAnalysis, dirCentroid, dirProsIntrfc, dirAnaIntrfc, dirLf,dirWvlngth,dirMATLAB,dirLfVarCent] = getSubDirectories(expt); 

% x & y coordinates of approximate center
xcent = 3000; 
ycent = 2406; 

% size of cropped region (will be width = d & height = d) 
d = 2200; 

% top left corner of cropped region coordinates 
xmin = xcent - d/2; 
ymin = ycent - d/2; 

innerDyed = 1;
SAVE = 1; 
PLOT = 1; 
%fics = 200; 
fics = 85:5:200;

% centroid_data = [fi, x_centroid, y_centroid, radius]  
tic
[centroid_data,x_c,y_c] = findCentroidAllFrames(fics,bkrnd,dir0s,dataDirPath,expt,xmin,ymin,d,innerDyed,PLOT,SAVE);
toc

% Plot radius vs. frame & extract frame0

SAVE = 1; 
[frame0, rsq] = plotRadiusVSFrame(centroid_data,SAVE,dir0s,dataDirPath,dirAnalysis,dirMATLAB);


%% Plotting velocity vs. r 


%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
Ron_noShear = 18.64;  % [mm]
Ron_noShear_err = 1.94; % [mm]

% bounds (errorbar on onset radius +/-)
RonNS_low = Ron_noShear - Ron_noShear_err; 
RonNS_high = Ron_noShear + Ron_noShear_err; 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


fr = centroid_data(1:end,1); 
% Converting from frame to time units (using frame acquisition period frame
% T in [ms] (thus the conversion factor 1e-3)
t = (fr-frame0) * frameT * 1e-3;  % t should be in units [s] 
dt = t(2)-t(1); 

R = centroid_data(1:end,4) / pixelTomm; % loading radius in mm

% Smoothing radius data by taking rolling average
window_size = 1; 
R_smooth = movmean(R,window_size); 
%R_smooth = R; 

% Centering radial & temporal data data for plotting velocities 
R_shifted = R_smooth(1:end-1) + 0.5 * (R_smooth(2:end)-R_smooth(1:end-1));
ts = t(1:end-1)+dt/2; 

% Radial velocity using finite difference 
dt = t(2)-t(1);
vr = (R_smooth(2:end) - R_smooth(1:end-1))/dt; 

% Smoothing velocity data also using a rolling average 
vr_smooth = movmean(vr,window_size); 


figure('Position', [123 350 900 500]); 

plot(R_shifted,vr,'-o',R_shifted,vr_smooth)
hold on 


% Plotting no-shear onset region 
alpha_val = 0.5; % to make solid lines more transparent - alpha_val+0.25
line_width = 2; 

% Plotting dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,5,100); 
plot(x2,y2,'--','LineWidth',line_width)

% Creating shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_noShear_err,y2(1), 2 * Ron_noShear_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


% Find velocity at onset (no-shear onset in case of stable expts)  
vr_on = mean(vr_smooth(R_smooth > RonNS_low & R_smooth < RonNS_high));
vr_on_err = std(vr_smooth(R_smooth > RonNS_low & R_smooth < RonNS_high));


title({['Experiment ' expt], ...
       ['$R_{on,NS} = $' num2str(Ron_noShear) '$\pm$' num2str(Ron_noShear_err) ...
        '~mm, $v_{r,on} =$' num2str(round(vr_on,2)) '$\pm$' num2str(round(vr_on_err,2)) '~mm/s']}, ...
        'Interpreter','latex','FontSize', font_size)


xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)

%ylim([0 1.2])

legend('$v_r$','$v_r$ smoothed','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'expt',expt,'_vr_vs_r.tif'],'Resolution',200)

vrData = [R_shifted', vr', vr_smooth'];
%writematrix(vrData,[dataDirPath,dirAnalysis,'exp',expt,'_vrData.csv']) 





%% Finding & plotting radial + shear velocities 


%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%

dtheta_deg = 10.09; 
dtheta_err_deg = 0.21; % estimated 5% of shearAmp (bc 95% confidence interval on dtheta vs. step linear fit)

omega_deg = 42.94; 
omega_err_deg = 2.03; 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


omega = deg2rad(omega_deg); % ± 4.43 % rad/s
omega_err = deg2rad(omega_err_deg);

dtheta = deg2rad(dtheta_deg); 
dtheta_err = deg2rad(dtheta_err_deg); 


figure('Position', [123 350 900 500]); 

plot(R_shifted,vr,'-o',R_shifted,vr_smooth)

hold on 


% plotting v_t 
r = linspace(0,max(R_shifted),length(vr_smooth));
%vt = mean([Ri_shifted;Ro_shifted]) * omega; % taking mean radius bw/ Ri & Ro 
vt = r * omega; 
%vt_err = mean([Ri_shifted;Ro_shifted]) * omega_err; % same as error 
vt_err = r * omega_err; 
%errorbar(mean([Ri_shifted;Ro_shifted]),vt,vt_err,'^','Color',"#77AC30") % green color 
errorbar(r,vt,vt_err,'^','Color',"#77AC30") % green color 


% plotting no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)

% creating shaded region around shear onset marking standard deviation
rectangle('Position',[x2(1) - Ron_noShear_err,y2(1), 2 * Ron_noShear_err,y2(end)], ...
          'FaceColor',[0.9290 0.6940 0.1250 0.3], 'EdgeColor','none')


xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)


ylim([0,5])


