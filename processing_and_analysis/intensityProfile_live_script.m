addpath('natsortfiles')
addpath('data_processing_functions')


% Set data directory and path
dataDirPath = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-51_021423_7mLmin_130steps_1600usDelay_22fps'; 
%dataDirPath = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-22r_012723_7mLmin_noShear_22fps_O17_I15';
dir0 =  dir(dataDirPath); % data dirctory (enclosing folder of expt)
dir0s = natsortfiles(dir0); 

% Load background 
f_bkrnd_idx = 40; 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);
bkrnd = im2single(imread(bkrnd_path));

% Load image frame 
fi = 785;  
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));



brightnessFactor = 0.5; % scaling intensity values of image to make it more visible
imgd = imadjust(img./bkrnd*brightnessFactor); % automatically adjusting contrast after multiplying by factor to increase brightnesss

% Uncomment to show original (uncropped) image after background division 
figure; 
imshow(imgd); 
Unwrap image from circular to cartesian 
% unwrapping to circular
d = 4000; 
R = round(d/2);
rMin = 0.5; 

imU = unwrapToCircular(single(imgd),R,rMin);

figure; 
imshow(imU)
set(gca,'YDir','normal')
Choose a finger
I do so by opening the previous image in a figure window and zoom in on a finger and find the corresponding coordinates for the intensity profile tracking. 
x0 = 9830; 
y0 = 820; 
width = 340;
height = 250; 
rect = [x0, y0, width, height]; 

fingerRegion = imcrop(imU,rect); 
figure; 
imshow(fingerRegion)
set(gca,'YDir','normal')

figure; 
imshow(imU)
set(gca,'YDir','normal')
hold on 
rectangle('Position',rect,'EdgeColor','r','LineWidth',1)
Set intensity profile coordinates 
yix = 110; 
xi = [10, 330]; 
yi = [yix, yix];

c = improfile(fingerRegion,xi,yi);

h = figure; 
subplot(1,2,1)
imshow(fingerRegion)
set(gca,'YDir','normal')
hold on 
plot(xi,yi,'s-r','LineWidth',1.2)
hold off
subplot(1,2,2)
plot(c)

saving_path = '/Volumes/Pistachio/set 8 - stability phase diagram - O4I 10 and O14 I15/set 8 - q 7 mLmin cut/exp8-51_021423_7mLmin_130steps_1600usDelay_22fps/exp8-51 - processing & analysis/intensity measurements/';
%exportgraphics(h,sprintf([saving_path,'intensityCut_fi',num2str(fi),'_yi',num2str(yi(1)),'.tif']),'Resolution',200)
Now, move along finger and get intensity profile for all of them 

yis = 95:10:180;
length(yis)
loop_save_path = ['IntensityProfileAnalysis/','exp',expt,'_',direction,'/'];

% Create the colormap matrix
colormapMatrix = parula(length(yis));
alphaVal = 0.5; 

% Create the figure outside the loop
hFig = figure;

% Create subplots (axes) outside the loop
ax1 = subplot(1,2,1);
imshow(fingerRegion);
set(ax1, 'YDir', 'normal');
xlabel('x-position [pixel]')
hold(ax1, 'on');  % Hold for ax1

ax2 = subplot(1,2,2);
xlabel('x-position [pixel]')
ylabel('Normalized intensity')
hold(ax2, 'on');  % Hold for ax2

for i = 1:length(yis)
    yi = [yis(i), yis(i)];
    c = improfile(fingerRegion, xi, yi);

    % Plotting on the first axes (ax1)
    plot(ax1, xi, yi, 's-', 'Color', colormapMatrix(i, :), 'LineWidth', 1.2);

    % Plotting on the second axes (ax2)
    plot(ax2, c, 'Color', [colormapMatrix(i, :) alphaVal],'LineWidth', 1.2);

    % Save the current figure
    exportgraphics(hFig, sprintf([loop_save_path, 'intensityCut_fi', num2str(fi), '_yi', num2str(yi(1)), '.tif']), 'Resolution', 350);

    pause(1); % Optional: Adds a delay to let you see the plot progress through the iterations
end





