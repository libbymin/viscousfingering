addpath('natsortfiles')
addpath('data_processing_functions')

% Set data directory and path
dataDirPath1 = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-22r_012723_7mLmin_noShear_22fps_O17_I15';
dataDirPath2 = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-51_021423_7mLmin_130steps_1600usDelay_22fps';

fi1 = 585;  
fi2 = 785; 

figure;
subplot(1,2,1)
imgd1 = loadimageOG(dataDirPath1,fi1);
title('No shear')
subplot(1,2,2)
imgd2 = loadimageOG(dataDirPath2,fi2);
title('With shear')


expt = '8-22r';
direction = 'transverse';

%%

% unwrapping to circular
d = 4000; 
R = round(d/2);
rMin = 0.5; 

imU1 = unwrapToCircular(single(imgd1),R,rMin);
imU2 = unwrapToCircular(single(imgd2),R,rMin);

figure;
subplot(2,1,1)
imshow(imU1)
title('No shear')
set(gca,'YDir','normal')
subplot(2,1,2)
imshow(imU2)
title('With shear')
set(gca,'YDir','normal')

%%
% x0 = 5185; 
% y0 = 1050; 

x1 = 5100; 
y1 = 700; 

x2 = 9780; 
y2 = 700; 

width = 450;
height = 450; 

rect1 = [x1, y1, width, height]; 
fingerRegion1 = imcrop(imU1,rect1); 

rect2 = [x2, y2, width, height]; 
fingerRegion2 = imcrop(imU2,rect2); 


figure; 
subplot(1,2,1)
imshow(fingerRegion1)
set(gca,'YDir','normal')
subplot(1,2,2)
imshow(fingerRegion2)
set(gca,'YDir','normal')

figure; 
subplot(2,1,1)
imshow(imU1)
set(gca,'YDir','normal')
hold on 
rectangle('Position',rect1,'EdgeColor','r','LineWidth',1)
subplot(2,1,2)
imshow(imU2)
set(gca,'YDir','normal')
rectangle('Position',rect2,'EdgeColor','r','LineWidth',1)
hold off 


%%

xi = [40, 280]; 
yi = [110, 110];

c1 = improfile(fingerRegion1,xi,yi);
c2 = improfile(fingerRegion1,xi,yi);

h = figure; 
subplot(2,2,1)
imshow(fingerRegion1)
set(gca,'YDir','normal')
hold on 
plot(xi,yi,'s-r','LineWidth',1.2)
hold off
subplot(2,2,2)
plot(c1)
subplot(2,2,3)
imshow(fingerRegion2)
set(gca,'YDir','normal')
hold on 
plot(xi,yi,'s-r','LineWidth',1.2)
hold off
subplot(2,2,4)
plot(c2)

%saving_path = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-22r_012723_7mLmin_noShear_22fps_O17_I15/exp8-22r - processing & analysis/intensity measurements/';
%saving_path = ['IntensityProfileAnalysis/','exp',expt,'_',direction,'/'];

%
%exportgraphics(h,sprintf([saving_path,'intensityCut_fi',num2str(fi),'_yi',num2str(yi(1)),'.tif']),'Resolution',200)




