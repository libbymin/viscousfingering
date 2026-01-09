function [lambda_c,lambda_err,lambda_m,k,P1] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0,k_segf,expt,fi,PLOT)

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
% figure; plot(k,P1,'o-'); % plotting entire spectrum 

%% 3- choose a segment of PSD that would give a good gaussian fit 

%%%%%%%%%% change me! -- this range for indices, not k values 
%k_seg0 = 3; 
%k_segf = 300; 
%%%%%%%%%% 

k_seg = k(k_seg0:k_segf); 
P1_seg = P1(k_seg0:k_segf); 

%B = smoothdata(P1_seg,'movmean',5);

% figure; 
% plot(k_seg,P1_seg,'o-'); % plotting segment
%plot(k_seg,P1_seg,'o-',k_seg,B,'o-'); % plotting segment


%% find wavenumber of highest intensity in spectrum, associated with lambda_m 

k_m = k_seg(P1_seg == max(P1_seg));
lambda_m = 1/k_m; 


%% perform gaussian fit on segment to get wavenumber of gaussian peak, associated with lambda_c

psd_fit = fit(k_seg',P1_seg','gauss1');  
%psd_fit = fit(k_seg',B','gauss1'); 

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


%% plot it all 

if PLOT == 1

    figure('position', [70 500 1130 460]); 
    plot(psd_fit,k_seg,P1_seg,'-o')
    hold on 
    
    % plotting max wavenumber 
    y = linspace(0,1.2 * max(P1_seg));
    plot(k_m*ones(1,100),y,'--','LineWidth',1.5)
    
    
    font_size = 15;
    
    
    title({ ['Experiment ' expt ' , $f_i = $' num2str(fi)], ...
            ['Gaussian fit mean: $k_c =$ ' num2str(round(k_c,3)) ', $\lambda_c = 1/k_c = $' num2str(round(lambda_c,3)) '$\pm$' num2str(round(lambda_err,3)) ' rad'], ...
            ['Peak intensity: $k_m =$ ' num2str(round(k_m,3)) ', $\lambda_m =$ ' num2str(round(lambda_m,3))], ...
            ['In degrees: $\lambda_c =$ ' num2str(round(rad2deg(lambda_c),3)) '$^\circ \pm$' num2str(round(rad2deg(lambda_err),3)) '$^\circ$, $\lambda_m =$ ' num2str(round(rad2deg(lambda_m),3)) '$^\circ$']}, ...
             'FontSize', font_size,'Interpreter','latex')
    
    
    
    xlabel('Wavenumber $k$','FontSize', font_size,'Interpreter','latex')
    ylabel('Power Spectrum Distribution','FontSize', font_size,'Interpreter','latex')
    set(gca,'TickLabelInterpreter','latex','FontSize', font_size)
    legend('Data','Gaussian fit to peak','Wavenumber at peak intensity')
    
    hold off
end 

end 