function [Ri,Ro,Rf,Rf_err,locs,v_locs,proms] = getFingerLength(Rmm,intrfc_t,intrfc_r, ...
                                                               defectRanges,fi,t,lamc,lamc_err,minProm, ...
                                                               expt,dataDirPath,SAVE,PLOT)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Created by Samar Alqatari on 08.30.23
%
% Description: 
%   I had tried to edit the function getFingerLength so that it measures a
%   different centroid in each frame (for expts in which it changes), but
%   ran into some bugs and wanted to keep a record of the original one
%   (good to keep track of exactly how I've analyzed all expts), as well as
%   allow for flexibility in switching between the two options (constant
%   centroid vs variable); having verified and robust code for each option.
%
% Inputs: 
%   Rmm = R/pixelTomm 
%   intrfc_t & intrfc_r = values for interface contour, outputs of
%   'findInterface.m' function 
%   lambda = instability wavelength from FFT, output of
%   'applyFFTgetLambda.m' function (whatever definition I decide to use for
%       instability wavelength)
%
% Ouputs: 
%   Ri = similar to definition of Ri in Irmgard's paper, the smaller radius
%       enclosing the area of inner interface without the fingers. Here I
%       take it to be the average value of finger valleys. 
%   Ro = radius of circle going through peak average 
%   Lf = average finger length. I take it to be the difference between
%       average value for peaks & average value for valleys 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[~, ~, ~, ~, dirLf,~,~] = getSubDirectories(expt);

lambda = abs(lamc); 
if lambda > 2*pi
    lambda = 2*pi; 
end 

font_size = 16; 

% if PLOT == 1
%     h = figure('position', [70 500 1400 420]);
% else
%     h = figure('position', [70 500 1400 420],'Visible','off');
% end 

%figure('position', [70 500 1400 420]);
plot(intrfc_t,intrfc_r,'LineWidth',1,'Color','k')
ylim([0,ceil(Rmm)])
%ylim([0,ceil(R/pixelTomm)])
xlim([0,2*pi])


xlabel('$\theta$ [rad]','Interpreter','latex','FontSize',font_size)
ylabel('$r$ [mm]','Interpreter','latex','FontSize',font_size)

set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'},'FontSize',font_size)
set(gca,'TickLabelInterpreter','latex')

hold on 

% sorting values in interface & choosing only the "unique" ones
intrfc = sortrows([intrfc_t' intrfc_r']);

x_unique = unique(intrfc_t); 
intrfc_unique = zeros(length(x_unique),2); 

for i = 1:length(x_unique)
   ys = intrfc(intrfc(:,1) == x_unique(i),2);
   intrfc_unique(i,1) = x_unique(i); 
   intrfc_unique(i,2) = ys(1); 
end


%% Peaks 

%minProm = 0.22; % minimum peak prominence
thresh = 0; % minimum height difference between peak and its neighbors
minHeight = 0;
minDis = 0.1*lambda; % set minimum peak separation to be 15% of wavelength
minWid = 0.05*lambda; % set minimum peak width to be 15% of wavelength
maxWid = 3*lambda; % max peak width to be pi/2 (never had a wavelength that approached that


% finding & plotting peaks
[pks,locs,wids,proms] = findpeaks(intrfc_unique(:,2),intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ... 
                                    'MinPeakHeight',minHeight, ... 
                                    'MinPeakDistance', minDis, ... 
                                    'MinPeakWidth',minWid, ...
                                    'MaxPeakWidth',maxWid, ... 
                                    'Annotate','extents');

scatter(locs,pks,'filled')


%% Valleys 

% minProm = 0.22; % minimum peak prominence
% %minProm = 1; 
% thresh = 0; % minimum height difference between peak and its neighbors
% minHeight = 0; 
% %minDis = 0.2*lambda; % set minimum peak separation to be 20% of wavelength
% minDis = 0.1*lambda;
% minWid = 0.05*lambda; % set minimum peak width to be 20% of wavelength 
% maxWid = 3*lambda; % max peak width to be pi/2 (never had a wavelength that approached that)

% raise the data by the minimum so that findpeaks works on positive
% data (won't work on stictly negative data otherwise) 
offset = abs(min(-intrfc_unique(:,2)));


% finding valleys by inversing interface (then adding offset to make values
% positive) 
[vlys,v_locs] = findpeaks(-intrfc_unique(:,2)+offset,intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ...
                                    'MinPeakHeight',minHeight, ...
                                    'MinPeakDistance', minDis, ...
                                    'MinPeakWidth',minWid, ...
                                    'MaxPeakWidth',maxWid, ... 
                                    'Annotate','extents');

% changing the offset back 
vlys = -1*(vlys-offset); 

scatter(v_locs,vlys,'filled')


%% Average Ri and finger length Lf 

Ri = mean(vlys); 
Ro = mean(pks); 

Ri_err = std(vlys) / Ri; 
Ro_err = std(pks) / Ro; 

if isnan(Ri) || length(vlys) < 2 % changed condition from length(vlys)<2 to <3 on 07.27.23
    Ri = 0; 
    Ri_err = 0; 
end 

if isnan(Ro) || length (pks) < 2 % same ^
    Ro = 0; 
    Ro_err = 0; 
end 

% condition if no peaks or valleys are detected to measure average radius 
if Ri == 0 && Ro == 0 
    Ri = mean(intrfc_r); 
    Ro = Ri; 
    Ri_err = 0; 
    Ro_err = 0; 
end 


Rf = Ro-Ri; % defining finger length as difference bw/ average peak and average valley
%Rf = mean(proms); 
Rf_err = Rf * sqrt(Ri_err^2 + Ro_err^2);


% % condition if no peaks or valleys are detected to measure average radius 
% if Ri == 0 && Ro == 0 
%     Ri = mean(intrfc_r); 
%     Ro = Ri; 
% end 


%% Plotting everything

% plotting peak prominences 
for i = 1:length(locs)
    x = locs(i)*ones(1,50);
    y = linspace(pks(i)-proms(i),pks(i),50);
    plot(x,y,'.','LineWidth',0.75,'Color','#77AC30')
    hold on 
end

% plotting lines around average peaks & valleys (finger length?) 
x = linspace(0,2*pi,100);
y_pks = mean(pks)*ones(1,100); 
y_vlys = mean(vlys)*ones(1,100); 

plot(x,y_pks,'--','Color','#A2142F','LineWidth',0.7)
plot(x,y_vlys,'--','Color','#A2142F','LineWidth',0.7)

title({ ['exp ' expt ', $f_i=$' num2str(fi) ', $t=$ ' num2str(t,4) '~s'], ...
        ['$R_o=$ ' num2str(Ro,'%.2f') ' $\pm$ ' num2str(Ro_err,'%.2f') '~mm, $R_i=$ ' num2str(Ri,'%.2f') ' $\pm$ ' num2str(Ri_err,'%.2f') '~mm, Finger length $R_f=R_o-R_i =$ ' num2str(Rf,'%.3f') ' $\pm$ ' num2str(Rf_err,'%.3f') '~mm'],...
        ['$\lambda_\theta =$' num2str(rad2deg(lamc),'%.2f') '$\pm$' num2str(rad2deg(lamc_err),'%.2f') '$^\circ$, $\lambda_{<R>}=$ ' num2str(0.5*(Ri+Ro)*lamc,'%.3f') '~mm'] }, ...
        'Interpreter','latex')

for i = 1:size(defectRanges,1)
    % pos = [x y w h]
    pos = [defectRanges(i,1) 0 defectRanges(i,2)-defectRanges(i,1) ceil(Rmm)];
    %rectangle('Position',pos,'EdgeColor','none','FaceColor',[0.6350 0.0780 0.1840 0.05]); % the fourth argument for the color here is alpha value
    rectangle('Position',pos,'EdgeColor','none','FaceColor',[1 1 1]); % the fourth argument for the color here is alpha value
    hold on 
end


hold off

 % Save the figure to a file
% if SAVE == 1
%     exportgraphics(h,sprintf([dataDirPath,dirLf,'fingerLengthFig_fi',num2str(fi),'_t',num2str(t),'s.tif']),'Resolution',200)
% end


end 
