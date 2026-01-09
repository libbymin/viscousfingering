function plotAllTogether2(imP,imPt,Iblur,intrfc_t,intrfc_r)

figure('Position',[31 345 1264 992]); 

subplot(5,1,1); % original unwrapped
imshow(imP)
set(gca,'YDir','normal','Visible','On')
title('original')
xlabel('x position [pixels]')
ylabel('y position [pixels]')

subplot(5,1,2); % binarized 
imshow(imPt)
set(gca,'YDir','normal')
title('binarized')

subplot(5,1,3); % blurred 
imshow(Iblur); 
set(gca,'YDir','normal')
title('blurred')

subplot(5,1,4); % interface zoomed in
plot(intrfc_t,intrfc_r,'LineWidth',1)
title('interface (zoomed in)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')


subplot(5,1,5); % interface whole pic
plot(intrfc_t,intrfc_r,'LineWidth',1)
ylim([0,20+ceil(max(intrfc_r))])

title('interface (to scale)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')

set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

end 