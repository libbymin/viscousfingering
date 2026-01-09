%
% Created on 10.27.21 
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


%{
% expt 4-4 (for now) 

% % loading backgrund image
% background = imread('/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/set 4 - O6 250cP I7 25cP/exp4-4 - 102521 - O6_I7_5fps_b406um_2.5mLmin_noShear/exp4-4 - 102521 - O6_I7_5fps_b406um_2.5mLmin_noShear-238.tif');
% 
% figure; 
% imshow(background); 
% 
% %%
% 
% % loading finger image
% img = imread('/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/set 4 - O6 250cP I7 25cP/exp4-4 - 102521 - O6_I7_5fps_b406um_2.5mLmin_noShear/exp4-4 - 102521 - O6_I7_5fps_b406um_2.5mLmin_noShear-382.tif');
% 
% figure; 
% imshow(img); 

% %% dividing by background 
% 
% imgd = img./(background*0.01); 
% figure; 
% imshow(imgd)
%}

%% loading image after having divided by background

imgd = imread('/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/analysis results/4-8/4-8_divided_background123_frame343.tif'); 
figure; 
% imshow(imgd*0.2)
% imgd = imgd*0.2; 


%% cropping 

pixelTomm = 16; 

% change these parameters 
x_center = 1602;
y_center = 1266; 
R = 750; % pixels (this R is set to be a little bigger than radius of circle encircling pattern -- it sets the region that will get unwrapped so i just want it to encompass the interface)

% cropped image will be a square; xmin & ymin are the bottom left
% coordinates of the cropped image 
xmin = x_center - R; 
ymin = y_center - R; 

imgc = imcrop(imgd,[xmin ymin R*2 R*2]); % [xmin ymin width height]
figure; 
imshow(imgc)

%% unwrapping to circular 

% Using this function: (got it from MATLAB file exchange)
% imP = ImToPolar (imR, rMin, rMax, M, N)
% ImToPolar converts rectangular image to polar form. The output image is 
% an MxN image with M points along the r axis and N points along the theta
% axis. The origin of the image is assumed to be at the center of the given
% image. The image is assumed to be grayscale.
% Bilinear interpolation is used to interpolate between points not exactly
% in the image.

rMin = 0.6; % I don't need the entire image in polar coordinates -- only the area around the interface & this slows down computation time
rMax = 1;   % bc/ the interface is already so close to the edge of cropped image

R_mm = R/pixelTomm; % 1 mm = 16 pixels (or whatever conversion factor)

rMin_mm = rMin*R_mm; % [mm] 
rMax_mm = R_mm; % [mm]

% takes a very long time, but this is the highest resolution I can get
% since it does zero reduction to size of Cartesian image
M = R; 
N = round(2*pi*R); 

% do the following if image intensity values aren't already normalized: 
% imgc_norm = double(imgc)/255.0; 
% imP = ImToPolar(imgc_norm, rMin, rMax, M, N);

imgc(imgc > 1) = 1; 
imP = ImToPolar(imgc,rMin,rMax,M,N); 

figure;
imP = imP';
imshow(imP)
set(gca,'YDir','normal')

%% binarizing using thresholding 

imPt = imP;

thresh = 0.225; 
imPt(imP<thresh) = 0; 
imPt(imP>=thresh) = 1; 
figure; 
imshow(imPt)
set(gca,'YDir','normal')

%% smoothing using gaussian filter 

Iblur = imgaussfilt(imPt,2); 
figure; 
imshow(Iblur)
set(gca,'YDir','normal')

%% cropping out waste tube

xstart = 2773;
xend = 2883; 
%Iblur(:,xstart:xend) = [];

figure; 
imshow(Iblur)
set(gca,'YDir','normal')

%% finding interface 

n = size(Iblur,1); % number of rows in image matrix 
m = size(Iblur,2); % number of columns in image matrix 

v = [0.05,0.05]; % this means get the contours at only one level

rcoor = linspace(rMin_mm,rMax_mm,M); 
tcoor1 = linspace(0,2*pi,N); 

% cropping out tube part from theta linspace 
tcoor = tcoor1; 
%tcoor(xstart:xend) = []; 

[theta,r] = meshgrid(tcoor,rcoor); 

cc = contour(theta,r,Iblur,v);

% since i get more than one contour at the 0.05 level, i want to choose the
% largest one, which typically is the first... (have yet to find a case
% where it's not)
vertices = find(cc(1,:) == 0.05); % if it's a value of concentration it's bounded by 0&1
vals = cc(2,vertices);

intrfc_t = cc(1,2:vals(1)+1); % theta coordinates of interface (t for theta)
intrfc_r = cc(2,2:vals(1)+1); 

%% plotting altogether 

figure; 
subplot(4,1,1); % original unwrapped
imshow(imP)
set(gca,'YDir','normal')
title('original')

subplot(4,1,2); % binarized 
imshow(imPt)
set(gca,'YDir','normal')
title('binarized')

subplot(4,1,3); % blurred 
imshow(Iblur); 
set(gca,'YDir','normal')
title('blurred')

subplot(4,1,4); % interface
%cc = contour(theta,r,Iblur,v);
plot(intrfc_t,intrfc_r,'LineWidth',1)
title('interface')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')


%% applying FFT to interface (countour) 

% 1- plot contour to make sure it looks good 
% 
% intrfc_x = cc(1,2:end); % x coordinates of interface 
% intrfc_y = cc(2,2:end); 

figure('position', [70 800 1400 200]); plot(intrfc_t,intrfc_r,'.')
% [xmin ymin width height]

if floor(length(intrfc_r)/2) ~= length(intrfc_r)/2
    intrfc_t = intrfc_t(1:end-1); 
    intrfc_r = intrfc_r(1:end-1); % removing last data point from spectrum if it's odd 
end 

% renamed inty_t to intrfc_y

% 2- perform FFT & choose segment of k to find fit 
N = length(intrfc_r); % number of points in my array/length of signal
T = 2*pi/N; % period     % changed from "L_plot/N"
Fs = 1/T; 

inty_fft = fft(intrfc_r); 

P2 = abs(inty_fft/N); % two-sided spectrum 
P1 = P2(1:N/2+1); % single-sided spectrum P1 based on P2 and even-valued signal length
P1(2:end-1) = 2*P1(2:end-1);

k = Fs*(0:(N/2))/N;
figure; plot(k,P1,'o-'); % plotting entire spectrum 

%% 3- choose a segment of PSD that would give a good gaussian fit 

%%%%%%%%%% change me! -- this range for indices, not k values 
k_seg0 = 2; 
k_segf = 300; 
%%%%%%%%%% 

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 

% perform gaussian fit on segment & plot result 
psd_fit = fit(k_seg',P1_seg','gauss1'); 
figure('position', [70 800 1130 460]); 
plot(psd_fit,k_seg,P1_seg,'o')

% getting k_c (mean of gaussian) from fit
fit_coeffs = coeffvalues(psd_fit);
k_c = fit_coeffs(2); 
sigma_k = fit_coeffs(3)/sqrt(2); % definition of gaussian is different from matlab fit function 

% getting bounds on fit results (& taking average of lower & upper) 
bounds = confint(psd_fit); 
kc_err = max((k_c - bounds(1,2)),(bounds(2,2) - k_c)); % uncertainty on k
sigmak_err = max((fit_coeffs(3) - bounds(1,3)), (bounds(2,3) - fit_coeffs(3))); % uncertainty on sigma 

% getting lambda 
lambda_c = 1/k_c; 
sigma_lam = 1/sigma_k; 

% uncertainty on on lambda 
lambda_err = lambda_c*kc_err/k_c; 
sigma_lam_err = sigma_lam*sigmak_err/sigma_k; 

% title(['\lambda_c = 1/k_c = ' num2str(lambda_c) '\pm' num2str(lambda_err) ', \sigma = '...
%       num2str(sigma_lam) '\pm' num2str(sigma_lam_err)])

  
xlabel('$k$','FontSize', 24,'Interpreter','latex')
ylabel('Intensity','FontSize', 24,'Interpreter','latex')
set(gca,'TickLabelInterpreter','latex','FontSize', 24)
legend('Data','Gaussian fit to peak')
  

%% finding peaks & valleys 

intrfc = sortrows([intrfc_t' intrfc_r']);

x_unique = unique(intrfc_t); 
intrfc_unique = zeros(length(x_unique),2); 

for i = 1:length(x_unique)
   ys = intrfc(intrfc(:,1) == x_unique(i),2);
   intrfc_unique(i,1) = x_unique(i); 
   intrfc_unique(i,2) = ys(1); 
end


%%

minProm = 1.5; 
thresh = 0; 
minHeight = 4; 
minDis = 0.1; 
minWid = 0.002; 

% finding peaks 
[pks,locs,widths,proms] = findpeaks(intrfc_unique(:,2),intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ... 
                                    'MinPeakHeight',minHeight, ... 
                                    'MinPeakDistance', minDis, ... 
                                    'MinPeakWidth',minWid, ...
                                    'Annotate','extents');

%%

% wanna raise the data by the minimum so that findpeaks works on positive
% data (won't work on stictly negative data otherwise) 
offset = abs(min(-intrfc_unique(:,2)));

figure; 
plot(intrfc_unique(:,1),-intrfc_unique(:,2)+offset,'o')
hold on 

                                
% finding valleys by inversing interface (then adding offset to make values
% positive) 
[vlys,v_locs,] = findpeaks(-intrfc_unique(:,2)+offset,intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ...
                                    'MinPeakHeight',minHeight, ...
                                    'MinPeakDistance', minDis, ...
                                    'MinPeakWidth',minWid, ...
                                    'Annotate','extents');

scatter(v_locs,vlys,'filled')

% changing the offset back 
vlys = -1*(vlys-offset); 
                                
%% plotting interface + peaks & vallyes

figure('position', [70 800 1400 300]);
font_size = 18; 

% plotting contour 
plot(intrfc_t,intrfc_r,'LineWidth',1,'Color','k')
hold on 
% plotting peaks 
scatter(locs,pks,'filled')
scatter(v_locs,vlys,'filled')
% plotting finger lengths (prominences) 
%plot([locs locs]', [pks-proms pks]','b','LineWidth',1)


xlabel('$\theta$ [rad]','Interpreter','latex','FontSize',font_size)
ylabel('$r$ [mm]','Interpreter','latex','FontSize',font_size)
set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'},'FontSize',font_size)
ylim([25 55])
set(gca,'TickLabelInterpreter','latex')



title(['\rm\lambda = ' num2str(round(lambda_c,2)) '\pm' num2str(round(lambda_err,2)) ' [rad], Average prominence = '...
       num2str(round(mean(proms),2)) 'mm']) % the "\rm" in the beginning of the string is to make title not bold (default)

legend('interface','peaks','prominences',...
       'location','South','FontSize',font_size,'Orientation','horizontal')
   
   
%% unwrapping back to circular 

intrfc_x = intrfc_r .* cos(intrfc_t); 
intrfc_y = intrfc_r .* sin(intrfc_t); 

pks_x = pks .* cos(locs); 
pks_y = pks .* sin(locs); 

figure('position', [70 800 800 800]);
plot(intrfc_x,intrfc_y)
hold on 
scatter(pks_x,pks_y,'filled')


% fitting peaks to circle 
[xc,yc,R,~] = circfit(pks_x,pks_y);

theta_plot = linspace(0,2*pi,100); 
x_plot = R * cos(theta_plot); 
y_plot = R * sin(theta_plot); 
plot(x_plot,y_plot)





%% attempting to write my own fit function 


% fun = @(x,xdata)(xdata(:,1)-x(1))^2 + (xdata(:,2)-x(2))^2 - x(3)^3; 
% % starting point x0
% x0 = [0 0 40]; 
% x = lsqcurvefit(fun,x0,pks_x,pks_y)


%%



