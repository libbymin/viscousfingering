%
% Created on Thu 01.26.23 by Samar Alqatari 
%
% Decided to split up actual analysis & plotting scripts from the big for
% loop over the interface at each point in time -- moved the for loop to
% this script set as P4_measuringFingerLength.m 
%
% When I run this, takes interface data (contour at each point in time) and
% finds the peaks, valleys, measures Ri, Ro, and Rf (finger length), and
% wavelength. 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% loading necessary data if need be 

% load([dataDirPath,dirAnalysis,'bkrndData.mat']);
% load([dataDirPath,dirAnalysis,'centroid_data.mat']);
% load([dataDirPath,dirAnalysis,'interface_data.mat']);

[~, dirCentroid, ~, ~, dirLf,~,dirMATLAB] = getSubDirectories(expt);

load([dataDirPath,dirMATLAB,'bkrndData.mat']);
load([dataDirPath,dirMATLAB,'centroid_data.mat']);
load([dataDirPath,dirMATLAB,'interface_data.mat']);


%% Getting lambda for a single/arbitrary frame

addpath('analysis_functions');

fi = 500; 

intrfc_t2 = intrfc_t2s{fis == fi}; 
intrfc_r2 = intrfc_r2s{fis == fi}; 

t = ts(fis == fi); 
R = Rs(fis == fi); 


% apply FFT and get lambda
k_seg0 = 7; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
k_segf = 300;
[lambda_c,lambda_err,lambda_m,k,P1] = applyFFTgetLambda(intrfc_t2,intrfc_r2,k_seg0,k_segf,expt,fi,0);

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 


SAVE = 1; 
PLOT = 1; 
minProm = 0.3; 

if PLOT == 1
    figure('position', [0 500 1400 420]);
else
    h = figure('position', [70 500 1400 420],'Visible','off');
end

[Ri,Ro,Rf,Rf_err,locs,v_locs,proms] = getFingerLength(R/pixelTomm,intrfc_t2,intrfc_r2, ...
                                                defectRanges,fi,t,lambda_c,lambda_err,minProm, ...
                                                expt,dataDirPath,SAVE,PLOT);



%% Looping over mimProm values for a single frame

minProms = [0.15,0.17,0.20,0.21,0.22,0.23,0.25,0.27,0.3,0.32];
Rfs = zeros(size(minProms));

for i = 1:length(minProms)
    minProm = minProms(i);
    [Ri,Ro,Rf,Rf_err,locs,v_locs,proms] = getFingerLength(R/pixelTomm,intrfc_t2,intrfc_r2, ...
                                                defectRanges,fi,t,lambda_c,lambda_err,minProm, ...
                                                expt,dataDirPath,0,1);
    Rfs(i) = Rf;
end

figure('Position', [1750   800   750   450]); 
plot(minProms,Rfs,'-o','LineWidth',1.75)
title(['$f_i = $',num2str(fi)])

%% Looping over frames and finding Rf over range of minProm parameter

test_frames = 160:0:400;
minProms = [0.15,0.17,0.20,0.21,0.22,0.23,0.25,0.27,0.3,0.32];
Rfs = zeros(length(minProms),length(test_frames));

for j = 1:length(test_frames)
    fi = test_frames(j); 
    intrfc_t2 = intrfc_t2s{fis == fi};
    intrfc_r2 = intrfc_r2s{fis == fi};
    t = ts(fis == fi);
    R = Rs(fis == fi);
    for i = 1:length(minProms)
        minProm = minProms(i);
        [Ri,Ro,Rf,Rf_err,locs,v_locs,proms] = getFingerLength(R/pixelTomm,intrfc_t2,intrfc_r2, ...
            lambda_c,defectRanges,fi,t,lambda_c,lambda_err,minProm, ...
            expt,dataDirPath,0,0);
        Rfs(i,j) = Rf;
    end
end


%% Plotting results

% Set default text interpreter to LaTeX
set(groot, 'DefaultTextInterpreter', 'latex');
set(groot, 'DefaultAxesTickLabelInterpreter', 'latex');
set(groot, 'DefaultLegendInterpreter', 'latex');

% Set default font size
defaultFontSize = 16;  % Change this value to your desired font size
set(groot, 'DefaultAxesFontSize', defaultFontSize);
set(groot, 'DefaultTextFontSize', defaultFontSize);

colors = parula(size(test_frames, 2));
legend_labels = arrayfun(@num2str, test_frames, 'UniformOutput', false);

figure('Position', [1750   800   750   450]); 
for j = 1:length(test_frames)
    plot(minProms,Rfs(:,j),'-o','LineWidth',1.75,'Color',[colors(j,:) 0.7])
    hold on 
end
hold off

xlabel('minProm','Interpreter','latex')
ylabel('Rf','Interpreter','latex')
ylim([-0.1, 1.2])
legend(legend_labels,'Location','bestOutside');




%% Finding wavelength & finger length  

tic

fi_start = fis(1); 
fi_end = fis(end); 
df = fis(2)-fis(1); 


ts = zeros(size(fis)); 
Ris = zeros(size(fis));
Ros = zeros(size(fis));
Rfs = zeros(size(fis));
Rf_errs = zeros(size(fis));
lamcs = zeros(size(fis));
lamerrs = zeros(size(fis));
lamms = zeros(size(fis));


R = max(Rs); 

% df = 100; 
frames = fi_start:df:fi_end; 


% figure('position', [70 500 1400 420]);
PLOT = 0;
SAVE = 0;

if PLOT == 1
    h = figure('position', [0 500 1400 420]);
else
    h = figure('position', [70 500 1400 420],'Visible','off');
end

for i = 1:length(frames)

    fi = fis(fis == frames(i));
    disp(fi);
    idx = find(fis==fi);
    
    t = (fi - frame0) * frameT * 1e-3; % expt real time [s] (given frameT is in [ms])

    intrfc_t2 = intrfc_t2s{idx}; 
    intrfc_r2 = intrfc_r2s{idx}; 
    
    %expDirName = dir0s(fi).name; 

    % find wavelength
    [lambda_c,lambda_err,lambda_m,~,~] = applyFFTgetLambda(intrfc_t2,intrfc_r2,k_seg0,k_segf,expt,fi,0);
    %exportgraphics(gcf,sprintf([dataDirPath,dirWvlngth,'wavelengthFig_fi',num2str(fi),'_time',num2str(t),'ms.tif']))


    % get Ri and finger length Rf from interface peaks & valleys
    [Ri,Ro,Rf,Rf_err,~,~,~] = getFingerLength((R/pixelTomm),intrfc_t2,intrfc_r2,defectRanges,fi,t,lambda_c,lambda_err,minProm,expt,dataDirPath,SAVE,PLOT);
    %exportgraphics(gcf,sprintf([dataDirPath,dirLf,'fingerLengthFig_fi',num2str(fi),'_t',num2str(t),'s.tif']),'Resolution',200)

    % Save the figure to a file
    if SAVE == 1
        exportgraphics(h,sprintf([dataDirPath,dirLf,'fingerLengthFig_fi',num2str(fi),'_t',num2str(t),'s.tif']),'Resolution',200)
    end

    ts(idx) = t;
    Ris(idx) = Ri;
    Ros(idx) = Ro; 
    Rfs(idx) = Rf; 
    Rf_errs(idx) = Rf_err; 
    lamcs(idx) = rad2deg(lambda_c);
    lamerrs(idx) = rad2deg(lambda_err);
    lamms(idx) = rad2deg(lambda_m);
    
    %clf;
    %close all 
end 


save([dataDirPath,dirMATLAB,'analysis_data.mat'],'frames',...
     'Ris','Ros','Rfs','ts','lamcs','lamerrs','lamms','k_seg0')


save([dataDirPath,dirMATLAB,'matlab_interfaceAnalysis_exp',expt,'_',char(datetime('now','Format','MMddyy')),'.mat'])

toc




