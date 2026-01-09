%
% Created on 05.24.22 (copy of set6_analysis.m, fka shear_analysis.m) 
%
%
%%%%%% Note about inputs: %%%%%%%%
% The code below needs some information specific to each experiment from
% ImageJ (or elsewhere) and for the sake of making things reproducible, I
% keep track of it all in csv/excel spreadsheets saved in folder
% "Research/Viscous fingering shear/Results"
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% This script takes an image from a viscous fingering experiment and does 
% the following: 
% 
% 1- crops the image (need to tell it where to crop)
% 2- unwraps circular pattern to rectangular 
% 3- image processing: binarize & smooth
% 4- finds inner/outer fluid interface (as a concentration contour) 
% 5- runs a Fast Fourier Transform (FFT), finds most dominant wavenumber &
%    wavelength 
% 6- runs findpeaks() and finds number of peaks in interface (i.e. number
%    of fingers) & measures width of fingers 
%
%
% 11.08.21
% The FFT code was copied from  RT project in folder: 
% /Volumes/Samar UChicago - Mac OS Extended/Miscible Rayleigh-Taylor/COMSOL /
% Inner_Outer_GW_simulations/lambda_analysis_two_layer.m
% scroll down to section "FFT Analysis of Lambda" on line 133 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% 1- Setting directory & path for data then sorting it 

currentFolder = '/Users/Samar/Dropbox/Documents/UChicago/Research/Viscous fingering shear/MATLAB/wavelength_analysis/';
addpath('natsortfiles');

% to go to currentFolder: cd(currentFolder)
% to go to data directory: cd(dataDirPath)

% setting path for data directory 
dataDirPath = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms';
dir0 =  dir(dataDirPath); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); % sorted data directory temporally (i downloaded this exchange file from internet) so that it's sorted like 1, 2, 3, as opposed to 1,10,11, ... 

% to select the first file from directory: 
%dir0s(1).name % this output is a string 

% analysis directory 
dirAnalysis = '/exp8-3 - processing & analysis/';
dirIntrfc = '/exp8-3 - processing & analysis/interface/';
dirWvlngt = '/exp8-3 - processing & analysis/wavelength/';
dirLf = '/exp8-3 - processing & analysis/finger length/';


%% 2- Loading background image & one arbitrary late-stage image then dividing by background (adjust brightness factor if necessary)

% background filename from direct path
%bkrnd_filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144923-0.tiff';
%filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144955-340.tiff';

f_bkrnd_idx = 30; 

% background filename from directory path 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);

% select an arbitrary late frame from directory to check brightness factor
fi = 600;  % arbitrary frame on which to test processing&analysis parameters, frame_i
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));
bkrnd = im2single(imread(bkrnd_path));

figure; 
hold on
brightnessFactor = 0.4; % scaling intensity values of image to make it more visible
imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values 
imshow(imgd)
title('Does brightnessFactor look good?')
hold off 

%% 3- Parameters from each expt needed for processing + analysis 

% CHANGE ME 
pixelTomm = 34.86; 

% frame period (1 frame captured every x seconds = frameT in ms)
frameT = 75; % ms 

% change these parameters [values from data via imagej]
d = 4500; % diameter in pixels of circle I want to be unwrapped in last frame
x_center = 3151; % x-coordinate of center 
y_center = 2396; % y-coordinate of center 

% makeOval(2775, 2027, 731, 731);

% NO NEED TO CHANGE ME UNLESS 
% R = radius of entire region that will get unwrapped 
%R = round((d+100)/2); % pixels (this R is set to be a little bigger than radius of circle encircling pattern -- it sets the region that will get unwrapped so i just want it to encompass the interface)
R = round(d/2);

% rMin is the smaller radius of the ring in image that will get unwrapped 
rMin = 0;

% binarization threshold
thresh = 0.46;

%% 4- Test image processing on single frame 

fi = 300;

% loading image in frame i [img]
f_name = dir0s(fi).name; % name of frame inside expt directory
f_path = strcat(dataDirPath,'/', f_name); % total path of frame
img = im2single(imread(f_path));

% dividing image i by background [imgd]
imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values

% cropping
imgc = cropImg(imgd,x_center,y_center,R);

% unwrapping to circular
imP = unwrapToCircular(imgc,R,rMin);

% binarize & smooth image
[imPt, Iblur] = processImg(imP,thresh);

% find interface [note this will plot contour result]
[intrfc_t,intrfc_r] = findInterface(Iblur,R,rMin,pixelTomm);

% plot altogether (image processing until interface)
figure('Position',[62 268 946 1032]); % [width heigh x_position y_position]
plotAllTogether2_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r,R/pixelTomm);



%% 5- draw linear fit for interface

%p = polyfit(intrfc_t,intrfc_r,1); % fit Ro vs. Rf to a first-order polynomial

ft = fittype('0 * x + c');

ft_int = fit(intrfc_t',intrfc_r',ft,'StartPoint',1);
coeffvals = coeffvalues(ft_int);

yfit = 0 * intrfc_t + coeffvals; 

figure; 
plot(intrfc_t,intrfc_r,'LineWidth',1)
hold on 
plot(intrfc_t,yfit); 
% ylim([0,20+ceil(max(intrfc_r))])
ylim([0,ceil(R/pixelTomm)])
title('interface (to scale)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) % to make x-axis units in radians 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

%%
r = linspace(0,60,100);

% fit Ro vs. t to a*x^(1/2) +c  (bc r ~ t^(1/2))

ft = fittype('a * x^(1/2) +c'); % fit Ro & Ri vs. time to functional form 

ft_i = fit(t,Ri,ft,'StartPoint',[1 0]);
ft_o = fit(t,Ro,ft,'StartPoint',[1 0]);

coeffvals = coeffvalues(ft_i);
coeffvals_o = coeffvalues(ft_o);

% dr/dt = (a/2) * x^(-1/2) (functional form) 

vr_i = (coeffvals(1)/2) * t.^(-1/2); 
vr_o = (coeffvals_o(1)/2) * t.^(-1/2); 

vr_curve = (coeffvals(1)./r) + coeffvals(2); 
vr_o_curve = (coeffvals_o(1)./r) + coeffvals_o(2); 

yfit = p(1)*intrfc_t + p(2);

Rsq = 1 - sum((Rf - yfit).^2)/sum((Rf - mean(Rf)).^2);

% plotting result + fit 

figure('Position', [123 858 660 384]); 

% data Rf vs Ro 
plot(Ro,Rf,'-o','LineWidth',1,'MarkerSize',8)
hold on

% linear fit 
x1 = linspace(0,1.1*Ro(end)); 
y1 = polyval(p,x1); 
plot(x1,y1,'--','LineWidth',1)

% location of fit intercept = R_onset
x2 = Ronset*ones(1,100); 
y2 = linspace(-1,0.5*Rf(end),100); 
plot(x2,y2,'--','LineWidth',3)

xlabel('Furthest extent of inner fluid $R_o$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('Average finger length $R_f$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*Ro(end))])
ylim([0,ceil(1.1*(Rf(end)))]) % Rf = avg finger length = Ro - Ri 

legend('Data','Linear fit','$R_{onset}$','FontSize', font_size,'Interpreter','latex','Location','northwest')

title(['Onset radius $R_{onset}=$ ' num2str(Ronset) ' mm'],'FontSize', font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);
hold off

%%

%{
% structure of linear fit will be: y = p(1)*x + p(2)

% test FFT & get lambda function on single frame 

% apply FFT and get lambda
k_seg0 = 9; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
k_segf = 300;
[lambda_c,lambda_err,lambda_m,k,P1] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf);

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 


% figure;
% k_seg0 = 7; 
% plot(k(k_seg0:k_segf),P1(k_seg0:k_segf))
% title('entire FFT spectrum')


%% 6- getting Ri and finger length Lf 

[Ri,Ro,Rf,locs,v_locs,wids] = getFingerLength(R/pixelTomm,intrfc_t,intrfc_r,lambda_m);

avg_dist_pks = rad2deg(mean(locs(2:end)-locs(1:end-1)))
avg_dist_vlys = rad2deg(mean(v_locs(2:end)-v_locs(1:end-1)))

%}

%% 7- Process & analyze all frames 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%% FINAL SECTION %%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


datetime(now,'ConvertFrom','datenum')

f0_idx = 80; % index in directory of initial frame 
fi_start_idx = 200; % index of first frame to analyze 
fi_end_idx = 700; % index of last frame to analyze 
df = 5;

% wavelength data matrix
expData = zeros(length(fi_start_idx:df:fi_end_idx),2);
% output data structure:
% [time [ms], <R_interface> [mm]] 

i = 0; 

% loop through every df frame indices (in directory) in expt, fi = frame index
for fi = fi_start_idx:df:fi_end_idx 
    
    disp(fi);
    i = i+1; % keeping track of which loop it is (needed for saving) 
    
    exptTime = (fi - f0_idx)*frameT; 

    % loading image in frame i (fi = frame index in directory) 
    f_name = dir0s(fi).name; % name of frame inside expt directory
    f_path = strcat(dataDirPath,'/', f_name); % total path of frame
    img = im2single(imread(f_path));
    
    % dividing image i by background [imgd]
    imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values
    
    % cropping 
    imgc = cropImg(imgd,x_center,y_center,R);

    % unwrapping to circular 
    imP = unwrapToCircular(imgc,R,rMin);

    % binarize & smooth image
    [imPt, Iblur] = processImg(imP,thresh);

    % find interface [note this will plot contour result]
    [intrfc_t,intrfc_r] = findInterface(Iblur,R,rMin,pixelTomm);

    R_int = mean(intrfc_r);

    % plot altogether (image processing until interface)
    close all 
    figure('Position',[62 268 946 1032]); % [width heigh x_position y_position]
    plotAllTogether2_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r,R/pixelTomm);
    exportgraphics(gcf,sprintf([dataDirPath,dirIntrfc,'interfaceFig_fi',num2str(fi),'_time',num2str(exptTime),'ms.tif']),'Resolution',350);

    %{
    % apply FFT and get lambda
    [lambda_c,lambda_err,lambda_m,~,~] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf);
    exportgraphics(gcf,sprintf([dataDirPath,dirWvlngt,'wavelengthFig_fi',num2str(fi),'_time',num2str(exptTime),'ms.tif']))
    
    % get Ri and finger length Lf from interface peaks & valleys 
    [Ri,Ro,~,locs,v_locs,~] = getFingerLength(R/pixelTomm,intrfc_t,intrfc_r,lambda_m);
    exportgraphics(gcf,sprintf([dataDirPath,dirLf,'fingerLengthFig_fi',num2str(fi),'_time',num2str(exptTime),'ms.tif']),'Resolution',200)
    
    locs_timeseries(1:length(locs),i) = locs; 
    v_locs_timeseries(1:length(v_locs),i) = v_locs; 
    %} 

    % saving data to matrix to be exported eventually 
    expData(i,1) = exptTime;
    expData(i,2) = R_int; 
end

% saving analysis results for wavelength & finger length for each timestamp
% in a csv file (directory for experiment analysis folder) 
writematrix(expData,[dataDirPath,dirAnalysis,'expData.csv'])

disp('for loop done');

datetime(now,'ConvertFrom','datenum')


%% Plotting & saving other results: 

t = expData(1:81,1)*1e-3; % [s] (original data saved is in ms) 
R_int = expData(1:81,2); % [mm]

%%%%%%%%%%%%%%%%%%%%

% 1- plot R (average interface radial) vs. time 

figure('Position', [123 858 660 384]); 

font_size = 16; 

plot(t,R_int,'-o','linewidth',1)


xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Distance from inlet [mm]','Interpreter','latex','FontSize', font_size)

xlim([0,ceil(1.1*t(end))])
ylim([0,ceil(1.1*R_int(end))])

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'R_interface_vs_time.tif'],'Resolution',200)



%% 2- plot vr = dR/dt vs t 


% fit Ro vs. t to a*x^(1/2) +c  (bc r ~ t^(1/2))

ft = fittype('a * x^(1/2) +c'); % fit Ro & Ri vs. time to functional form 

ft_int = fit(t,R_int,ft,'StartPoint',[1 0]);

coeffvals = coeffvalues(ft_int);

% dr/dt = (a/2) * x^(-1/2) (functional form) 

vr = (coeffvals(1)/2) * t.^(-1/2); 

figure('Position', [123 858 660 384]); 

plot(t,vr,'-o')

xlabel('Time [s]','Interpreter','latex','FontSize', font_size)
ylabel('Radial Velocity [mm/s]','Interpreter','latex','FontSize', font_size)

% xlim([0,ceil(1.1*t(end))])
% ylim([0,ceil(1.1*vr_o(end))])

title('Fit: $r(t) = at^{1/2} +c$, $v_r(t) = a/2t^{1/2}$','Interpreter','latex','FontSize', font_size)

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'vr_vs_time.tif'],'Resolution',200)



%% 8- plot vr vs. r 

%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
omega_deg = 23.18; % [deg]
omega_deg_err = 4.62; 

Ronset = 20.752; % [mm] onset radius of NO SHEAR CASE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

omega = deg2rad(omega_deg); % rad/s
omega_err = deg2rad(omega_deg_err);

figure('Position', [123 858 660 384]); 


% plotting v_r 
plot(R_int,vr,'-o','linewidth',1)
hold on 

% plotting v_t 
vt = R_int * omega; 
vt_err = R_int * omega_err; 

errorbar(R_int,vt,vt_err,'-^','linewidth',1)

% plotting onset of NO SHEAR case
x2 = Ronset*ones(1,100); 
y2 = linspace(-1,40,100); 
plot(x2,y2,'--','LineWidth',2)


% extrapolating velocity curves backwards in radius 
ft2 = fittype('a / x +c');

r = linspace(0,60,100);

ft_i = fit(R_int,vr,ft2,'StartPoint',[1 0]);
coeffvals = coeffvalues(ft_i);

vr_curve = (coeffvals(1)./r) + coeffvals(2); 


% plotting them
alpha_val = 0.5; % to make solid lines more transparent 
line_width = 1.5; 

% color matrix = [x y z alpha], where x y z are the 3-elements of RGB
% triplet
% matlab default colors https://www.mathworks.com/help/matlab/creating_plots/specify-plot-colors.html

plot(r,vr_curve,'-','Color',[0 0.4470 0.7410 alpha_val],'linewidth',line_width) % matching color to the default matlab color order - blue
%plot(r,vr_o_curve,'-','Color',[0.8500 0.3250 0.0980 alpha_val],'linewidth',line_width) % orange

vt_curve = omega * r; 

plot(r,vt_curve,'-','Color',[0.9290 0.6940 0.1250 alpha_val],'linewidth',line_width) % yellow 
%plot(r,vt_o_curve,'-','Color',[0.4940 0.1840 0.5560 alpha_val],'linewidth',line_width) % purple


xlabel('Radius $r$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Velocity $v$ [mm/s]','Interpreter','latex','FontSize', font_size)

% xlim([0,ceil(1.1*t(end))])
ylim([0,35])

legend('$v_r$','$v_{\theta}$','$R_{onset}$ (no-shear)','FontSize', font_size,'Interpreter','latex','Location','best')

title('Exp8-1, stable','FontSize', font_size,'Interpreter','latex')


set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

exportgraphics(gcf,[dataDirPath,dirAnalysis,'v_vs_r.tif'],'Resolution',200)




%% saving workspace variables (for reproducibility) 

save([dataDirPath,dirAnalysis,'matlab_analysis_exp8-8_062822.mat'])

