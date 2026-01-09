%
% shear parameters correlation
% mon 04.11.22 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%% nsteps - dtheta 

% all of this data is for set 8; if expt = 0 then it means I inferred the
% value from previous measurements or fit... 

exptIdx =    [0,   0,  21,   0,   40,   20,    23,    30,    17,    29, 24];
% shear amplitude 
nsteps =     [0,  50,  75, 100,  125,  150,   150,   200,   250,   250, 300]; 
dtheta =     [0, 3.1, 4.2, 6.5, 8.54,  9.7,  9.94, 13.31,  16.8, 17.13, 20.57]; 
dtheta_err = [0,   0,   0,   0, 0.11, 0.05,  0.05,  0.07,     0,  0.01, 0.05]; 
% period 
T =          [0,   0,   0,   0,    0,    0,  0.95,   1.3,     0,  1.64, 1.91]; 
T_err =      [0,   0,   0,   0,    0,    0,  0.05,  0.06,     0,  0.02, 0.03]; 
% angular velocity 
omega =      [0,   0,   0,   0,    0,    0, 20.82, 20.48, 21.54, 20.89, 21.54];
omega_err =  [0,   0,   0,   0,    0,    0,  1.16,   1.1,  0.05,  0.27, 0.40];

usDelay =    1600 * ones(size(exptIdx)); % didn't change it for set 8


% fit dtheta vs. steps to first-order polynomial (linear) 
dthetaFit = polyfit(nsteps,dtheta,1);

dthetaFitEval = polyval(dthetaFit,nsteps);


%% Fit: dtheta vs. steps to first-order polynomial (linear) 
[xData, yData] = prepareCurveData( nsteps, dtheta );

% Set up fittype and options.
ft = fittype( 'poly1' );
opts = fitoptions( 'Method', 'LinearLeastSquares' );
opts.Lower = [-Inf 0];
opts.Upper = [Inf 0];

% Fit model to data.
[fitresult, gof] = fit( xData, yData, ft, opts );

coeffvals = coeffvalues(fitresult);
m = coeffvals(1); 
b = coeffvals(2); % as a sanity check this should be zero (enforced as a constraint in fitting function)    

m_bounds = confint(fitresult); 
boundL = m_bounds(1); 
boundH = m_bounds(2); 

nstepX = linspace(0,400,100); 
dthetaY = fitresult(nstepX);

figure; 

font_size = 16; 
errorbar(nsteps,dtheta,dtheta_err,'o','LineWidth',1,'MarkerSize',8)
hold on 
plot(nstepX,dthetaY,'r--','LineWidth',1)
xlim([0,350])
ylim([0,25]); 
xlabel('Number of steps $n$','FontSize',font_size,'Interpreter','latex')
ylabel('$\Delta\theta$','FontSize', font_size,'Interpreter','latex')
title(['Linear fit: $\Delta\theta =$ ' num2str(m) '$n$'],'FontSize', font_size,'Interpreter','latex')
set(gca,'TickLabelInterpreter','latex','FontSize', font_size);


%% linear fit from above data ^ 

steps = 75; 
shearAmp = m * steps  
shearAmpErr = (boundH * steps) - shearAmp

