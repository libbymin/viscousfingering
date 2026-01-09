% Centroid errors / estimating uncertainty on Ri & Ro -> propagating 




% file: centroid_data.mat: 'centroid_data','fics','x_c','y_c','innerDyed'
% centroid_data = [fi, x_centroid, y_centroid, radius]

xc = centroid_data(:,2); 
yc = centroid_data(:,3);

var_max = sqrt((max(xc) - x_c)^2 + (max(yc)-y_c)^2) / pixelTomm; 
var_min = sqrt((min(xc) - x_c)^2 + (min(yc)-y_c)^2) / pixelTomm; 

var_tot = var_max + var_min; 

r_err = var_tot / 2; 

