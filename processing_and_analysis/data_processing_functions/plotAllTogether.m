function plotAllTogether(imP,imPt,Iblur,intrfc_t,intrfc_r)

figure('Position',[31 345 1264 992]); 

subplot(4,1,1); % original unwrapped
imshow(imP)
set(gca,'YDir','normal')
title('original')

subplot(4,1,2); % binarized 
imshow(imPt)
set(gca,'YDir','normal')
title('binarized')

subplot(4,1,3); % blurred 
imshow(Iblur); 
set(gca,'YDir','normal')
title('blurred')

subplot(4,1,4); % interface
%cc = contour(theta,r,Iblur,v);
plot(intrfc_t,intrfc_r,'LineWidth',1)
%ylim([0,ceil(max(intrfc_r))])

title('interface')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')

set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')


end 