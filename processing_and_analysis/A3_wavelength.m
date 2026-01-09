%
% Script to generate figures for wavelength for an experiment 
%
% Created by Samar on 01.26.23 (copied from previously written code)
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% lambda vs. t


%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%
Ron = Ronset;  % [mm]
Ron_err = Ron_err; % [mm]
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


figure('Position', [123 500 800 500]); 

line_width = 1;

%lam_range = lamc > 0 & lamc < 100; 
lam_range = lamc > 0; 

% plotting lambda_c vs. Ro (errorbar)
%errorbar(Ro(5:end),lamc(5:end),lamerr(5:end),'o','linewidth',1)
errorbar(Ro(lam_range),lamc(lam_range),lamerr(lam_range),'o','linewidth',1)

hold on 

% plotting onset (dashed straight line marking onset on x-axis)
x2 = Ron*ones(1,100); 
y2 = linspace(-1,100,100); 
plot(x2,y2,'--','LineWidth',line_width+1)

% wavelength at onset 
lam_on  = lamc(abs(Ro-Ronset) == min(abs(Ro-Ronset))); 
err_on = lamerr(abs(Ro-Ronset) == min(abs(Ro-Ronset))); 

% wavelength at desired radius 
Rc = 50; 
lam_Rc  = lamc(abs(Ro-Rc) == min(abs(Ro-Rc))); 
err_Rc = lamerr(abs(Ro-Rc) == min(abs(Ro-Rc))); 


xlim([0,ceil(1.1*Ro(end))])
%ylim([0,ceil(1.5*max(lamc(lam_range)))]) % Rf = avg finger length = Ro - Ri 
ylim([0,40])

xlabel('Furthest extent of inner fluid $R_o$ [mm]','Interpreter','latex','FontSize', font_size)
ylabel('Angular wavelength $\lambda_\theta$ [deg]','Interpreter','latex','FontSize', font_size)

legend('Angular wavelength','Onset','Interpreter','latex','FontSize', font_size,'Location','northwest')


title({['Experiment ' expt], ...
       ['Wavelength at $R_o = 50$~mm: $\lambda_\theta = $' num2str(round(lam_Rc,2)) ' $\pm$ ' num2str(round(err_Rc,2)) '~deg'],...
       [ '$\lambda(R_{on}) = $' num2str(round(deg2rad(lam_on) * Ronset,2)) '~mm']},'Interpreter','latex','FontSize', font_size)

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

%exportgraphics(gcf,[dataDirPath,dirAnalysis,'wavelength_vs_r_(zoom).tif'],'Resolution',200)
