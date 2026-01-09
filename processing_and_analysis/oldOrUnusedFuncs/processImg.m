function [imPt, Iblur] = processImg(imP,thresh)
% binarizes image using a threshold value, then smoothes it using a
% Gaussian filter 
% Inputs: imP = image
%         thresh = threshold value for binarization (should evaluate this 
%                  by eye / trial & error by comparing result of this 
%                  function & the unprocessed image 
% Outputs: imPt = binarized image
%          Iblur = blurred/smoothed image 


% binarizing using threshold value thresh
imPt = imP;

imPt(imP<thresh) = 0; 
imPt(imP>=thresh) = 1; 

% figure; 
% imshow(imPt)
% set(gca,'YDir','normal')

% smoothing using Gaussian filter 
Iblur = imgaussfilt(imPt,2); 

%% updated / added on 05.30.22

Iblur(Iblur<thresh) = 0; 
Iblur(Iblur>=thresh) = 1; 

end 