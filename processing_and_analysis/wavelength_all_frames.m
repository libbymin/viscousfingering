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
dirWvlngt = '/exp8-3 - processing & analysis/wavelength_peak/';

%% 2- Loading background image & one arbitrary late-stage image then dividing by background (adjust brightness factor if necessary)

% background filename from direct path
%bkrnd_filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144923-0.tiff';
%filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144955-340.tiff';

f_bkrnd_idx = 4; 

% background filename from directory path 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);

% select an arbitrary late frame from directory
fi = 350; 
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));
bkrnd = im2single(imread(bkrnd_path));

% index in directory of initial frame in expt (should match frame 7 in expt file indexing)
f0_idx = 11;

figure; 
brightnessFactor = 0.4; % scaling intensity values of image to make it more visible
imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values 
imshow(imgd)
title('Does brightnessFactor look good?')

%{ 
%% Playing video for a few frames after dividing by background 


figure; 

for fi = f0_idx:50:4*50+f0_idx % loop through every 50 frame indices in expt for a total of 5 loops, fi = frame index
    f_name = dir0s(fi).name; % name of frame inside expt directory
    f_path = strcat(dataDirPath,'/', f_name); % total path of frame
    img = im2single(imread(f_path));

    imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values
    imshow(imgd)
    title(['Data divided by background, frame in directory = ' num2str(fi) ' []'])

    drawnow
    %saveas(h,sprintf('FIG%d.png',n));
    pause(0.5) % unit in seconds 
end
%}


%% 3- Parameters from each expt needed for processing + analysis 


% CHANGE ME 
pixelTomm = 34.94; 

% change these parameters [values from data via imagej]
x_center = 3139; % x-coordinate of center 
y_center = 2411; % y-coordinate of center 
d = 4100; % diameter in pixels of circle enclosing inner fluid in (last) frame i want analyzed 


% NO NEED TO CHANGE ME UNLESS 
% R = radius of entire region that will get unwrapped 
%R = round((d+100)/2); % pixels (this R is set to be a little bigger than radius of circle encircling pattern -- it sets the region that will get unwrapped so i just want it to encompass the interface)
R = round(d/2);

% rMin is the smaller radius of the ring in image that will get unwrapped 
rMin = 0;

% frame period (1 frame captured every x seconds = frameT in ms)
frameT = 75; 

%% 4- Test image processing on single frame 

% here, try first and last frames I wanna do analysis for & make
% adjustments accordingly 

thresh = 0.46;

%%% WRITE SECTION FOR THRESHOLDING - find the optimal threshold by eye then do some uncertainty / bounds on error? (or do that later, after finding lambda for optimum threshold)

% is there a way to create a GUI for this process / make it interactive ?
% (instead of running the section over & over again until i find best value
% by eye...)

fi = 260; % arbitrary frame on which to test processing&analysis parameters, frame_i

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
plotAllTogether2_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r);


%% 5- Test FFT on single frame 

% setting k-bounds on segment of spectrum on which to fit peak & extract
% wavelength
k_seg0 = 25; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
k_segf = 300;

% apply FFT and get lambda
[~,~,~,k,P1] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf);


%% Image processing for multiple frames 

fi_start_idx = 250; 
fi_end_idx = 420; 
df = 10;

% wavelength data matrix
WLdata = zeros(length(fi_start_idx:df:fi_end_idx),4);
% data structure: first column is time [ms], second is wavlenegth [deg],
% third is error on lambda [deg]

i = 0; 

% loop through every df frame indices (in directory) in expt, fi = frame index
for fi = fi_start_idx:df:fi_end_idx %370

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

    % plot altogether (image processing until interface)
    close all 
    figure('Position',[62 268 946 1032]); % [width heigh x_position y_position]
    plotAllTogether2_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r);
    % exportgraphics(gcf,sprintf([dataDirPath,dirIntrfc,'interfaceFig_fi',num2str(fi),'time',num2str(exptTime),'ms.tif']),'Resolution',350);

    % apply FFT and get lambda
    k_seg0 = 23; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
    k_segf = 300;
    [lambda_c,lambda_err,lambda_m,~,~] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf);
    saveas(gcf,sprintf([dataDirPath,dirWvlngt,'wavelengthFig_fi',num2str(fi),'time',num2str(exptTime),'ms.tif']))
    
    % saving data to matrix to be exported eventually 
    WLdata(i,1) = exptTime;
    WLdata(i,2) = rad2deg(lambda_c);
    WLdata(i,3) = rad2deg(lambda_err);
    WLdata(i,4) = rad2deg(lambda_m); 

%     drawnow
%     pause(0.5) % unit in seconds
end

writematrix(WLdata,[dataDirPath,dirAnalysis,'WLdata.csv'])

%%

figure('Position', [123 858 660 384]); 

font_size = 16; 

errorbar(WLdata(:,1)/1000,WLdata(:,2),WLdata(:,3),'o')
hold on 
plot(WLdata(1:end-1,1)/1000,WLdata(1:end-1,4),'-o')

set(gca,'defaultAxesTickLabelInterpreter','latex','FontSize', font_size);
xlabel('Time [s]','FontSize', font_size)
ylabel('Wavelength [deg]','FontSize', font_size)
legend('\lambda_c','\lambda_m','FontSize', font_size,'Location','NorthWest')

saveas(gcf,[dataDirPath,dirAnalysis,'Wavelength_vs_time.tif'])
