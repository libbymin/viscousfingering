function [centroid_data,x_c,y_c] = findCentroidAllFrames(fics,bkrnd,dir0s,dataDirPath,expt,xmin,ymin,d,innerDyed,PLOT,SAVE)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Written by Samar on 08.02.23
% Last edit 08.30.23
%
% Description: 
%
%
% Inputs
%   fics (1D array): expt frames (fi's) on which to loop finding centroid
%   for each 
%   PLOT: = 1 if I want to plot results; anything else otherwise 
%   SAVE: same ^ 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

addpath('data_processing_functions');
addpath('centroid_functions');

[dirAnalysis, dirCentroid, ~, ~, ~,~,dirMATLAB,~] = getSubDirectories(expt);

brightnessFactor = 0.5;
thresh = 0.5; 

centroid_data = zeros(length(fics),4); 

fig_position = [-800, 400, 650, 750];

if PLOT == 1
    fig = figure('Position',fig_position); 
else
    fig = figure('Position',fig_position,'Visible','off');
end 


for i = 1 :length(fics)
    fi = fics(i);
    
    % Load image in frame i (fi = frame index in directory) 
    f_name = dir0s(fi).name; % name of frame inside expt directory
    f_path = strcat(dataDirPath,'/', f_name); % total path of frame
    img = im2single(imread(f_path));
    
    % Divide image by background [divided image = imgd]
    imgd = imadjust(img./bkrnd*brightnessFactor); % automatically adjusting contrast after multiplying by factor to increase brightnesss

    %{
    %%%%%%%%%%%%%%%% Change to code on 08.09.23 %%%%%%%%%%%%%%%%
    % Crop
    imgc = imcrop(imgd,[xmin ymin d d]); % [xmin ymin width height]

    % processing
    if innerDyed == 1
        %imgcb = imbinarize(abs(1-imgc));
        %Iblur4 = abs(1-imgcb);
        Iblur4 = imbinarize(abs(1-imgc));
    else
        Iblur4 = processImg2(imgc,thresh);
        
    end
    %imM = double(Iblur4);    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %}

    % Find centroid
    [x_cent_cropped,y_cent_cropped,radius,~] = findExptCentroid(imgd,xmin,ymin,d,innerDyed,PLOT);
    x_centroid = x_cent_cropped + xmin;
    y_centroid = y_cent_cropped + ymin;

    %if PLOT == 1
    title({['fi = ' num2str(fi)], ...
        ['(x,y)_{centroid} = (' num2str(x_centroid) ', ' num2str(y_centroid) '), radius = ' num2str(radius) ' pixels']});
    set(fig, 'Position', fig_position, 'Units', 'pixels');
    drawnow('nocallbacks'); % Force update the figure without callbacks
    %end

    if SAVE == 1
        saveas(fig,[dataDirPath,dirCentroid,'centroid_fi_',num2str(fi),'.tif'])
    end

    %     img_seg = imcrop(Iblur4,[x_centroid y_centroid 2.2*radius 2.2*radius]);
    %     area = sum(sum(img_seg));
    centroid_data(i,1) = fi;
    centroid_data(i,2) = x_centroid;
    centroid_data(i,3) = y_centroid;
    centroid_data(i,4) = radius;   
%     centroid_data(i,5) = circularity; 
end 


x_c = mean(centroid_data(:,2));
y_c = mean(centroid_data(:,3));


%% Plot centroid coordinates vs. frames & save (optional) 

if PLOT == 1
    figure;
    plot(centroid_data(:,1),centroid_data(:,2),'-o',centroid_data(:,1),centroid_data(:,3),'-o')
    xlabel('fi')
    ylabel('location of centroid coordinate [pixel]')
    legend('x_c','y_c')
    title(['<(x,y)_{centroid}> = (' num2str(round(x_c)) ', ' num2str(round(y_c)) ')'])
end
if SAVE == 1
    saveas(gcf,[dataDirPath,dirAnalysis,'average_centroid.tif'])
    save([dataDirPath,dirMATLAB,'centroid_data.mat'],'centroid_data','fics','x_c','y_c','innerDyed','d','xmin','ymin')
end


end 

