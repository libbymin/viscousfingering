function bkrnd = get_bkrnd_img(f_bkrnd_idx,dataDirPath,dir0s)

% created on 08.18.22
% just a few lines to read image file by connecting paths 


% background filename from directory path 
bkrnd_dir = dir0s(f_bkrnd_idx).name; % name of the background image file in directory
bkrnd_path = strcat(dataDirPath,'/', bkrnd_dir);
bkrnd = im2single(imread(bkrnd_path));

end