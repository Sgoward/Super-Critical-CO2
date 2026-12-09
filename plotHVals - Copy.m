
%% ME450 - Experimental Heat Transfer Calculation
% Calculates Q and h from one set of measured temperatures.
%
% Method:
% 1. Calculate temperature difference between T1 and T4.
% 2. Calculate temperature gradient.
% 3. Extrapolate the surface temperature.
% 4. Calculate contact temperature difference.
% 5. Calculate Q using Fourier's law.
% 6. Calculate h using Newton's law of cooling.
% 7. Propagate measurement uncertainties.
%
% Assumptions:
% - Linear temperature gradient.
% - Negligible radial heat losses.
% - Independent original measurement uncertainties.
% - T1 and T4 are used for the gradient calculation.
%
% Equations:
% Q = k*A*(T4-T1)/L
% h = k*(T4-T1)/(L*(T_surface-T_spray))

clear;
clc;
close all;

%% 1. INPUT MEASUREMENTS
% EDIT THESE VALUES FOR EACH EXPERIMENT

% Measured thermistor temperatures [deg C]

filename = 'readVals_20261119_164306 copy.csv';

data = readtable(filename,'VariableNamingRule','preserve');

% Read CSV file

% Iterate through each row
hold on
for i = 1:height(data)
    T1 = data.("Thermistor 1")(i);
    T1_error = data.("Thermistor 1 Error")(i);
    T2 = data.("Thermistor 2")(i);
    T2_error = data.("Thermistor 2 Error")(i);
    T3 = data.("Thermistor 3")(i);
    T3_error = data.("Thermistor 3 Error")(i);
    T4 = data.("Thermistor 4")(i);
    T4_error = data.("Thermistor 4 Error")(i);
    time = data.("Time (s)")(i);

    fprintf('Row %d:\n', i);
    fprintf('  Time = %.6f s\n', time);
    fprintf('  T1 = %.2f\n', T1);
    fprintf('  T2 = %.2f\n', T2);
    fprintf('  T3 = %.2f\n', T3);
    fprintf('  T4 = %.2f\n', T4);
    
    % Measured spray temperature [deg C]
 
T_spray = data.("Thermistor 5")(i);
T_spray_error = data.("Thermistor 5 Error")(i);


% Cylinder diameter [mm]
D_mm = 10.0;

% Measured spacing intervals [mm]:
% Surface -> T1
% T1 -> T2
% T2 -> T3
% T3 -> T4
deltaX_mm = [10; 10; 10; 10];

%% 2. MEASUREMENT UNCERTAINTIES

% Thermistor uncertainty [deg C]
sigma_T = max([T1_error, T2_error, T3_error, T4_error])

% Spray temperature uncertainty [deg C]
T_spray_error = 0.5;

% Diameter uncertainty [in]
sigma_D_in = 0.010;

% Individual spacing uncertainty [in]
sigma_deltaX_in = 0.010;

% Convert uncertainties to SI units
sigma_D = sigma_D_in * 0.0254;
sigma_deltaX = sigma_deltaX_in * 0.0254 * ones(4,1);

%% 3. MATERIAL PROPERTIES

k = 51.9;       % W/(m*K), 1018 steel
sigma_k = 0;    % Assumed exact

%% 4. GEOMETRY CALCULATIONS

% Convert measured geometry to meters
D = D_mm / 1000;
deltaX = deltaX_mm / 1000;

% First thermistor distance from surface
x1 = deltaX(1);
x1_err = sigma_deltaX(1);

% Distance between T1 and T4
% Consists of spacing intervals 2, 3, and 4
[L, L_err] = adderr( ...
    deltaX(2:4), sigma_deltaX(2:4));

% Cross-sectional area
[D_squared, D_squared_err] = squareerr(D, sigma_D);

[Area, Area_err] = multiplyerr( ...
    [pi/4, D_squared], ...
    [0, D_squared_err]);

%% 5. TEMPERATURE DIFFERENCE

% Temperature difference between T4 and T1
[DeltaT, DeltaT_err] = suberr( ...
    [T4, T2], ...
    [sigma_T, sigma_T]);


%% 6. TEMPERATURE GRADIENT

% Gradient = (T4-T1)/L
[Gradient, Gradient_err] = divideerr( ...
    [DeltaT, L], ...
    [DeltaT_err, L_err]);

%% 7. EXTRAPOLATE SURFACE TEMPERATURE

% T_surface = T1 - (T4-T1)*x1/L
%
% This function accounts for correlation between T1 and DeltaT.

[T_surface, T_surface_err] = surfaceErr( ...
    T2, T4, x1, L, ...
    sigma_T, sigma_T, x1_err, L_err);

%% 8. CONTACT TEMPERATURE DIFFERENCE

[Contact_dT, Contact_dT_err] = suberr( ...
    [T_surface, T_spray], ...
    [T_surface_err, T_spray_error]);

if Contact_dT <= 0
    error('Surface temperature must exceed spray temperature.');
end

if Contact_dT < 10
    warning('Contact temperature difference is below 10 deg C.');
end

%% 9. CALCULATE HEAT TRANSFER RATE Q

% Fourier's law:
% Q = k*A*DeltaT/L

% Step 1: k*A
[kA, kA_err] = multiplyerr( ...
    [k, Area], ...
    [sigma_k, Area_err]);

% Step 2: k*A*DeltaT
[Q_numerator, Q_numerator_err] = multiplyerr( ...
    [kA, DeltaT], ...
    [kA_err, DeltaT_err]);

% Step 3: Divide by L
[Q, Q_err] = divideerr( ...
    [Q_numerator, L], ...
    [Q_numerator_err, L_err]);

%% 10. CALCULATE HEAT TRANSFER COEFFICIENT h

% h = Q/(A*Contact_dT)
%
% Area cancels algebraically:
% h = k*DeltaT/(L*Contact_dT)
%
% The uncertainty calculation below directly propagates
% the original independent measurements to preserve correlation.

[h, ~] = divideerr( ...
    [k*Gradient, Contact_dT], ...
    [0, 0]);

h_err = hCorrelatedErr( ...
    k, T1, T4, x1, L, T_spray, ...
    sigma_k, sigma_T, sigma_T, ...
    x1_err, L_err, T_spray_error);

%% 11. RELATIVE UNCERTAINTIES

Q_relative_err = 100 * Q_err / abs(Q);
h_relative_err = 100 * h_err / abs(h);

%% 12. LINEARITY CHECK USING T2 AND T3

% Predict intermediate temperatures from the line through T1 and T4.

x = cumsum(deltaX);

T2_predicted = T1 + Gradient*x(2) - Gradient*x(1);
T3_predicted = T1 + Gradient*x(3) - Gradient*x(1);

T2_residual = T2 - T2_predicted;
T3_residual = T3 - T3_predicted;

plot(time, h, 'LineWidth', 2);
%errorbar(time, h, h_err);


end

hold off

function [y, sy] = adderr(x, sx)

    y = sum(x);
    sy = sqrt(sum(sx.^2));

end

function [y, sy] = suberr(x, sx)

    y = x(1) - x(2);
    sy = sqrt(sum(sx.^2));

end

function [y, sy] = multiplyerr(x, sx)

    y = x(1) * x(2);

    df = [x(2), x(1)];

    sy = sqrt(sum((df .* sx).^2));

end

function [y, sy] = divideerr(x, sx)

    if x(2) == 0
        error('Denominator cannot be zero.');
    end

    y = x(1) / x(2);

    df = [1/x(2), -x(1)/x(2)^2];

    sy = sqrt(sum((df .* sx).^2));

end

function [y, sy] = squareerr(x, sx)

    y = x^2;
    sy = abs(2*x*sx);

end

function [T_surface, sigma_surface] = surfaceErr( ...
    T1, T4, x1, L, sigma_T1, sigma_T4, sigma_x1, sigma_L)

    DeltaT = T4 - T1;

    T_surface = T1 - DeltaT*x1/L;

    % Partial derivatives with respect to independent inputs
    dT_dT1 = 1 + x1/L;
    dT_dT4 = -x1/L;
    dT_dx1 = -DeltaT/L;
    dT_dL = DeltaT*x1/L^2;

    sigma_surface = sqrt( ...
        (dT_dT1*sigma_T1)^2 + ...
        (dT_dT4*sigma_T4)^2 + ...
        (dT_dx1*sigma_x1)^2 + ...
        (dT_dL*sigma_L)^2);

end

function sigma_h = hCorrelatedErr( ...
    k, T1, T4, x1, L, T_spray, ...
    sigma_k, sigma_T1, sigma_T4, sigma_x1, ...
    sigma_L, T_spray_error)

    DeltaT = T4 - T1;

    T_surface = T1 - DeltaT*x1/L;

    Contact_dT = T_surface - T_spray;

    if Contact_dT <= 0 || L <= 0
        sigma_h = NaN;
        return;
    end

    % Partial derivative with respect to k
    dh_dk = DeltaT/(L*Contact_dT);

    % Partial derivative with respect to T1
    dh_dT1 = (k/L) * ...
        (-Contact_dT - DeltaT*(1+x1/L)) / Contact_dT^2;

    % Partial derivative with respect to T4
    dh_dT4 = (k/L) * ...
        (Contact_dT + DeltaT*x1/L) / Contact_dT^2;

    % Partial derivative with respect to x1
    dh_dx1 = k*DeltaT^2 / ...
        (L^2*Contact_dT^2);

    % Partial derivative with respect to L
    dh_dL = -k*DeltaT/(L^2*Contact_dT) ...
        - k*DeltaT^2*x1/(L^3*Contact_dT^2);

    % Partial derivative with respect to spray temperature
    dh_dTspray = k*DeltaT / ...
        (L*Contact_dT^2);

    % Combine independent original measurement uncertainties
    sigma_h = sqrt( ...
        (dh_dk*sigma_k)^2 + ...
        (dh_dT1*sigma_T1)^2 + ...
        (dh_dT4*sigma_T4)^2 + ...
        (dh_dx1*sigma_x1)^2 + ...
        (dh_dL*sigma_L)^2 + ...
        (dh_dTspray*T_spray_error)^2);

end
