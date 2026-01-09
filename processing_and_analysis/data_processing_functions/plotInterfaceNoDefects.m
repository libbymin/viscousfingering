function plotInterfaceNoDefects(Rmm,intrfc_t,intrfc_r,defectRanges,intrfc_t2,intrfc_r2,fi,ti,circularity)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Created by Samar Alqatari on 08.30.22 
%
% This function takes in interface data (r and theta positions, as arrays)
% and "defect region" data and plots the interface without the defects +
% coloring in red the removed parts of the interface 
%
%
%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

no_defects = size(defectRanges,1); % each defect occupies a row

font_size = 16; 
figure('position', [70 800 1800 300]);

% plotting original interface in light gray 
plot(rad2deg(intrfc_t),intrfc_r,'LineWidth',2.5,'Color',[0 0 0 0.2]); 

% coloring background around defect / cut out region in transparent red 
for i = 1:no_defects
%     intrfc_t2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
%     intrfc_r2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
    
    % plotting them 
    % pos = [x y w h]
    pos = [rad2deg(defectRanges(i,1)) 0 rad2deg(defectRanges(i,2)-defectRanges(i,1)) 1.2*Rmm];
    rectangle('Position',pos,'EdgeColor','none','FaceColor',[0.6350 0.0780 0.1840 0.05]); % the fourth argument for the color here is alpha value
    hold on 
end


% plotting interface after removing defects in black 
plot(rad2deg(intrfc_t2),intrfc_r2,'.','LineWidth',1,'Color','k')

title({['$f_i=$' num2str(fi) ', $t=$' num2str(ti) '~s'], ... 
       ['Circularity: ', num2str(circularity)]},'Interpreter','latex')


ylim([0,ceil(Rmm)])
xlim([0,360])

xlabel('$\theta$ [rad]','Interpreter','latex','FontSize',font_size)
ylabel('$r$ [mm]','Interpreter','latex','FontSize',font_size)

set(gca,'XTick',0:15:360) 
set(gca,'XTickLabel',string(0:15:360),'FontSize',font_size)
set(gca,'TickLabelInterpreter','latex')

legend('removed data (defects)','analyzed data','Interpreter','latex', ...
       'FontSize',font_size,'location','best')

box on 

hold off



end 