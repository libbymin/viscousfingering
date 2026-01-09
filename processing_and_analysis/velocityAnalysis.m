%%%%%%%

% written by Samar Alqatari on 02.02.23
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

dataDirPath = 'D:\Velocity analysis - set8 q=7mLmin';

amp0vr = readmatrix([dataDirPath '\dtheta0_exp8-22_vrData.csv']);
amp1vr = readmatrix([dataDirPath '\dtheta2_exp8-36_vrData.csv']);
amp1vt = readmatrix([dataDirPath '\dtheta2_exp8-36_vthetaData.csv']);
amp2vr = readmatrix([dataDirPath '\dtheta5_exp8-35_vrData.csv']);
amp2vt = readmatrix([dataDirPath '\dtheta5_exp8-35_vthetaData.csv']);
amp3vr = readmatrix([dataDirPath '\dtheta8_exp8-37_vrData.csv']);
amp3vt = readmatrix([dataDirPath '\dtheta8_exp8-37_vthetaData.csv']);
amp4vr = readmatrix([dataDirPath '\dtheta10_exp8-23_vrData.csv']);
amp4vt = readmatrix([dataDirPath '\dtheta10_exp8-23_vthetaData.csv']);
amp5vr = readmatrix([dataDirPath '\dtheta17_exp8-29_vrData.csv']);
amp6vr = readmatrix([dataDirPath '\dtheta21_exp8-24_vrData.csv']);
amp6vt = readmatrix([dataDirPath '\dtheta21_exp8-24_vthetaData.csv']);


shearAmps = [0; 2.35; 5.04; 7.74; 9.94; 17.13; 20.57]; 


font_size = 16; 

figure('Position', [123 150 900 400]); 
plot(amp0vr(:,1)', mean([amp0vr(:,2) amp0vr(:,4)],2)', ... 
      amp1vr(:,1), mean([amp1vr(:,2) amp1vr(:,4)],2), ...
      amp2vr(:,1), mean([amp2vr(:,2) amp2vr(:,4)],2))
 hold on 
plot(amp3vr(:,1), mean([amp3vr(:,2) amp3vr(:,4)],2))
plot(amp4vr(:,1), mean([amp4vr(:,2) amp4vr(:,4)],2))
plot(amp5vr(:,1), mean([amp5vr(:,2) amp5vr(:,4)],2))
plot(amp6vr(:,1), mean([amp6vr(:,2) amp6vr(:,4)],2))


legend('$\Delta\theta = 0$', '2.35','5.04', '7.74', '9.94', '17.13', '20.57',...
       'FontSize', font_size,'Interpreter','latex','location','bestOutside')


 title('Radial Velocity','FontSize', font_size,'Interpreter','latex')

ylim([0 7])

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

xlabel('$r$ [mm]','FontSize', font_size,'Interpreter','latex')
ylabel('$v$ [mm/s]','FontSize', font_size,'Interpreter','latex')

