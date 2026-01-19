% 
% Started on 08.29.22
% 
% This script is to process the data. For now, just finding the interface
% for the appropriate thresholding/binarization parameters for as much data
% as possible at the highest resolution. Just interface data. After this
% script, I can run other ones that do specific analyses (onset,
% wavelength, whatever) separately. but i will always have this processed
% data to come back to and run other kinds of analysis if i want... 
%
% Assuming I have already run O1 & O2 ~
%   - have the correct path to all the data 
%   - loaded centroid-related data to matlab (x_c, y_c, etc) 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

addpath('data_processing_functions');
[dirAnalysis, ~, ~, ~, ~,~,dirMATLAB] = getSubDirectories(expt);

%% Parameters from each expt needed for processing + analysis 

% x_center = x_c; % x-coordinate of center 
% y_center = y_c; % y-coordinate of center 

fi = 800;
d = 4600; 

% rMin is the smaller radius of the ring in image that will get unwrapped 
rMin = 0.05;
% thresh_low = 0.58; 

% if innerDyed = 1 means it is dyed
innerDyed = 1; 

fi_start = 200; % index of first frame to analyze for onset
fi_end = 600; %800; % index of last frame to analyze for onset
df = 100; 

frames = fi_start:df:fi_end; 

PLOT = 1; 
SAVE = 1; % this will save data. If both plot & save = 1, it will also save the figures. 


% To test defect ranges on one frame, set fi_start = fi_end = fi, then run
% the code in this section while setting SAVE = 0 (so that it doesn't save)
%defectRanges = [2.67 4.13];
defectRanges = [4.5,4.9];

[fis,ts,Rs,~,~,intrfc_t2s,intrfc_r2s] = processInterfaceAllFrames(rMin,defectRanges,fi_start,fi_end,df,frame0,...
                                                                  d,innerDyed,expt,dataDirPath,dir0s,PLOT,SAVE);

R = d/2; 
intrfc_t2 = intrfc_t2s{1}; 
intrfc_r2 = intrfc_r2s{1}; 
figure;
getFingerLength((R/pixelTomm),intrfc_t2,intrfc_r2,defectRanges,fi,0,0.2,0,0.3,expt,dataDirPath,SAVE,1);


% this looks good! where is the tube? i imagine at the big dip? since
% should be pretty far from the nubbin thing like 3pi/2?

% % Save workspace variables (for reproducibility) 
% save([dataDirPath,dirMATLAB,'matlab_interfaceProcessing_exp',expt,'_',char(datetime('now','Format','MMddyy')),'.mat'])
% 
% save([dataDirPath,dirMATLAB,'interface_data.mat'],'fis','ts',...
%      'Rs','intrfc_t2s','intrfc_r2s', ...
%      'defectRanges','pixelTomm','frame0','rMin')
 


%%
% intrfc_t2 = intrfc_t2s{fis == fi}; 
% intrfc_r2 = intrfc_r2s{fis == fi}; 
% 
% [Ri,Ro,Rf,Rf_err,~,~,~] = getFingerLength((R/pixelTomm),intrfc_t2,intrfc_r2,lambda_c,defectRanges,fi,t,lambda_c,lambda_err,expt);
% 


%% Remove defects 

% set range of values on theta-axis to ignore (data in this range will be
% removed) 

% on theta axis, range of data to ignore that corresponds to defect i 
% each defect range = [theta0, theta_end] occupies a different row
%defectRanges = [0 0.12; ... 
%                6.12 2*pi]; 

%defectRanges = [3.0 3.8]; 

% defectRanges = [0 0];
% 
% [intrfc_t2, intrfc_r2] = removeDefects(defectRanges,intrfc_t,intrfc_r,Rmm); 
% 

%{

no_defects = size(defectRanges,1); % each defect occupies a row

intrfc_t2 = intrfc_t; 
intrfc_r2 = intrfc_r; 


font_size = 16; 
figure('position', [70 800 1800 300]);

plot(rad2deg(intrfc_t),intrfc_r,'LineWidth',2.5,'Color',[0 0 0 0.2]); 


for i = 1:no_defects
    intrfc_t2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
    intrfc_r2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
    
    % plotting them 
    % pos = [x y w h]
    %pos = [defectRanges(i,1) 0 defectRanges(i,2)-defectRanges(i,1) 1.2*max(intrfc_r2)];
    pos = [rad2deg(defectRanges(i,1)) 0 rad2deg(defectRanges(i,2)-defectRanges(i,1)) 1.2*Rmm];
    rectangle('Position',pos,'EdgeColor','none','FaceColor',[0.6350 0.0780 0.1840 0.05]); % the fourth argument for the color here is alpha value
    hold on 
end


plot(rad2deg(intrfc_t2),intrfc_r2,'.','LineWidth',1,'Color','k')
ylim([0,ceil(Rmm)])
xlim([0,360])

xlabel('$\theta~[^\circ]$','Interpreter','latex','FontSize',font_size)
ylabel('$r$ [mm]','Interpreter','latex','FontSize',font_size)
% 
set(gca,'XTick',0:15:360) 
set(gca,'XTickLabel',string(0:15:360),'FontSize',font_size)
set(gca,'TickLabelInterpreter','latex')

box on 

hold off

%}

%{

%% Attempt to remove most prominent Fourier mode associated with elliptical defect

N = length(intrfc_r); 
T = 2*pi/N; % period     % changed from "L_plot/N"
Fs = 1/T; 

inty_fft = fft(intrfc_r);

P2 = abs(inty_fft/N); % two-sided spectrum 
P1 = P2(1:N/2+1); % single-sided spectrum P1 based on P2 and even-valued signal length
P1(2:end-1) = 2*P1(2:end-1);

k = Fs*(0:(N/2))/N;


% 3- Remove one mode (example: mode at index k_index)
k_index = 2; % index of the mode to be removed
%P1(k_index) = 0;
%inty_fft(k_index) = 0; 


% Transform back to real space
P1_transformed = P1;
P1_transformed(2:end-1) = P1(2:end-1)/2;
P2_transformed = [P1_transformed, conj(flip(P1_transformed(2:end-1)))];


intrfc_r_transformed = ifft(P2_transformed * N);


% Plotting the original and transformed data
figure;
plot(intrfc_t, intrfc_r);
hold on;
plot(intrfc_t(2:end-1), intrfc_r_transformed(2:end-1));
xlabel('Time');
ylabel('Amplitude');
legend('Original Data', 'Data with Mode Removed');

%}



