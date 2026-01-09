


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% CHANGE ME %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

f_bkrnd_idx = 4; 

fi = 30;  % arbitrary frame on which to test processing&analysis parameters, frame_i
d = 3700; %4500; 
thresh = 0.37; 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

bkrnd = get_bkrnd_img(f_bkrnd_idx,dataDirPath,dir0s);

% select an arbitrary late frame from directory to check brightness factor
img_dir = dir0s(fi).name;
img_path = strcat(dataDirPath,'/', img_dir);

% loaded figure should have data type "single". if instead i load an image
% with type "uint16" or "uint8" or anything else that's not single, then I
% should use the im2single command instead
img = im2single(imread(img_path));


brightnessFactor = 0.5; % scaling intensity values of image to make it more visible
imgd = imadjust(img./bkrnd*brightnessFactor); % automatically adjusting contrast after multiplying by factor to increase brightnesss


imgc = imcrop(imgd,[x_c-d/2 y_c-d/2 d d]); % [xmin ymin width height]
figure; imshow(imgc)


R = round(d/2);
Rmm = R/pixelTomm;


% rMin is the smaller radius of the ring in image that will get unwrapped 
rMin = 0.2;
% thresh_low = 0.58; 


Iblur4 = processImg2(imgc,thresh);


figure; 
imshow(Iblur4)


%%

imP2 = unwrapToCircular(single(imgc),R,rMin);


%%
t = linspace(0,2*pi,n); 
r = linsapce(0,ceil(max(intrfc_r)),m);

[T, R] = meshgrid(t,r); 


figure; 
surf(T,R,imP2,'EdgeColor','none')
view(2)
colorbar



%%


m = size(imP2,1); 
n = size(imP2,2); 

figure; 
imshow(imP2)

set(gca,'YDir','normal')

axis on 

xticks(linspace(0,n,5))
xticklabels({'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})

yticks(linspace(0,m,4));
yticklabels(num2str(linspace(0,max(intrfc_r),4)))

set(gca,'TickLabelInterpreter','latex')
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')

hold on 
plot(intrfc_t,intrfc_r,'LineWidth',1)
hold off


%%

set(gca,'YDir','normal')
xticks(0:pi/2:2*pi)
% set(gca,'XTick',0:pi/2:2*pi) % to make x-axis units in radians 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'},'UniformOutput',false)
set(gca,'TickLabelInterpreter','latex')

%%

hold on 
plot(intrfc_t,intrfc_r,'LineWidth',1)
ylim([0,ceil(Rmm)])
xlabel('$\theta$','Interpreter','latex')
ylabel('$r$ [mm]','Interpreter','latex')
set(gca,'XTick',0:pi/2:2*pi) % to make x-axis units in radians 
set(gca,'XTickLabel',{'0','$\pi/2$','$\pi$','$3\pi/2$','$2\pi$'})
set(gca,'TickLabelInterpreter','latex')

hold off



%%
stats = regionprops('table',Iblur4,'Centroid','MajorAxisLength','MinorAxisLength');


centers = stats.Centroid;
diameters = mean([stats.MajorAxisLength stats.MinorAxisLength],2);

% choosing the larger diameter of all the possible ones it could detect bc
% usually the smaller ones chosen are bubbles / artifacts 
centroid_diam = diameters(diameters == max(diameters)); 
centroid_center = centers(diameters == max(diameters),:); 
radius = centroid_diam/2;


figure; imshow(imgc)
hold on
viscircles(centroid_center,radius);
hold off

