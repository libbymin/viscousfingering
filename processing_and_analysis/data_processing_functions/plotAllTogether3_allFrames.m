function plotAllTogether3_allFrames(fi,f_name,imP,imPt,Iblur,intrfc_t,intrfc_r,psd_fit,k_seg,P1_seg,lambda_c,lambda_err,sigma_lam,sigma_lam_err)

subplot(3,2,1); % original unwrapped
imshow(imP)
set(gca,'YDir','normal','Visible','On')
title({['original, frame index in directory = ' num2str(fi)], ...
       ['frame name in directory = ' f_name]}, ...
       'Interpreter','none') % <- so that the underscores in file names don't get interpreted as subscript
xlabel('x position [pixels]')
ylabel('y position [pixels]')

subplot(3,2,3); % binarized 
imshow(imPt)
set(gca,'YDir','normal')
title('binarized')

subplot(3,2,5); % blurred 
imshow(Iblur); 
set(gca,'YDir','normal')
title('blurred')

subplot(3,2,2); % interface whole pic
plot(intrfc_t,intrfc_r,'LineWidth',1)
ylim([0,20+ceil(max(intrfc_r))])
title('interface (to scale)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) % to make x-axis units in radians 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

subplot(3,2,4); % interface zoomed in
plot(intrfc_t,intrfc_r,'LineWidth',1)
title('interface (zoomed in)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi)
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

subplot(3,2,6); % wavelength & FFT power spectrum
plot(psd_fit,k_seg,P1_seg,'o')
title(['\lambda_c = 1/k_c = ' num2str(lambda_c) '\pm' num2str(lambda_err) ' rad, \sigma = '...
    num2str(sigma_lam) '\pm' num2str(sigma_lam_err)])
subtitle(['In degrees: \lambda_c = ' num2str(rad2deg(lambda_c)) '\pm' num2str(rad2deg(lambda_err))])
font_size = 12;
xlabel('Wavenumber $k$','FontSize', font_size,'Interpreter','latex')
ylabel('Power Spectrum Distribution','FontSize', font_size,'Interpreter','latex')
set(gca,'TickLabelInterpreter','latex','FontSize', font_size)
legend('Data','Gaussian fit to peak')

end