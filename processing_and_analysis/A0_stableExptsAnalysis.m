%
% Written by Samar Alqatari on 09.05.22
% 
% Script to analyze stable experiments / ones with no fingering 
%
% First must have run:
%   P1 -- has paths + names of directories OR adjust names of variables in
%   first section then run it 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% CHANGE ME 
d = 4000; 



%% Loading directores -- either run P1 or run this section 

% path if i'm on one of my mac computers 
currentFolder = '/Users/Samar/Dropbox/Viscous fingering shear/MATLAB/wavelength_analysis/';

addpath('natsortfiles');

dataDirPath = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-1_040522_rs0_5mLmin_150steps_1600usDelay_1fe75ms';

load([dataDirPath,dirAnalysis,'exptDirectoriesData.mat'])


%% Find r_interface 

load([dataDirPath,dirAnalysis,'centroid_data.mat'])
load([dataDirPath,dirAnalysis,'bkrndData.mat'])

xmin = x_c - d/2; 
ymin = y_c - d/2; 


addpath('data_processing_functions');
addpath('centroid_functions');

font_size = 18; 


tic 

% fics = 100:5:500; % fi's (frames) over which to find radius 
% df = fics(2) - fics(1); 

frames = fi_start:df:fi_end; 

% fics = fi; 

%%

stableExptData = zeros(length(fics),5); 

% data format, column heads: [fi, t, Ro (radius), circ (circularity), area of
% inner fluid]

% Ro = zeros(size(fics)); % initializing array for radii 
% circ = zeros(size(fics)); % initializing array for circularity 
% Area = zeros(size(fics)); 

% figure; 

for i = 1%:length(frames)

    %     fi = fics(i);
    %     disp(fi);
    fi = fis(fis == frames(i));
    idx = find(fis==fi);

    t = (fi - f0_idx) * frameT * 1e-3; % expt real time [s] (given frameT is in [ms])

    % loading image in frame i (fi = frame index in directory)
    f_name = dir0s(fi).name; % name of frame inside expt directory
    f_path = strcat(dataDirPath,'/', f_name); % total path of frame
    img = im2single(imread(f_path));
    
    % dividing image i by background [imgd]
    imgd = img./bkrnd*brightnessFactor; %
    
    % cropping 
    imgc = imcrop(imgd,[xmin ymin d d]); % [xmin ymin width height]
    
    % processing
    %Iblur4 = processImg2(imgc,thresh); 
    Iblur4 = imbinarize(abs(1-imgc));
    imM = double(Iblur4);
    
    % finding centroid 
    [x_centroid,y_centroid,radius,s] = findExptCentroid(imM,imgd,fi,dataDirPath,dirCentroid,xmin,ymin);
    
    % measuring area 
    img_seg = imcrop(Iblur4,s.BoundingBox);
    Apix = sum(sum(img_seg)); % area in pixels 
    Am = (radius*1e-3)^2 * pi; % m 

    % circularity 
    circ = s.Circularity; 

    title(['$f_i =$ ' num2str(fi) ', $t =$ ' num2str(t,4) ...
        '~s, $R_o = $ ' num2str(radius/pixelTomm,4) '~mm', ... 
        ', circularity = ' num2str(circ,3) ', $A_{pixel}$ = ' num2str(area) ...
        ', $A_{m} = $ ' num2str(Am,4) '~m$^2$' ], ... 
        'FontSize', font_size,'Interpreter','latex')
    

    stableExptData(i,1) = fi; 
    stableExptData(i,2) = t; % [s]
    stableExptData(i,3) = radius/pixelTomm; % [mm]
    stableExptData(i,4) = circ; % circularity
    stableExptData(i,5) = Apix; % area [pixels]
    stableExptData(i,6) = Am; % area computed from radius, [m^2]
    
    saveas(gcf,[dataDirPath,dirAnaIntrfc,'interfaceCircleFit_fi_',num2str(fi),'.tif'])

    %close all 
end 

toc


save([dataDirPath,dirAnalysis,'stableExptData.mat'],'stableExptData', ... 
    'd','xmin','ymin','font_size')


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%% PLOTTING %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%load([dataDirPath,dirAnalysis,'stableExptData.mat'])


data_range = stableExptData(:,2) < 26.4; 


fis = stableExptData(data_range,1);
t = stableExptData(data_range,2);
Ro = stableExptData(data_range,3);
circs = stableExptData(data_range,4);
areas = stableExptData(data_range,6);



%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
omega = deg2rad(20.82); % ± 4.43 % rad/s
omega_err = deg2rad(1.16);
Ron_noShear = 17.72; 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% 1- Radius Ro vs. time

font_size = 16;

figure('Position', [123 350 660 384]);

plot(t,Ro,'-o')

xlabel('Time [s]','FontSize', font_size,'Interpreter','latex')
ylabel('Pattern Radius $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*max(Ro))]) % Rf = avg finger length = Ro - Ri

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

exportgraphics(gcf,[dataDirPath,dirAnalysis,'Ro_vs_time.tif'],'Resolution',200)


%% 2- Interface velocity vr vs. time using finite difference 

dt = t(2)-t(1); 

vr = (Ro(2:end) - Ro(1:end-1))/dt; 

ts = t(1:end-1)+dt/2; 

figure('Position', [123 150 800 500]);  
plot(ts,vr,'-o')

xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity [mm/s]','Interpreter','latex','FontSize', font_size)

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*max(vr))])

%  (because $r \sim t^{1/2}), then $\dot{r} = (a/2) x^{-1/2}$

title('Radial velocity using finite difference on $R_o$ [stable-expt analysis]','FontSize', font_size,'Interpreter','latex')

legend('$v_r$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'vr_vs_time_FD_stableAnalysis.tif'],'Resolution',200)



%% 2- Interface velocity, vr_o vs. time t 


% fit Ro vs. t to a*x^(1/2) +c  (bc r ~ t^(1/2))

ft = fittype('a * x^(1/2) +c'); % fit Ro & Ri vs. time to functional form 
ft_o = fit(t,Ro,ft,'StartPoint',[1 0]);
coeffvals_o = coeffvalues(ft_o);

% dr/dt = (a/2) * x^(-1/2) (functional form) 
vr_o = (coeffvals_o(1)/2) * t.^(-1/2); 


figure('Position', [123 858 660 384]); 
plot(ts,vr,'-o')
hold on 
plot(t,vr_o,'linewidth',1)
hold off

xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Interface Velocity $R_o$ [mm/s]','Interpreter','latex','FontSize', font_size)

% xlim([0,ceil(1.1*t(end))])
% ylim([0,ceil(1.1*vr_o(end))])

%  (because $r \sim t^{1/2}), then $\dot{r} = (a/2) x^{-1/2}$

title('Using fit: $r = at^{1/2} +c \Rightarrow \dot{r} = (a/2) t^{-1/2}$','FontSize', font_size,'Interpreter','latex')

legend('$v_r$', 'fit','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'vr_vs_time_stableAnalysis.tif'],'Resolution',200)



%% 3- Both velocities, vr & vt, vs. r 


figure('Position', [123 500 660 384]); 

% plotting them
alpha_val = 0.5; % to make solid lines more transparent - alpha_val+0.25
line_width = 2; 

% color matrix = [x y z alpha], where x y z are the 3-elements of RGB
% triplet
% matlab default colors https://www.mathworks.com/help/matlab/creating_plots/specify-plot-colors.html

Ro_shifted = Ro(1:end-1) + 0.5 * (Ro(2:end)-Ro(1:end-1)); 

% plotting v_r 
%scatter(Ro_shifted,vr,'MarkerEdgeColor',[0 0.4470 0.7410],'MarkerEdgeAlpha',alpha_val+0.25) %'linewidth',line_width)
plot(Ro_shifted,vr,'-o') %'linewidth',line_width)
hold on 

% plotting v_t 
vt = Ro * omega; 
vt_err = Ro * omega_err; 

% %errorbar(Ri,vt_i,vt_i_err,'^','Color',[0.8500 0.3250 0.0980])
errorbar(Ro,vt,vt_err,'^','Color',"#77AC30")
% errorbar(Ro,vt_o,vt_o_err,'^','Color',[0.8500 0.3250 0.0980 alpha_val+0.25])%'linewidth',1)
% %plot(Ri,vt_i,'-^',Ro,vt_o,'-^','linewidth',1)

%scatter(Ro,vt,'MarkerEdgeColor',[0.8500 0.3250 0.0980],'MarkerEdgeAlpha',alpha_val+0.25) %'linewidth',line_width)


% plotting no shear onset 
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)

hold off

%{

% extrapolating velocity curves backwards in radius 
r = linspace(0,60,100);

ft2 = fittype('a / x +c');
ft_o = fit(Ro,vr_o,ft2,'StartPoint',[1 0]);
coeffvals_o = coeffvalues(ft_o);
vr_o_curve = (coeffvals_o(1)./r) + coeffvals_o(2); 

% plotting them
alpha_val = 0.5; % to make solid lines more transparent 
line_width = 2; 

% color matrix = [x y z alpha], where x y z are the 3-elements of RGB
% triplet
% matlab default colors https://www.mathworks.com/help/matlab/creating_plots/specify-plot-colors.html


%plot(r,vr_o_curve,'-','Color',[0.8500 0.3250 0.0980 alpha_val],'linewidth',line_width) % orange
plot(r,vr_o_curve,'-','Color',[0 0.4470 0.7410 alpha_val+0.25],'linewidth',line_width) % darker blue 


vt_o_curve = omega * r;

plot(r,vt_o_curve,'-','Color',[0.8500 0.3250 0.0980 alpha_val+0.25],'linewidth',line_width) % orange

%}

xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)

xlim([0,round(1.75*t(end),-1)])
ylim([0,round(1.75*vt(end),-1)])

legend('$v_r$','$v_\theta$','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'v_vs_r_stableAnalysis.tif'],'Resolution',200)




%% 4- plot Ron,NS * dtheta * omega vs. vr ? or r ? 

figure('Position', [123 350 600 400]); 


dtheta = deg2rad(20.5); 
%dtheta = deg2rad(16); 
dtheta_err = deg2rad(0.5);  


% plotting mean v_r vs. r (for peaks & valleys)
plot(Ro_shifted,vr,'-o')
hold on 


% plotting quantity  
quant = dtheta * omega * Ro_shifted; 
quant_err = sqrt(omega_err^2 + dtheta_err^2) * ones(size(quant)); 

errorbar(Ro_shifted,quant,quant_err,'^','Color',"#77AC30") % green color 


% plotting no shear onset (dashed straight line marking onset on x-axis)
x2 = Ron_noShear*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',line_width)


title(['$R_{on, no Shear} = $' num2str(Ron_noShear) '~mm, $\omega = $' ... 
        num2str(omega) '$\pm$' num2str(omega_err) '~mm/s, ' ... 
        '$\Delta\theta =$' num2str(rad2deg(dtheta)) '$\pm$' num2str(rad2deg(dtheta_err)) 'deg'], ...
        'Interpreter','latex','FontSize', font_size)

%title(['$R_{on, no Shear} = $' num2str(Ron_noShear) '~mm'],'Interpreter','latex','FontSize', font_size)

xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)


xlim([0,ceil(1.1*Ro(end))])
% xlim([0,20])

ylim([0,ceil(1.1*quant(end))])

legend('$v_r$', '$r \omega \Delta\theta$','$R_{on, no shear}$','FontSize', font_size,'Interpreter','latex','Location','best')

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'quant_vs_r.tif'],'Resolution',200)






