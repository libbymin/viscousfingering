function [x_centroid,y_centroid,radius,circularity] = findExptCentroid(imgd,xmin,ymin,d,innerDyed,PLOT)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Created on 08.04.22
%
% findingExptCenter.m using circularity of interface pattern as a metric to
% identify experiment center 
%
% if PLOT == 1, generates figure of cropped image with best-fit circle
% drawn 
%
% Inputs: 
%        imgd: (uncropped) image after division by background 
%        xmin & ymin: top left corner of cropped region coordinates 
%        d: size of cropped region (will be width = d & height = d) 
%        innerDyed: boolyan yes/no 1/0
%        PLOT: if == 1 will generate a figure 
% 
% Outputs: 
%           x_centroid = x-coordinate of circular fit 
%           y_centroid = y-coordinate of circular fit 
%           radius = 
%           s = region props object (from it can obtain properties such as
%               perimiter, circularity, etc) 
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%% Process image 

% Crops image
imgc = imcrop(imgd,[xmin ymin d d]);

% Binarize image
if innerDyed == 1
    Iblur4 = imbinarize(abs(1-imgc));
else
    Iblur4 = processImg2(imgc,thresh);
end

%% Plot closest circle & its circularity

%s = regionprops('table',Iblur4,'Centroid','Circularity','MajorAxisLength','MinorAxisLength','FilledArea','Area','BoundingBox');
s = regionprops('table',Iblur4,'Centroid','Circularity','MajorAxisLength','MinorAxisLength');
centers = s.Centroid; 
diameters = mean([s.MajorAxisLength s.MinorAxisLength],2);
circularities = s.Circularity; 


%%%%%%%%%%%%%%%% Change to code on 08.09.23 %%%%%%%%%%%%%%%%
% Select circles above a thershold size 
inletSizeApprox = 150; 
selected_indices = find(diameters > inletSizeApprox);

% Extract information for the chosen circles
centroid_diams = diameters(selected_indices);
centroid_centers = centers(selected_indices, :);
centroid_centrality = sum(abs(centroid_centers - length(Iblur4)/2), 2);

centroid_idx = find(centroid_centrality == min(centroid_centrality));

radius = centroid_diams(centroid_idx)/2; 
centroid_center = centroid_centers(centroid_idx,:); 
circularity = circularities(centroid_idx); 

% centroid_diam = diameters(diameters == max(diameters));
% centroid_center = centers(diameters == max(diameters),:);
% 
% radius = centroid_diam/2;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Plotting circle & centroid on cropped image
exp_centroid = centroid_center; %+ [xmin ymin];
x_centroid = exp_centroid(1);
y_centroid = exp_centroid(2);

if PLOT == 1
    imshow(imgc,'Border','loose');
    hold on
    plot(x_centroid,y_centroid,'ro','LineWidth',2)
    viscircles(exp_centroid,radius);
    hold off
end

%saveas(f,[dataDirPath,dirCentroid,'centroid_fi_' num2str(fi) '.tif'])

end 


