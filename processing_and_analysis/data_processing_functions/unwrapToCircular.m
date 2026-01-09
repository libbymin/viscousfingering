function imP = unwrapToCircular(img,R,rMin)
% unwraps image with circular pattern (transform image from cartesian 
% coordiantes with coordinates y vs. x to polar, r vs. theta) 
% Inputs: imgc = cropped image to be unwrapped
%         R -- for square image of length d, R = d/2 (it'll be also the
%              radius of the circle enclosed by the square)
%         rMin: inner radius of the ring around interface that will be
%               wnwrapped. has to be < 1 (rMin = 0 unwraps the whole image)
% Outputs: imP = image (matrix) with dimension MxN, M points along the r
%                axis and N points along the theta axis 

% Using this function: (got it from MATLAB file exchange)
% imP = ImToPolar (imR, rMin, rMax, M, N)
% ImToPolar converts rectangular image to polar form. The output image is 
% an MxN image with M points along the r axis and N points along the theta
% axis. The origin of the image is assumed to be at the center of the given
% image. The image is assumed to be grayscale.
% Bilinear interpolation is used to interpolate between points not exactly
% in the image.

rMax = 1;   % bc/ the interface is already so close to the edge of cropped image

% takes a very long time, but this is the highest resolution I can get
% since it does zero reduction to size of Cartesian image
M = R; 
N = round(2*pi*R); 

% do the following if image intensity values aren't already normalized: 
% imgc_norm = double(imgc)/255.0; 
% imP = ImToPolar(imgc_norm, rMin, rMax, M, N);

img(img > 1) = 1; 
imP = ImToPolar(img,rMin,rMax,M,N); 
imP = imP';

end 