function [frame0, rsq] = plotRadiusVSFrame(centroid_data,SAVE,dir0s,dataDirPath,dirAnalysis,dirMATLAB)

fr = centroid_data(:,1); 
r = centroid_data(:,4);

ft = fittype( 'sqrt(a*x)+b', 'independent', 'x', 'dependent', 'y' ); 

opts = fitoptions( 'Method', 'NonlinearLeastSquares' );
opts.Display = 'Off';
opts.StartPoint = [0 0];

% Fit model to data
[fitresult, gof] = fit( fr, r, ft, opts );
rsq = gof.rsquare;

% Save the coeffiecient values for a & b in vector coeffvals 
coeffvals = coeffvalues(fitresult);
a = coeffvals(1); 
b = coeffvals(2);

% extract x-intercept (t0) 
frame0 = b^2 / a;

figure('Position',[2283 326 785 540]); 
plot(fr,r,'-o')
hold on 

x = linspace(0,round(1.1*max(fr)),100)'; 
y = sqrt(a * x) + b; 

plot(x,y,'--')

xlim([0 round(1.1*max(fr))])
ylim([0 round(1.1*max(r))])

font_size = 16; 

xlabel('Frame $\propto$ time','Interpreter','latex','FontSize', font_size)
ylabel('Radius $r$ [pixels]','Interpreter','latex','FontSize', font_size)
title({'Expected scaling / fit: $r \sim \sqrt{t}$, $x-$intercept',... 
       ['$f_0 =$ ' num2str(frame0) ', $R^2 = $: ' num2str(rsq)]}, ...
        'Interpreter','latex','FontSize', font_size)
legend('Data','Fit','Location','northwest','Interpreter','latex','FontSize', font_size)


% to get filename in directory: dir0s(fi).name

set(gca,'FontSize', font_size,'TickLabelInterpreter','latex');

if SAVE == 1
    saveas(gcf,[dataDirPath,dirAnalysis,'expt_initial_frame.tif'])
    save([dataDirPath,dirMATLAB,'frame0.mat'],'frame0')
end


end 