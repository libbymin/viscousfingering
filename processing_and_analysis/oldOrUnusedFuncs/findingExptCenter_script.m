%
% Created on 08.04.22
%
% findingExptCenter.m using circularity of interface pattern as a metric to
% identify experiment center 
%
%
% %%file to visualize intensity profile in 3D (possibly thru time) 
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% i loaded .m analysis file for expt 8-3 (no fingering) 
% assuming i have run sections 1-4 thru analysis code, so i have a "test"
% frame fi on which to test code 



%%%%%%%%%% COPIED FROM wavelength_onset_all_frames.m


%% 1- Setting directory & path for data then sorting it 

currentFolder = '/Users/Samar/Dropbox/Documents/UChicago/Research/Viscous fingering shear/MATLAB/wavelength_analysis/';
addpath('natsortfiles');

% to go to currentFolder: cd(currentFolder)
% to go to data directory: cd(dataDirPath)

% setting path for data directory 
%dataDirPath = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-1_040522_rs0_5mLmin_150steps_1600usDelay_1fe75ms';
dataDirPath = '/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms';

dir0 =  dir(dataDirPath); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); % sorted data directory temporally (i downloaded this exchange file from internet) so that it's sorted like 1, 2, 3, as opposed to 1,10,11, ... 

% to select the first file from directory: 
%dir0s(1).name % this output is a string 

% analysis directory 
dirAnalysis = '/exp8-3 - processing & analysis/';
dirCentroid = '/exp8-3 - processing & analysis/centroid/';
dirIntrfc = '/exp8-3 - processing & analysis/interface/';
dirWvlngt = '/exp8-3 - processing & analysis/wavelength/';
dirLf = '/exp8-3 - processing & analysis/finger length/';


%% 2- Loading background image & one arbitrary late-stage image then dividing by background (adjust brightness factor if necessary)

% background filename from direct path
%bkrnd_filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144923-0.tiff';
%filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144955-340.tiff';

f_bkrnd_idx = 4; 

% background filename from directory path 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);

% select an arbitrary late frame from directory to check brightness factor
fi = 300;  % arbitrary frame on which to test processing&analysis parameters, frame_i
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));
bkrnd = im2single(imread(bkrnd_path));


figure; 
brightnessFactor = 0.4; % scaling intensity values of image to make it more visible
imgd = imadjust(img./bkrnd*brightnessFactor); % automatically adjusting contrast after multiplying by factor to increase brightnesss
imshow(imgd); 


%% 3- set center & range (radius R) of region to crop then test image processing on a single frame

% x_center = 3000;
% y_center = 2400;
% R = 700;

fi = 64;
xmin = 2500; % x-coordinate of bottom left corner square region to be cropped out 
ymin = 1700; % y-coordinate of top left corner of square region to be cropped out 
d = 1000; % square region width 


% loading image in frame i [img]
f_name = dir0s(fi).name; % name of frame inside expt directory
f_path = strcat(dataDirPath,'/', f_name); % total path of frame
img = im2single(imread(f_path));
figure; 
imshow(img)


% dividing image i by background [imgd]
imgd = img./bkrnd*0.4;

% cropping
% imgc = cropImg(imgd,x_center,y_center,R);

% cropped image will be a square; xmin & ymin are the bottom left
% coordinates of the cropped image 
imgc = imcrop(imgd,[xmin ymin R*2 R*2]); % [xmin ymin width height]
figure; 
imshow(imgc)

% adjusting contrast
imga = imadjust(imgc);

% binarize & smooth image
thresh = 0.4196;
[imPt, Iblur] = processImg(imga,thresh);


Iblur2 = imclearborder(Iblur);
figure; 
% imshow(Iblur2)

Iblur3 = imfill(Iblur2,'holes');
imshow(Iblur3)


%% 4- plot closest circle & its circularity


%s = regionprops(imga,'Centroid','Circularity','MajorAxisLength','MinorAxisLength');
s = regionprops(Iblur3,'Centroid','Circularity','MajorAxisLength','MinorAxisLength');
r_major = s.MajorAxisLength; 
r_minor = s.MinorAxisLength; 

centroid = cat(1,s.Centroid);
radius = r_major/2; 
figure; 
imshow(imgc)
hold on 
plot(centroid(1),centroid(2),'ro','LineWidth',2)
viscircles(centroid,radius);
hold off

title(['(x,y)_{centroid} = (' num2str(centroid(1)) ', ' num2str(centroid(2)) ')'])


% Plotting circle & centroid on original image

figure; 
imshow(imgd); 
hold on 
global_centroid = centroid + [xmin ymin];
plot(global_centroid(1),global_centroid(2),'ro','LineWidth',2)
viscircles(global_centroid,radius);
hold off

title(['(x,y)_{centroid} = (' num2str(global_centroid(1)) ', ' num2str(global_centroid(2)) ')'])


saveas(gcf,[dataDirPath,dirCentroid,'centroid_fi_' num2str(fi) '.tif'])


%{


%% find contour

% xcoor = Iblur(1,:);
% ycoor = Iblur(:,1);

xcoor = Iblur3(1,:);
ycoor = Iblur3(:,1);

[X,Y] = meshgrid(xcoor,ycoor);

v = [1,1]; % this means get the contours at only one level

cc = contour(Iblur,v);

vertices = cc(1,:) == v(1); % if it's a value of concentration it's bounded by 0&1
vals = cc(2,vertices);

vals_max_idx = find(cc(2,:) == max(vals));

intrfc_x = cc(1,vals_max_idx+1:vals_max_idx+max(vals)); % theta coordinates of interface (t for theta)
intrfc_y = cc(2,vals_max_idx+1:vals_max_idx+max(vals)); 

figure; 
plot(intrfc_x,intrfc_y)

%%



figure; 
%imshowpair(imga,Iblur,'montage')
imshow(Iblur)

hold on 
plot(intrfc_x,intrfc_y)
hold off

%%


n = size(img,1); % number of rows in image matrix 
m = size(img,2); % number of columns in image matrix 

v = [0.05,0.05]; % this means get the contours at only one level


%%





stats = regionprops('table',Iblur3,'Centroid','Circularity',...
    'MajorAxisLength','MinorAxisLength');
centers = stats.Centroid;
diameters = mean([stats.MajorAxisLength stats.MinorAxisLength],2);
radii = diameters/2;
circularity = stats.Circularity; 

figure; 
imshow(Iblur3)
hold on
viscircles(centers,radii);
hold off


%%
% binarize & smooth image

r_defect = 2;
SE = strel("disk",r_defect);
Ind = imclose(imgc,SE); % Ind = image with no defects. Uses imerode to get rid of defects of size r_defect [pixels]

%%


cc = bwconncomp(imgc);
numPixels = cellfun(@numel,cc.PixelIdxList);
[biggest,idx] = max(numPixels);







%%

%thresh = 0.46; 
thresh = 0.45; 
[imPt, Iblur] = processImg(BW,thresh);
figure; 
imshowpair(imgc,Iblur,'montage')


%%

% find interface [note this will plot contour result]
%[intrfc_t,intrfc_r] = findInterface(Iblur,R,rMin,pixelTomm);

% plot altogether (image processing until interface)
figure('Position',[62 268 946 1032]); % [width heigh x_position y_position]
plotAllTogether2_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r,R/pixelTomm);


%%

%%%%%%%%%%%%% new code for plotting binarized expt + centroid + best
%%%%%%%%%%%%% enclosing circle

% regionprops: measure properties of connected image regions (area,
% centroid, circularity, etc) -- v useful stuff 
% https://www.mathworks.com/help/images/ref/regionprops.html


% this function is helpful for identifying bubbles / other circular objects
% https://www.mathworks.com/help/images/detect-and-measure-circular-objects-in-an-image.html

% some useful commands I learned: 


figure; 
imshowpair(img,imgd,'montage')


%}
