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
addpath('analysis_functions');

[dirAnalysis, ~, ~, ~, ~,~,dirMATLAB] = getSubDirectories(expt);

%% Parameters from each expt needed for processing + analysis 

% x_center = x_c; % x-coordinate of center 
% y_center = y_c; % y-coordinate of center 

fi = 120;
d = 4900; 

% rMin is the smaller radius of the ring in image that will get unwrapped 
rMin = 0.05;
% thresh_low = 0.58; 

% if innerDyed = 1 means it is dyed
innerDyed = 1; 

fi_start = 300; % index of first frame to analyze for onset
fi_end = 340; %800; % index of last frame to analyze for onset
df = 1; 

frames = fi_start:df:fi_end; 

PLOT = 1; 
SAVE = 1; % this will save data. If both plot & save = 1, it will also save the figures. 

% To test defect ranges on one frame, set fi_start = fi_end = fi, then run
% the code in this section while setting SAVE = 0 (so that it doesn't save)
defectRanges = [0 0];

% Process & analyze interface 
[fis,ts,Rs,intrfc_ts,intrfc_rs,intrfc_t2s,intrfc_r2s, ...
    Ris,Ros,Rfs,Rf_errs,lamcs,lamerrs] = ...
    processAndAnalyzeInterfaceAllFrames(rMin,defectRanges,fi_start,fi_end,df,frame0, ...
                                        d,innerDyed,expt,dataDirPath,dir0s,PLOT,SAVE);


%% Plot results 

font_size = 16; 

figure('Position', [123 350 660 384]); 
% plot(ts, Ris,'-o',ts,Ros,'-o')
% legend('$R_i$','$R_o$','FontSize', font_size,'Interpreter','latex','location','northWest')

plot(ts, Rfs,'-o')

xlabel('Time [s]','FontSize', font_size,'Interpreter','latex')
ylabel('Radius $r$ [mm]','FontSize', font_size,'Interpreter','latex')

xlim([0,ceil(1.1*max(ts))])
ylim([0,ceil(1.1*max(Ros))]) % Rf = avg finger length = Ro - Ri 

title(['Experiment ' expt],'FontSize',font_size,'Interpreter','latex')

set(gca,'TickLabelInterpreter','latex','FontSize', font_size);

save([dataDirPath,dirMATLAB,'interface_data.mat'],'fis','ts',...
     'Rs','intrfc_ts','intrfc_rs','intrfc_t2s','intrfc_r2s', ...
     'defectRanges','pixelTomm','frame0','rMin')


%%
% % Save workspace variables (for reproducibility) 
% save([dataDirPath,dirMATLAB,'matlab_interfaceProcessing_exp',expt,'_',char(datetime('now','Format','MMddyy')),'.mat'])
% 
save([dataDirPath,dirMATLAB,'interface_data.mat'],'fis','ts',...
     'Rs','intrfc_ts','intrfc_rs','intrfc_t2s','intrfc_r2s', ...
     'defectRanges','pixelTomm','frame0','rMin')

