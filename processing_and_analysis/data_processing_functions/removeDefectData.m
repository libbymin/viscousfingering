function [intrfc_t2, intrfc_r2] = removeDefectData(intrfc_t,intrfc_r,defectRanges)


no_defects = size(defectRanges,1); % each defect occupies a row

intrfc_t2 = intrfc_t; 
intrfc_r2 = intrfc_r; 


for i = 1:no_defects
    intrfc_t2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
    intrfc_r2(intrfc_t > defectRanges(i,1) & intrfc_t < defectRanges(i,2)) = [];
end


end
