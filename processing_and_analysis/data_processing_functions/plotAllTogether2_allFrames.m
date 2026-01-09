function plotAllTogether2_allFrames(fi,f_name,imgc,x_c,y_c,imgpb,imu,intrfc_t,intrfc_r,Rmm)

subplot(5,1,1); % original
imshow(imgc)
hold on 
plot(x_c,y_c,'rx')
set(gca,'YDir','normal','Visible','On')
title({['original, frame index in directory = ' num2str(fi)], ...
       ['frame name in directory = ' f_name]}, ...
       'Interpreter','none') % <- so that the underscores in file names don't get interpreted as subscript
xlabel('x position [pixels]')
ylabel('y position [pixels]')

subplot(5,1,2); % processed & binarized 
imshow(imgpb)
set(gca,'YDir','normal')
title('processed & binarized')

subplot(5,1,3); % unwrapped 
imshow(imu); 
set(gca,'YDir','normal')
title('unwrapped')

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
% ylim([0,20+ceil(max(intrfc_r))])
ylim([0,ceil(Rmm)])
title('interface (to scale)')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) % to make x-axis units in radians 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

end 