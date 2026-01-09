


X = [1 5; 3 6; -10 0; 10 -4; -6 2; -6 -4]; 

figure; 
plot(X(:,1),X(:,2),'o','MarkerFaceColor','r')
xlim([-15,15])
ylim([-15,15])



% hold on 
% 
% [R,C,Xb]=ExactMinBoundCircle(X); % R = radius, C = centroid 
% 
% viscircles(C, R,'Color','k')