%function [lambda_c,lambda_err,sigma_lam,sigma_lam_err,psd_fit,k_seg,P1_seg] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf)

% 1- plot contour to make sure it looks good 

% figure('position', [70 800 1400 200]); plot(intrfc_t,intrfc_r,'.')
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
% disp(['P1(1:10) = ', num2str(P1(1:10))])
figure; plot(k,P1,'o-'); % plotting entire spectrum 

% 3- choose a segment of PSD that would give a good gaussian fit 

%%%%%%%%%% change me! -- this range for indices, not k values 
k_seg0 = 25; 
k_segf = 300; 
%%%%%%%%%% 

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 

figure; plot(k_seg,P1_seg,'o-'); % plotting segment

% %%
% 
% inflectionPoint = 0; 
% 
% for i = 3:length(k_seg)
%     point = P1_seg(i+1) - P1_seg(i); 
%     if point > 0
%         inflectionPoint = k_seg(i); 
%         inflPt_idx = i; 
%         break; 
%     end 
% end
% 
% 
% 

%% getting k_max

k_m = k_seg(P1_seg == max(P1_seg));
lambda_m = 1/k_m; 


%%
% perform gaussian fit on segment & plot result 
psd_fit = fit(k_seg',P1_seg','gauss1'); 
figure('position', [70 800 1130 460]); 
plot(psd_fit,k_seg,P1_seg,'o')
hold on 

% getting k_c (mean of gaussian) from fit
fit_coeffs = coeffvalues(psd_fit);
k_c = fit_coeffs(2); 
sigma_k = fit_coeffs(3)/sqrt(2); % definition of gaussian is different from matlab fit function 

% getting bounds on fit results (& taking average of lower & upper) 
bounds = confint(psd_fit); 
kc_err = max((k_c - bounds(1,2)),(bounds(2,2) - k_c)); % uncertainty on k
sigmak_err = max((fit_coeffs(3) - bounds(1,3)), (bounds(2,3) - fit_coeffs(3))); % uncertainty on sigma 

% getting lambda 
lambda_c = 1/k_c; % in radians 
sigma_lam = 1/sigma_k; 

% uncertainty on on lambda 
lambda_err = lambda_c*kc_err/k_c; 
sigma_lam_err = sigma_lam*sigmak_err/sigma_k; 

% plotting max wavenumber 
y = linspace(0,1.2 * max(P1_seg));
plot(k_m*ones(1,100),y,'--','LineWidth',1.5)

title({['Gaussian fit mean: k_c = ' num2str(k_c) ', \lambda_c = 1/k_c = ' num2str(lambda_c) '\pm' num2str(lambda_err) ' rad'], ...
       ['Maximum value: k_m = ' num2str(k_m) ', \lambda_m = ' num2str(1/k_m)]  })
subtitle(['In degrees: \lambda_c = ' num2str(rad2deg(lambda_c)) '\pm' num2str(rad2deg(lambda_err)) ', \lambda_m = ' num2str(rad2deg(1/k_m))])

font_size = 18; 
  
xlabel('Wavenumber $k$','FontSize', font_size,'Interpreter','latex')
ylabel('Power Spectrum Distribution','FontSize', font_size,'Interpreter','latex')
set(gca,'TickLabelInterpreter','latex','FontSize', font_size)
legend('Data','Gaussian fit to peak','Largest wavenumber')
  
hold off 
%end on [pixels]')



%%


title({['Mean of Gaussian fit to peak: k_c = ' num2str(k_c) ', \lambda_c = 1/k_c = ' num2str(lambda_c) '\pm' num2str(lambda_err) ' rad'],['\sigma = '...
      num2str(sigma_lam) '\pm' num2str(sigma_lam_err)]})
subtitle(['In degrees: \lambda_c = ' num2str(rad2deg(lambda_c)) '\pm' num2str(rad2deg(lambda_err))])



