function imgc = cropImg(imgd,x_center,y_center,R)
% created on 02.22.22 
% crops the loaded image to a narrower region encompassing the inner-outer
% fluid interface 
%
% Inputs: imgd = image to be cropped (matrix of intensity values)
%         x_center = x-coordinate of the center (of pattern/circle
%                    encompassing it/typically where tube is in expt)
%         y_center = y-coordinate of the center 
%         R = radius of the region to be cropped (slightly bigger than that
%             of the circle encompassing interface) [pixels]
%
% Outputs: imgc = cropped image, 2d matrix of size 2R x 2R 
%
%%%%%%%%%%%%%%


% cropped image will be a square; xmin & ymin are the bottom left
% coordinates of the cropped image 
xmin = x_center - R; 
ymin = y_center - R; 

imgc = imcrop(imgd,[xmin ymin R*2 R*2]); % [xmin ymin width height]

end 