%
% Created on 03.11.22
%
% Analyzing data from set 7 where I vary time I turn on shear 
% 
% copied from set6_analysis.m
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



%% loading image after having divided by background

% note: very imoprtant that it's already divided by background -- otherwise
% the lighting nonuniformity will fuck up the binarization & everything
% else 

%filename = '/Volumes/Samar UChicago - Mac OS Extended/Shear experiments/set 7 - varying t_shear/exp 6-2/exp6-2_bkrndDivided_defectsRemoved.tiff';

filename = '/Users/Samar/Dropbox/Documents/UChicago/Research/Viscous fingering shear/Results/Experiments/set 7 - varying t_shear/exp 6-2/exp6-2_bkrndDivided_defectsRemoved.tiff';

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = imread(filename); %
img = im2single(img);
figure; 
brightnessFactor = 0.5; % scaling intensity values of image to make it more visible
imshow(img*brightnessFactor) % multipluying by this factor of 0.2 (somewhat arbitrary) is just to make it more visible, since the divided-by-backbround image will have very low intensity values 
imgd = img*brightnessFactor; 


%% cropping 

pixelTomm = 35.25; 

% change these parameters [values from data via imagej]
d = 2820; 
x_center = 2332;
y_center = 2386;

% radius of region that will get unwrapped 
R = round((d+300)/2); % pixels (this R is set to be a little bigger than radius of circle encircling pattern -- it sets the region that will get unwrapped so i just want it to encompass the interface)

% cropped image 
imgc = cropImg(imgd,x_center,y_center,R);
figure; 
imshow(imgc)


%% process image to find interface

% unwrap to circular 
rMin = 0.75; % I don't need the entire image in polar coordinates -- only the area around the interface & this slows down computation time
imP = unwrapToCircular(imgc,R,rMin);


% binarize & smooth image 
thresh = 0.33; % make this value around the intensity value difference across inner-outer fluid interface in analyzed image
[imPt, Iblur] = processImg(imP,thresh);

% find interface [note this will plot contour result]
[intrfc_t,intrfc_r] = findInterface(Iblur,R,rMin,pixelTomm);

% plot altogether 
plotAllTogether2(imP,imPt,Iblur,intrfc_t,intrfc_r)

% plotAllTogether plots 4 subplots & plotAllTogether2 plots 5 subplots
% same input parameters for both 


%% apply FFT and get lambda 

k_seg0=2;
[lambda_c, lambda_err] = applyFFTgetLambda(intrfc_t,intrfc_r,k_seg0);


% plot most dominant mode sinusoid on interface 

figure; 
x = linspace(0,2*pi,700); 
y = sin(2*pi*x/lambda_c) + mean(intrfc_r); 

plot(x,y)
hold on
plot(intrfc_t,intrfc_r,'linewidth',1)
title(num2str(lambda_c))


% %%
% 
% figure;
% k = boundary(intrfc_t',intrfc_r',0.1);
% hold on
% plot(intrfc_t,intrfc_r)
% plot(intrfc_t(k),intrfc_r(k),'linewidth',1)



%% finding peaks & valleys 

intrfc = sortrows([intrfc_t' intrfc_r']);

x_unique = unique(intrfc_t); 
intrfc_unique = zeros(length(x_unique),2); 

for i = 1:length(x_unique)
   ys = intrfc(intrfc(:,1) == x_unique(i),2);
   intrfc_unique(i,1) = x_unique(i); 
   intrfc_unique(i,2) = ys(1); 
end


%%
minProm = 1; 
thresh = 0; 
minHeight = 2; 
minDis = 0.1; 
minWid = 0.002; 

% finding peaks 
[pks,locs,widths,proms] = findpeaks(intrfc_unique(:,2),intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ... 
                                    'MinPeakHeight',minHeight, ... 
                                    'MinPeakDistance', minDis, ... 
                                    'MinPeakWidth',minWid, ...
                                    'Annotate','extents')
%%

% wanna raise the data by the minimum so that findpeaks works on positive
% data (won't work on stictly negative data otherwise) 
offset = abs(min(-intrfc_unique(:,2)));

figure; 
plot(intrfc_unique(:,1),-intrfc_unique(:,2)+offset,'o')
hold on 

                                
% finding valleys by inversing interface (then adding offset to make values
% positive) 
[vlys,v_locs] = findpeaks(-intrfc_unique(:,2)+offset,intrfc_unique(:,1), ...
                                    'MinPeakProminence',minProm, ...
                                    'Threshold',thresh, ...
                                    'MinPeakHeight',minHeight, ...
                                    'MinPeakDistance', minDis, ...
                                    'MinPeakWidth',minWid, ...
                                    'Annotate','extents');

scatter(v_locs,vlys,'filled')

% changing the offset back 
vlys = -1*(vlys-offset); 
                                
%
% plotting interface + peaks & vallyes

figure('position', [70 800 1400 300]);
font_size = 18; 

% plotting contour 
plot(intrfc_t,intrfc_r,'LineWidth',1,'Color','k')
hold on 
% plotting peaks 
scatter(locs,pks,'filled')
scatter(v_locs,vlys,'filled')
% plotting finger lengths (prominences) 
%plot([locs locs]', [pks-proms pks]','b','LineWidth',1)


xlabel('$\theta$ [rad]','Interpreter','latex','FontSize',font_size)
ylabel('$r$ [mm]','Interpreter','latex','FontSize',font_size)
set(gca,'XTick',0:pi/2:2*pi) 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'},'FontSize',font_size)
ylim([25 55])
set(gca,'TickLabelInterpreter','latex')



title(['Number of peaks = ' num2str(length(pks))]) % the "\rm" in the beginning of the string is to make title not bold (default)

legend('interface','peaks','prominences',...
       'location','South','FontSize',font_size,'Orientation','horizontal')


%% peaks for lambda_c sinosoid 

[pks_sine,locs_sine] = findpeaks(y,x);
length(pks_sine)


%% transform contour back from polar to cartesian coordinates 


%imR = PolarToIm(imP, rMin, rMax, Mr, Nr)

% transforming from polar (r,theta) to cartesian (x,y): 
% x = r cos(theta) 
% y = r sin (theta) 

% scatter(locs,pks,'filled')
% scatter(v_locs,vlys,'filled')

xcoor = intrfc_r .* cos(intrfc_t); 
ycoor = intrfc_r .* sin(intrfc_t); 

pks_x = pks .* cos(locs); 
pks_y = pks .* sin(locs); 

vlys_x = vlys .* cos(v_locs); 
vlys_y = vlys .* sin(v_locs); 

figure; 
plot(xcoor,ycoor,'.')
hold on
scatter(pks_x,pks_y,'filled')
scatter(vlys_x,vlys_y,'filled')

