%
% Created on 08.24.22 (copy of wavelength_onset_all_frames_v2.m) 
%
% found this self-paced image analysis online course by matlab LIT 
% https://matlabacademy.mathworks.com/details/image-processing-onramp/imageprocessing
% 
% some useful commands I learned: 
% imageSegmenter(img); - run segmenter app 
%   https://www.mathworks.com/help/images/segment-image-using-graph-cut.html
%   https://www.mathworks.com/help/images/segment-image-using-local-graph-cut-grab-cut.html#SegmentImageUsingLocalGraphCutGrabcutInImageSegmenterExample-3
% 
%
%%%%%% Note about inputs: %%%%%%%%
% The code below needs some information specific to each experiment from
% ImageJ (or elsewhere) and for the sake of making things reproducible, I
% keep track of it all in csv/excel spreadsheets saved in folder
% "Research/Viscous fingering shear/Results"
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% 1- Setting directory & path for data then sorting it 

%%%%%%%%%%%%%%%%%%%%%%%% setting path to current folder %%%%%%%%%%%%%%%%%%%%%%%%

% path if i'm on one of my mac computers 
%currentFolder = '/Users/Samar/Dropbox/Viscous fingering shear/MATLAB/wavelength_analysis/';

% path if i'm on office pc  
currentFolder = '/Administrator/Dropbox/Documents/UChicago/Research/Viscous fingering shear/MATLAB/wavelength_analysis/';



addpath('natsortfiles');


% to go to currentFolder: cd(currentFolder)
% to go to data directory: cd(dataDirPath)

%%

% Get the computer hostname or OS type
hostname = getenv('COMPUTERNAME'); % For Windows
if isempty(hostname)
    hostname = getenv('HOSTNAME'); % For macOS/Linux
end

% Determine the correct path based on the device
switch hostname
    case 'PISTACHIO' % Adjust this to your Mac's hostname
        % Path if on mac computer - pistachio
        dataDirPath = '/Volumes/Pistachio/';
    case 'GRANULAR_PC' % Adjust this to your lab PC's hostname
        % Path on grangular lab pc
        dataDirPath = 'C:/Users/Nagel Lab/Desktop/Samar/set 8 - dtheta vs q phase diagram - O4I 10/exp8-51_021423_7mLmin_130steps_1600usDelay_22fps';
    case 'LAB_MAC_DRIVE' % Adjust this for a Mac hard drive identifier
        % Path if mac hard drive
        dataDirPath = '/Volumes/Pistachio/';
    otherwise
        error('Unknown device. Please update the script with the hostname.');
end

% Confirm the chosen path
disp(['Selected data directory: ', dataDirPath]);




%%

expt = '13-1'; 

dataDir = '/Volumes/baklava/';
exptDir = 'set1-o21-i18-exposure1196/experiment01-102025-2.5mLmin-0steps-0usDelay-10fps';



dir0 =  dir([dataDir, exptDir]); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); 

%anaysisDir = fullfile(dir0, [expt, ' - analysis']);
analysisDir = fullfile([dir0, 'analysis']);

%mkdir(newDir);
%disp(['New directory created: ', newDir]);


%%




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%% setting path for data directory %%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%% path if on mac computer - pistachio
%dataDirPath = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/exp8-54_022123_7mLmin_150steps_3100usDelay_22fps';

%%%%%%%%%%%% path if mac hard drive 
%dataDirPath = '/Volumes/Pistachio/set 13 - O21_I18_b0.01''_exposure50kus/exp13-1_122824_noshear_7mLmin';
dataDirPath = '/Volumes/baklava/';

%%%%%%%%%%%% path on grangular lab pc 
%dataDirPath = 'C:/Users/Nagel Lab/Desktop/Samar/set 8 - dtheta vs q phase diagram - O4I 10/exp8-51_021423_7mLmin_130steps_1600usDelay_22fps';

%%%%%%%%%%%% path to pistachio from grangular lab pc 
%dataDirPath = 'D:\set 8 - stability phase diagram - O4I 10 and O14 I15\exp8-23_121222_7mLmin_150steps_1600usDelay_22fps';

dir0 =  dir(dataDirPath); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); % sorted data directory temporally (i downloaded this exchange file from internet) so that it's sorted like 1, 2, 3, as opposed to 1,10,11, ... 

% to select the first file from directory: 
%dir0s(1).name % this output is a string 


%% make new directories

expt = '01-01';   % <-- change as needed
dataDirPath = 'E:/set1-o21-i18-exposure1196/experiment01-102025-2.5mLmin-0steps-0usDelay-10fps';

dir0 =  dir(dataDirPath); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); % sorted data directory temporally (i downloaded this exchange file from internet) so that it's sorted like 1, 2, 3, as opposed to 1,10,11, ... 


% Define directory names
dirAnalysis    = [dataDirPath '/exp' expt ' - processing & analysis/'];
dirCentroid    = [dirAnalysis 'centroid/'];
dirProsIntrfc  = [dirAnalysis 'processed interface/'];
dirAnaIntrfc   = [dirAnalysis 'analyzed interface/'];
dirLf          = [dirAnalysis 'finger length & wavelength/'];
dirLfVarCent   = [dirAnalysis 'finger length & wavelength - variable centroid/'];
dirWvlngth     = [dirAnalysis 'fourier transform for wavelength/'];
dirMATLAB      = [dirAnalysis 'matlab data/'];

% Put all directories into a cell array
allDirs = {
    dirCentroid
    dirProsIntrfc
    dirAnaIntrfc
    dirLf
    dirLfVarCent
    dirWvlngth
    dirMATLAB
};

% Create the main directory if it doesn't exist
if ~exist(dirAnalysis, 'dir')
    mkdir(dirAnalysis);
end

% Create directories if they do not exist
for i = 1:numel(allDirs)
    if ~exist(allDirs{i}, 'dir')
        mkdir(allDirs{i});
    end
end

%% 2- Load background image & one arbitrary late-stage image then dividing by background (adjust brightness factor if necessary)

% background filename from direct path
%bkrnd_filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144923-0.tiff';
%filename = '/Volumes/Pistachio/set 8 - tau_shear - O4I 10/exp8-3_040522_noShear_5mLmin_1fe75ms/exp8-3_040522_noShear_5mLmin_1fe75ms-04052022144955-340.tiff';


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
f_bkrnd_idx = 40; 
%f0_idx = 0; % start frame of expt

% frame period (1 frame captured every x seconds = frameT in ms)
frameT = 1/20 * 1e3; %1/22 * 1e3; % [ms] 

pixelTomm = 35.5; % 1mm = x pixels in experiment 

fi = 600;  % arbitrary frame on which to test processing&analysis parameters, frame_i
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% background filename from directory path 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);

% select an arbitrary late frame from directory to check brightness factor
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));
bkrnd = im2single(imread(bkrnd_path));


brightnessFactor = 0.5; % scaling intensity values of image to make it more visible
imgd = imadjust(img./bkrnd*brightnessFactor); % automatically adjusting contrast after multiplying by factor to increase brightnesss

% Uncomment to show original (uncropped) image after background division 
%imshow(imgd); 

%save([dirMATLAB,'bkrndData.mat'],'f_bkrnd_idx','bkrnd_path','bkrnd','frameT','pixelTomm','brightnessFactor','dir0s')

% x & y coordinates of approximate center
xcent = 3000; 
ycent = 2500; 

% size of cropped region (will be width = d & height = d) 
d = 4800; 

% top left corner of cropped region coordinates 
xmin = xcent - d/2; 
ymin = ycent - d/2; 

imgc = imcrop(imgd,[xmin ymin d d]); % [xmin ymin width height]
%imgc(1261:1447,1090:1300) = 0;
figure; imshow(imgc)


% 4- Test processing on one frame 

addpath('data_processing_functions');

innerDyed = 1; % 1 if inner is dyed; 0 or anything else otherwise 

% if INNER is dyed 
Iblur4 = imbinarize(abs(1-imgc));


% if OUTER is dyed 
% binarization threshold 
%thresh = 0.5;
%Iblur4 = processImg2(imgc,thresh);

% 
% figure; 
% imshow(Iblur4)

%{
stats = regionprops('table',Iblur4,'Centroid','MajorAxisLength','MinorAxisLength');
centers = stats.Centroid;
diameters = mean([stats.MajorAxisLength stats.MinorAxisLength],2);


% choosing the larger diameter of all the possible ones it could detect bc
% usually the smaller ones chosen are bubbles / artifacts 
centroid_diam = diameters(diameters == max(diameters)); 
centroid_center = centers(diameters == max(diameters),:); 

% centroid_diam = diameters(diameters == min(diameters(diameters>1))); 
% centroid_center = centers(diameters == min(diameters(diameters>1)),:); 

radius = centroid_diam/2;


figure; imshow(Iblur4)
hold on
viscircles(centroid_center,radius);
hold off
%}


stats = regionprops('table', Iblur4, 'Centroid','Circularity', 'MajorAxisLength', 'MinorAxisLength');
centers = stats.Centroid;
diameters = mean([stats.MajorAxisLength stats.MinorAxisLength], 2);

% Select circles above a thershold size 
inletSizeApprox = 150; 
selected_indices = find(diameters > inletSizeApprox);

% Extract information for the chosen circles
centroid_diams = diameters(selected_indices);
centroid_centers = centers(selected_indices, :);
centroid_centrality = sum(abs(centroid_centers - d/2), 2); 

centroid_idx = find(centroid_centrality == min(centroid_centrality));

radius = centroid_diams(centroid_idx)/2; 
centroid_center = centroid_centers(centroid_idx,:); 

figure; imshow(Iblur4);
hold on
viscircles(centroid_center,radius);
hold off











