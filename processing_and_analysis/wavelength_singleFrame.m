
% Getting lambda for a single/arbitrary frame

addpath('analysis_functions');

b = 0.405; % um 

% Find index of closest Rf to criterion crit 
% 'crit' is whatever criterion I want to define for which frame to take the
% result lambda from FFT for 
crit = 3 * b; 
[~, idx] = min(abs(Rfs - crit));



fi = idx; 

intrfc_t2 = intrfc_t2s{fis == fi}; 
intrfc_r2 = intrfc_r2s{fis == fi}; 

t = ts(fis == fi); 
R = Rs(fis == fi); 


% apply FFT and get lambda
k_seg0 = 7; % i chose this initial point based on where in the PSD I see the inflection point -- k_seg0 is it (first point after which values start increasing)
k_segf = 300;
[lambda_c,lambda_err,lambda_m,k,P1] = applyFFTgetLambda(intrfc_t2,intrfc_r2,k_seg0,k_segf,expt,fi,1);

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 


SAVE = 0; 
PLOT = 1; 
minProm = 0.3; 

if PLOT == 1
    h = figure('position', [-1500 500 1400 420]);
else
    h = figure('position', [70 500 1400 420],'Visible','off');
end

[Ri,Ro,Rf,Rf_err,locs,v_locs,proms] = getFingerLength(R/pixelTomm,intrfc_t2,intrfc_r2, ...
                                                defectRanges,fi,t,lambda_c,lambda_err,minProm, ...
                                                expt,dataDirPath,SAVE,PLOT);