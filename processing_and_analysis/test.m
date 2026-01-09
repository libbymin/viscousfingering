


usDelay = [800 1200 3200 4200];
omeg = [40.48 27.3 20.65 7.97];

figure; 
plot(usDelay,omeg,'-o')
xlim([0 5000])
ylim([0 50])


%%

q   = [1.2,   2.5,     5,   10];
ton = [19.5, 4.64, 2.325, 1.55];

figure

%%

a = 27.67;
b = -2.377; 
c = 1.555; 

q = 0.5; 

ton_estimate = a*q^b + c