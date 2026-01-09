% for debugging 


Single = sin((1:365)'*(1:39)*2*pi/3650);                % Create Data
figure(1)
plot(Single')                                           % Without Independent Variable
grid
xlabel('Load in Kips')
ylabel('Percentage')
xv = linspace(0, 1, size(Single,2));
figure(2)
plot(xv, Single)                                        % With Independent Variable
grid
xlabel('Load in Kips')
ylabel('Percentage')