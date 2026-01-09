%
% Created on 05.24.22 (copy of shear_analysis_set4.m, fka shear_analysis.m) 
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


%% loading image after having divided by background

% note: very imoprtant that it's already divided by background -- otherwise
% the lighting nonuniformity will fuck up the binarization & everything
% else 

filename = '/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/set 6 - varying flow rate/exp6-3 2.5mLmin/exp6-3_bkrndDivided_defectsRemoved.tiff';

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = imread(filename); %
img = im2single(img);
figure; 
brightnessFactor = 0.5; % scaling intensity values of image to make it more visible
imshow(img*brightnessFactor) % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values 
imgd = img*brightnessFactor; 


%% cropping 

pixelTomm = 34.94; 

% change these parameters [values from data via imagej]
d = 3372; 
x_center = 2385;
y_center = 2364;

% radius of region that will get unwrapped 
R = round((d+100)/2); % pixels (this R is set to be a little bigger than radius of circle encircling pattern -- it sets the region that will get unwrapped so i just want it to encompass the interface)

% cropped image 
imgc = cropImg(imgd,x_center,y_center,R);
figure; 
imshow(imgc)

 
%% unwrap to circular 

rMin = 0.75; % I don't need the entire image in polar coordinates -- only the area around the interface & this slows down computation time
imP = unwrapToCircular(imgc,R,rMin);


%% process image to find interface

% binarize & smooth image 
thresh = 0.30; % make this value around the intensity value difference across inner-outer fluid interface in analyzed image
[imPt, Iblur] = processImg(imP,thresh);

% crop out waste tube
%{
xstart = 2773;
xend = 2883; 
%Iblur(:,xstart:xend) = [];

figure; 
imshow(Iblur)
set(gca,'YDir','normal')
%}

% find interface [note this will plot contour result]
[intrfc_t,intrfc_r] = findInterface(Iblur,R,rMin,pixelTomm);

% plot altogether 
plotAllTogether2(imP,imPt,Iblur,intrfc_t,intrfc_r)

% plotAllTogether plots 4 subplots & plotAllTogether2 plots 5 subplots
% same input parameters for both 





%% apply FFT and get lambda 

k_seg0=2;
applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0)



%% 

figure; 
x = linspace(0,2*pi,360); 
y = sin(2*pi*x/0.1416) + mean(intrfc_r); 

plot(x,y)
hold on
plot(intrfc_t,intrfc_r)


%%

figure;
k = boundary(intrfc_t',intrfc_r',0.1);
hold on
plot(intrfc_t,intrfc_r)
plot(intrfc_t(k),intrfc_r(k),'linewidth',1)



