function [fis,ts,Rs,intrfc_ts,intrfc_rs,intrfc_t2s,intrfc_r2s,Ris,Ros,Rfs,Rf_errs,lamcs,lamerrs] = ... 
         processAndAnalyzeInterfaceAllFrames(rMin,defectRanges,fi_start,fi_end,df,f0_idx,d,innerDyed,expt,dataDirPath,dir0s,PLOT,SAVE)


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Written by Samar on 06.27.23 to migrate from script to function 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[~, ~, dirProsIntrfc, dirAnaIntrfc, ~,~,dirMATLAB] = getSubDirectories(expt);

% load background data 
bkrndData_path = [dataDirPath,dirMATLAB,'bkrndData.mat'];
load(bkrndData_path,'frameT','bkrnd','f_bkrnd_idx','brightnessFactor','pixelTomm');

% load centroid data
% file: centroid_data.mat: 'centroid_data','fics','x_c','y_c','innerDyed'
% centroid_data = [fi, x_centroid, y_centroid, radius]
centroidData_path = [dataDirPath,dirMATLAB,'centroid_data.mat'];
load(centroidData_path,'x_c','y_c')

% xc = centroid_data(:,2) / pixelTomm; 
% yc = centroid_data(:,3) / pixelTomm;

x_center = x_c; % x-coordinate of center 
y_center = y_c; % y-coordinate of center 

% top left corner of cropped region coordinates 
xmin = x_c - d/2; 
ymin = y_c - d/2; 

% just in case needed... 
f_thresh = 2000;

% processing paramters for early frames 
thresh = 0.5; 
f_bkrnd_idx_early = f_bkrnd_idx; 
d_early = d; 
thresh_early = thresh; 

% processing parameters for later frames 
f_bkrnd_idx_late = 40; 
d_late = 4400; 
thresh_late = 0.37; 

% parameters for FFT fit 
k_seg0 = 7; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
k_segf = 300;

% data to save to export later 
fis = zeros(size(fi_start:df:fi_end));
ts = zeros(size(fis)); 
Rs = zeros(size(fis)); 

Ris = zeros(size(fis));
Ros = zeros(size(fis));
Rfs = zeros(size(fis));
Rf_errs = zeros(size(fis));
lamcs = zeros(size(fis));
lamerrs = zeros(size(fis));

% initializing cell arrays that will absorb / save interface data 
% each interface position data will be stored in cell array i corresponding
% to frame fi (= fis(i)) 

% interface data for theta / r BEFORE defect removal 
intrfc_ts = cell(length(fis),1);
intrfc_rs = cell(length(fis),1);

% interface data for theta / r AFTER defects are removed 
intrfc_t2s = cell(length(fis),1);
intrfc_r2s = cell(length(fis),1);

i = 0; 

tic
disp('starting for loop');
disp(datetime("now"))

% loop through every df frame indices (in directory) in expt, fi = frame index
for fi = fi_start:df:fi_end 
    
    disp(fi);
    i = i+1; % keeping track of which loop it is (needed for saving) 
    
    fis(i) = fi; 
    ti = (fi - f0_idx) * frameT * 1e-3; % [s] factor of 1e-3 to convert from ms to s 
    %ti = (fi - f0_idx) * frameT; % [ms] 
    
    ts(i) = ti; 

    % loading image in frame i (fi = frame index in directory)
    f_name = dir0s(fi).name; % name of frame inside expt directory
    f_path = strcat(dataDirPath,'/', f_name); % total path of frame
    img = im2single(imread(f_path));
    
    if fi < f_thresh    
        f_bkrnd_idx = f_bkrnd_idx_early; 
        d = d_early; 
        thresh = thresh_early; 
    else
        f_bkrnd_idx = f_bkrnd_idx_late; 
        d = d_late; 
        thresh = thresh_late; 
    end
    
    % dividing image i by background [imgd]
    %bkrnd = get_bkrnd_img(f_bkrnd_idx,dataDirPath,dir0s);
    imgd = img./bkrnd*brightnessFactor; % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values

    % cropping
    R = round(d/2); 
    Rs(i) = R; 

    %%%%%%%%%%%%%%%% Change to code on 08.09.23 %%%%%%%%%%%%%%%%
    [x_center,y_center,~,~] = findExptCentroid(imgd,xmin,ymin,d,innerDyed,0);
    imgc = cropImg(imgd,x_center,y_center,R);
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % processing
    if innerDyed == 1
        imgcb = imbinarize(abs(1-imgc));
        Iblur4 = abs(1-imgcb);
       % Iblur4 = imbinarize(abs(1-imgc));
    else
        Iblur4 = processImg2(imgc,thresh);
    end

    % unwrapping to circular
    imP = unwrapToCircular(single(Iblur4),R,rMin);

    % find interface [note this will plot contour result]
    [intrfc_t,intrfc_r] = findInterface(imP,R,rMin,pixelTomm);

    % remove data around defects
    [intrfc_t2, intrfc_r2] = removeDefectData(intrfc_t,intrfc_r,defectRanges);

    % storing processed data (interfaces before & after removing defects)
    intrfc_ts{i} = intrfc_t;
    intrfc_rs{i} = intrfc_r;

    % interface data for theta / r AFTER defects are removed
    intrfc_t2s{i} = intrfc_t2;
    intrfc_r2s{i} = intrfc_r2;

    % find wavelength
    [lambda_c,lambda_err,~,~,~] = applyFFTgetLambda(intrfc_t2,intrfc_r2,k_seg0,k_segf,expt,fi,0);

    % get Ri and finger length Rf from interface peaks & valleys 
    minProm = 0.3;
    [Ri,Ro,Rf,Rf_err,~,~,~] = getFingerLength((R/pixelTomm),intrfc_t2,intrfc_r2,lambda_c,defectRanges,fi,ti,lambda_c,lambda_err,minProm,expt,dataDirPath,SAVE,PLOT);
    %exportgraphics(gcf,sprintf([dataDirPath,dirLf,'fingerLengthFig_fi',num2str(fi),'_t',num2str(t),'s.tif']),'Resolution',200)

    Ris(i) = Ri; 
    Ros(i) = Ro; 
    Rfs(i) = Rf; 
    Rf_errs(i) = Rf_err; 
    lamcs(i) = rad2deg(lambda_c);
    lamerrs(i) = rad2deg(lambda_err);

    if PLOT == 1
        % plot altogether (image processing until interface)
        %close all
        h1 = figure('Position',[150 50 946 1032],'Visible','off'); % [width heigh x_position y_position]
        %plotAllTogether2_allFrames(fi,f_name,imgc,imM,imP,intrfc_t,intrfc_r,R/pixelTomm);
        plotAllTogether2_allFrames(fi,f_name,imgc,x_center,y_center,Iblur4,imP,intrfc_t,intrfc_r,R/pixelTomm);
        if SAVE == 1
            exportgraphics(h1,sprintf([dataDirPath,dirProsIntrfc,'interfaceFig_fi',num2str(fi),'_time',num2str(ti),'s.tif']),'Resolution',350);
        end 

%         % plot interface with defects removed
%         plotInterfaceNoDefects(R/pixelTomm,intrfc_t,intrfc_r,defectRanges,intrfc_t2,intrfc_r2,fi,ti,circularity)
%         if SAVE == 1
%             exportgraphics(gcf,sprintf([dataDirPath,dirAnaIntrfc,'analyzedInterface_fi',num2str(fi),'_time',num2str(ti),'s.tif']),'Resolution',350);
%         end
    end 

end

disp('for loop done');
toc 
disp(datetime(now,'ConvertFrom','datenum'));

if SAVE == 1
    save([dataDirPath,dirMATLAB,'interface_data.mat'],'fis','ts',...
        'Rs','intrfc_ts','intrfc_rs','intrfc_t2s','intrfc_r2s', ...
        'defectRanges','pixelTomm','f0_idx','R','rMin')
end

end 
