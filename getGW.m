%
% this script gets the WG (or GW) fraction of a fluid given its viscosity 
%
%
%%%%%%%%%%%%%%%%%%

%% Searching for fraction using viscosity 

clc; 
eta_desired = 203.61; % [cP] enter viscosi ty i'm trying to find the corresponding GW (or WG) fraction for 
mu=0; 
eta_desired = eta_desired/1000; % [Pa-s] 
weight_frac0 = 0; % initial starting point
tol = 0.000005; 
T = 21; 

while(abs(mu - eta_desired) > tol)
    weight_frac0 = weight_frac0 + 0.000001; 
    [rho, mu] = densityViscosityWaterGlycerolSolution(weight_frac0, T); 
end 

p_gw = weight_frac0; % GW of fluid at eta_desired 
p_wg = 1- weight_frac0; % WG

sprintf('Percentage GW = %0.4f at eta = %0.2f  cP and rho = %0.4f g/mL', p_gw, mu*1000,rho/1000)


%% Searching for fraction using density 

rho_desired = 1.2532; 
weight_frac0 = 0.1; % initial starting point
rho_desired = rho_desired * 1000; 
rho = 0; 
tol = 0.003; 

while(abs(rho - rho_desired) > tol)
    weight_frac0 = weight_frac0 + 0.00001; 
    [rho, mu] = densityViscosityWaterGlycerolSolution(weight_frac0, 23); 
end 

p_gw = weight_frac0; % GW of fluid at eta_desired 
p_wg = 1- weight_frac0; % WG

sprintf('Percentage GW = %0.4f at eta = %0.2f  cP and rho = %0.4f g/mL', p_gw, mu*1000,rho/1000)

%% 

% formula: m2 = m1 * (p1 - 1) / (p2 - 1)
% where: 
% m1 is mass of fluid initially 
% p1 is % WG of fluid initially
% p2 is % WG of fluid desired 
% m2 total mass of fluid after adding water 

p1 = 0.1699
p2 = 0.1844; 

frac = (p1 - 1) / (p2 - 1)
