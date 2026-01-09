function [intrfc_t,intrfc_r] = findInterface(img,R,rMin,pixelTomm)
% takes in a binarized image & finds a single level (lowest) contour 
% Inputs: img = image (typically binarized and smoothed)
%         R = see other functions... 
%         rMin = .... 
%         pixelTomm = conversion/scaling factor 
% Ouputs: intrfc_t = theta coordinates of interface 
%         intrfc_r = r coordinates of interface 
%
% last updated 03.01.22 by Samar: [bug fix] 
%   changed indexing in last two lines from 
%       intrfc_t = cc(1,vals_max_idx+1:max(vals)+1);
%   to
%       intrfc_t = cc(1,vals_max_idx+1:vals_max_idx+max(vals));    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

R_mm = R/pixelTomm; % 1 mm = 16 pixels (or whatever conversion factor)
rMin_mm = rMin*R_mm; % [mm] 
rMax_mm = R_mm; % [mm]

n = size(img,1); % number of rows in image matrix 
m = size(img,2); % number of columns in image matrix 

v = [0.05,0.05]; % this means get the contours at only one level

M = R; 
N = round(2*pi*R); 

rcoor = linspace(rMin_mm,rMax_mm,M); 
tcoor = linspace(0,2*pi,N); 

% % cropping out tube part from theta linspace 
% tcoor = tcoor1; 
% %tcoor(xstart:xend) = []; 

[theta,r] = meshgrid(tcoor,rcoor); 

cc = contour(theta,r,img,v,'Visible', 'off');

% since i get more than one contour at the 0.05 level, i want to choose the
% largest one, which typically is the first... (have yet to find a case
% where it's not)
vertices = cc(1,:) == 0.05; % if it's a value of concentration it's bounded by 0&1
vals = cc(2,vertices);

vals_max_idx = find(cc(2,:) == max(vals));

% intrfc_t = cc(1,2:vals(1)+1); % theta coordinates of interface (t for theta)
% intrfc_r = cc(2,2:vals(1)+1); 

intrfc_t = cc(1,vals_max_idx+1:vals_max_idx+max(vals)); % theta coordinates of interface (t for theta)
intrfc_r = cc(2,vals_max_idx+1:vals_max_idx+max(vals)); 


end 