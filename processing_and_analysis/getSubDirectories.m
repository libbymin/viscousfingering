function [dirAnalysis, dirCentroid, dirProsIntrfc, dirAnaIntrfc, dirLf,dirWvlngth,dirMATLAB,dirLfVarCent] = getSubDirectories(expt)

% analysis directory 
dirAnalysis = ['/exp' expt ' - processing & analysis/'];
dirCentroid = [dirAnalysis 'centroid/'];
dirProsIntrfc = [dirAnalysis 'processed interface/'];
dirAnaIntrfc = [dirAnalysis 'analyzed interface/'];
dirLf = [dirAnalysis 'finger length & wavelength/'];
dirWvlngth = [dirAnalysis 'fourier transform for wavelength/'];
dirMATLAB = [dirAnalysis 'matlab data/'];
dirLfVarCent = [dirAnalysis 'finger length & wavelength - variable centroid/'];

end