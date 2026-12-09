
%% ME450 - Experimental Heat Transfer Coefficient
% Calculates h using T2 and T4.
% Plots h versus time only.
% No uncertainty propagation.

clear;
clc;
close all;

%% 1. READ CSV DATA

filename = 'readVals_20261119_164306 copy.csv';

data = readtable(filename, 'VariableNamingRule', 'preserve');

% Extract temperatures and time
T2 = data.("Thermistor 2");
T4 = data.("Thermistor 4");
T_spray = data.("Thermistor 5");
time = data.("Time (s)");

%% 2. GEOMETRY

% Sample diameter [m]
D = 15.0e-3;

% Cross-sectional area [m^2]
A = pi*D^2/4;

% Thermistor positions measured from the surface [m]
x4 = 10.0e-3;   % T4: 10 mm from surface
x2 = 30.0e-3;   % T2: 30 mm from surface

% Distance between T2 and T4 [m]
L = x2 - x4;

%% 3. MATERIAL PROPERTIES

k = 51.9;  % 1018 steel [W/(m*K)]

%% 4. CALCULATE HEAT TRANSFER COEFFICIENT

% Temperature difference between T2 and T4 [K]
DeltaT = T2 - T4;

% Temperature gradient [K/m]
Gradient = DeltaT ./ L;

% Extrapolated surface temperature [deg C]
T_surface = T4 - Gradient*x4;

% Temperature difference between surface and spray [K]
Contact_dT = T_surface - T_spray;

% Heat transfer rate using Fourier's law [W]
Q = k*A.*Gradient;

% Heat transfer coefficient using Newton's law [W/(m^2*K)]
h = Q ./ (A.*Contact_dT);

%% 5. PLOT h ONLY

figure;

plot(time, h, 'LineWidth', 2);

grid on;
xlabel('Time (s)');
ylabel('Heat Transfer Coefficient, h [W/(m^2 K)]');
title('Heat Transfer Coefficient vs. Time');

%% 6. CHECK FINAL VALUE

fprintf('Final heat transfer coefficient: %.4f W/(m^2 K)\n', h(end));
