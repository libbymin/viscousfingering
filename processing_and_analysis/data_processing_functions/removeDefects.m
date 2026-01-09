function [intrfc_t2, intrfc_r2] = removeDefects(defectRanges,intrfc_t,intrfc_r,Rmm)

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

end 