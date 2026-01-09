function Iblur4 = processImg2(imgc,thresh)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% created on 08.09.22 - copy from processImg.m function, 
% but does more of the image processing in a single function
% just migrating more from the script to the function 
%
% Assumes cropped region is a square with side d. 
% 
% Inputs: imgc   = image after dividing by background & adjusting contast
%         thresh = threshold value for binarization 
%         dyedFluid = boolyan; if 1 then inner is dyed; if 2 (or 0 or
%         anything else, then the OUTER fluid is the dyed one) 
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
imga = imadjust(imgc);

% binarizing
%thresh = 0.4196;
imgb = imga;

% if dyedFluid == 1
%     imgb = abs(1-imga);
% else
%     imgb = imga; % imgb is the binarized image according to thresh
% end

imgb(imga<thresh) = 0;
imgb(imga>=thresh) = 1;


% smoothing using Gaussian filter 
Iblur = imgaussfilt(imgb,3); 

% clearing outer interface/any "borders" 
Iblur2 = imclearborder(Iblur);

% figure; 
% imshow(Iblur2)

% filling holes / inner small empty regions (just some cleaning) 
Iblur3 = imfill(Iblur2,'holes');
%imshow(Iblur3)


% if needed, additional thresholding
Iblur3(Iblur3<thresh) = 0; 
Iblur3(Iblur3>=thresh) = 1; 

% getting rid of small holes (more denoising) 
Iblur4 = bwareaopen(Iblur3, 200);

end 