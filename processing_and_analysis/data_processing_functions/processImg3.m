function Iblur4 = processImg3(imP,thresh_low,thresh_high)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% created on 08.18.22 - copy from processImg2.m function,
% but processes an image after unwrapping it first 
%
%
% Assumes cropped region is a square with side d. 
% 
% Inputs: imgd   = image after dividing by background & adjusting contast
%         thresh = threshold value for binarization 
%         xmin   = x-coordinate of bottom left corner of the cropped region
%         ymin   = y-coordinate of top left corner of cropped region 
%         d      = side length of cropped region 
%
% Outputs: Iblur3 = final processed image 
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% cropped image will be a square; xmin & ymin are the bottom left
% coordinates of the cropped image 
%imgc = imcrop(imgd,[xmin ymin d d]); % [xmin ymin width height]
% figure; 
% imshow(imgc)

% adjusting contrast
imga = imadjust(imP);

% binarizing
%thresh = 0.4196;
imgb = imga; % imgb is the binarized image according to thresh

% imgb(imga<thresh) = 0; 
% imgb(imga>=thresh) = 1;

imgb(imga<thresh_low) = 0; 
imgb(imga>=thresh_high) = 0;
imgb(imgb>=thresh_low) = 1; 

% smoothing using Gaussian filter 
Iblur = imgaussfilt(imgb,3); 

% clearing outer interface/any "borders" 
%Iblur2 = imclearborder(Iblur);
% figure; 
% imshow(Iblur2)

% filling holes / inner small empty regions (just some cleaning) 
Iblur3 = imfill(Iblur,'holes');
%imshow(Iblur3)


% if needed, additional thresholding
% Iblur3(Iblur3<thresh) = 0; 
% Iblur3(Iblur3>=thresh) = 1; 

% getting rid of small holes (more denoising) 
Iblur4 = bwareaopen(Iblur3, 200);

end 