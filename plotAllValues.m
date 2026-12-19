
clc;
clear;
close all;

%% Read thermistor data
filename = fullfile('TestValues', 'readValsTylerTest.csv');


data = readtable(filename,'VariableNamingRule','preserve');

% Extract thermistor measurements
thermistor1_err = data.("Thermistor 1 Error");

thermistor2 = data.("Thermistor 2");
thermistor2 = smoothdata(thermistor2, "movmean", 5);
thermistor2_err = data.("Thermistor 2 Error");

thermistor3 = data.("Thermistor 3");
thermistor3 = smoothdata(thermistor3, "movmean", 5);
thermistor3_err = data.("Thermistor 3 Error");

thermistor4 = data.("Thermistor 4");
thermistor4 = smoothdata(thermistor4, "movmean", 5);
thermistor4_err = data.("Thermistor 4 Error");

time = data.("Time (s)");

% Spray temperature
TSpray = data.("Thermistor 5");
TSpray = smoothdata(TSpray, "movmean", 5);
TSpray_Err = data.("Thermistor 5 Error");

%TSpray = 17;
%TSpray_Err = 0.1;
%% Material properties and geometry

k = 51.9;                  % W/(m*K), 1018 steel
sigma_k = 0;               % Conductivity uncertainty

L = 0.01;                  % Thermistor spacing (m)
L_err = 0.010 * 0.0254;    % Spacing uncertainty (m)

D = 0.010;                 % Cylinder diameter (m)
A = pi * D^2 / 4;

%% Temperature gradients

gradient23 = (thermistor2 - thermistor3) ./ L;
gradient34 = (thermistor3 - thermistor4) ./ L;

avgGradient = (gradient23 + gradient34) ./ 2;

%% Surface temperatures

Tsurface = thermistor4 + (avgGradient .* L);

TsurfaceExact = thermistor4 + (gradient34 .* L);

%% Heat transfer coefficient without radial heat-loss correction

h = k .* avgGradient ./ (Tsurface - TSpray);

%% Heat transfer rate

Q = k .* A .* avgGradient;

Q23 = k .* A .* gradient23;
Q34 = k .* A .* gradient34;

%% Radial heat loss

RadialHeatLoss = (Q23 - Q34) .* 4;

%% Corrected heat transfer coefficient

newh = (Q23 - RadialHeatLoss) ./ ...
       (A .* (TsurfaceExact - TSpray));

%% Uncertainty propagation

% IMPORTANT:
% The following calculations assume independent original thermistor
% measurement errors and a common, fixed thermistor spacing L.
%
% Because the temperatures are smoothed, the supplied thermistor
% uncertainties are assumed to remain applicable to the smoothed data.

% Regular h:
% h = k*(T2-T4)/(2*L*(T4 + (T2-T4)/2 - TSpray))
%
% This expression is algebraically equivalent to the original h.

h_err = regularHErr(k, thermistor2, thermistor4, L, TSpray, ...
    sigma_k, thermistor2_err, thermistor4_err, ...
    L_err, TSpray_Err);

% Corrected newh:
% newh = k*(-3*T2 + 7*T3 - 4*T4)/(L*(T3-TSpray))

newh_err = correctedHErr(k, thermistor2, thermistor3, ...
    thermistor4, L, TSpray, sigma_k, ...
    thermistor2_err, thermistor3_err, thermistor4_err, ...
    L_err, TSpray_Err);

%% Plot 1: Heat transfer coefficient without radial correction

figure;
hold on;

errorbar(time, h, h_err, 'LineStyle', 'none', ...
    'Color', [0.95 0.72 0.65], ...
    'CapSize', 5, 'HandleVisibility', 'off');

plot(time, h, 'LineWidth', 3, ...
    'Color', [0.85 0.25 0.1], ...
    'DisplayName', 'Uncorrected h');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);

ylabel('Heat Transfer Coefficient, h (W m^{-2} K^{-1})', ...
    'FontName', 'Helvetica', 'FontSize', 20, ...
    'Interpreter', 'tex');

title('Uncorrected Heat Transfer Coefficient vs. Time', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18, ...
    'LineWidth', 1.2, 'TickDir', 'out');

legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Plot 2: Corrected heat transfer coefficient

figure;
hold on;

errorbar(time, newh, newh_err, 'LineStyle', 'none', ...
    'Color', [0.65 0.78 0.92], ...
    'CapSize', 5, 'HandleVisibility', 'off');

plot(time, newh, 'LineWidth', 3, ...
    'Color', [0 0.447 0.741], ...
    'DisplayName', 'Corrected newh');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);

ylabel('Heat Transfer Coefficient, h (W m^{-2} K^{-1})', ...
    'FontName', 'Helvetica', 'FontSize', 20, ...
    'Interpreter', 'tex');

title('Corrected Heat Transfer Coefficient vs. Time', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18, ...
    'LineWidth', 1.2, 'TickDir', 'out');

legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Plot 3: Heat transfer coefficient comparison

figure;
hold on;

plot(time, h, 'LineWidth', 2, ...
    'Color', [0.85 0.25 0.1], ...
    'DisplayName', 'Uncorrected h');

plot(time, newh, 'LineWidth', 2, ...
    'Color', [0 0.447 0.741], ...
    'DisplayName', 'Corrected newh');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);

ylabel('Heat Transfer Coefficient (W m^{-2} K^{-1})', ...
    'FontName', 'Helvetica', 'FontSize', 20, ...
    'Interpreter', 'tex');

title('Comparison of Heat Transfer Coefficients', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18, ...
    'LineWidth', 1.2, 'TickDir', 'out');

legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Plot 4: Thermistor temperatures

figure;
hold on;

plot(time, thermistor2, 'LineWidth', 1.5, ...
    'DisplayName', 'Thermistor 2');

plot(time, thermistor3, 'LineWidth', 1.5, ...
    'DisplayName', 'Thermistor 3');

plot(time, thermistor4, 'LineWidth', 1.5, ...
    'DisplayName', 'Thermistor 4');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);
ylabel('Temperature (^{\circ}C)', ...
    'FontName', 'Helvetica', 'FontSize', 20);

title('Thermistor Temperatures', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18);
legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Plot 5: Heat transfer rates

figure;
hold on;

plot(time, Q23, 'LineWidth', 1.5, ...
    'DisplayName', 'Q23');

plot(time, Q34, 'LineWidth', 1.5, ...
    'DisplayName', 'Q34');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);
ylabel('Heat Transfer Rate, Q (W)', ...
    'FontName', 'Helvetica', 'FontSize', 20);

title('Heat Transfer Rates', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18);
legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Plot 6: Radial heat loss

figure;
hold on;

plot(time, RadialHeatLoss, 'LineWidth', 2, ...
    'DisplayName', 'Radial Heat Loss');

xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 22);
ylabel('Radial Heat Loss (W)', ...
    'FontName', 'Helvetica', 'FontSize', 20);

title('Radial Heat Loss vs. Time', ...
    'FontName', 'Helvetica', 'FontSize', 24);

set(gca, 'FontName', 'Helvetica', 'FontSize', 18);
legend('Location', 'best', 'FontSize', 16);
grid on;
box on;
hold off;

%% Display uncertainty information

fprintf('Mean regular h: %.4f W/(m^2*K)\n', mean(h, 'omitnan'));
fprintf('Mean regular h uncertainty: %.4f W/(m^2*K)\n', ...
    mean(h_err, 'omitnan'));

fprintf('Mean corrected newh: %.4f W/(m^2*K)\n', mean(newh, 'omitnan'));
fprintf('Mean corrected newh uncertainty: %.4f W/(m^2*K)\n', ...
    mean(newh_err, 'omitnan'));

%% ============================================================
% UNCERTAINTY FUNCTIONS
% ============================================================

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

%% Regular h uncertainty

function sigma_h = regularHErr(k, T2, T4, L, Ts, ...
    sigma_k, sigma_T2, sigma_T4, sigma_L, sigma_Ts)

    DeltaT = (T2 + T4)/2 - Ts;
    dT = T2 - T4;

    h = k .* dT ./ (2 .* L .* DeltaT);

    dh_dk = h ./ k;

    dh_dT2 = k ./ (2 .* L) .* ...
        (DeltaT - dT./2) ./ DeltaT.^2;

    dh_dT4 = k ./ (2 .* L) .* ...
        (-DeltaT - dT./2) ./ DeltaT.^2;

    dh_dL = -h ./ L;

    dh_dTs = k .* dT ./ (2 .* L .* DeltaT.^2);

    sigma_h = sqrt( ...
        (dh_dk .* sigma_k).^2 + ...
        (dh_dT2 .* sigma_T2).^2 + ...
        (dh_dT4 .* sigma_T4).^2 + ...
        (dh_dL .* sigma_L).^2 + ...
        (dh_dTs .* sigma_Ts).^2);

end

%% Corrected newh uncertainty

function sigma_h = correctedHErr(k, T2, T3, T4, L, Ts, ...
    sigma_k, sigma_T2, sigma_T3, sigma_T4, sigma_L, sigma_Ts)

    DeltaT = T3 - Ts;

    N = (-3.*T2 + 7.*T3 - 4.*T4) ./ L;

    newh = k .* N ./ DeltaT;

    dh_dk = N ./ DeltaT;

    dh_dT2 = -3 .* k ./ (L .* DeltaT);

    dh_dT3 = k ./ L .* ...
        (7 ./ DeltaT - N ./ DeltaT.^2);

    dh_dT4 = -4 .* k ./ (L .* DeltaT);

    dh_dL = -newh ./ L;

    dh_dTs = k .* N ./ DeltaT.^2;

    sigma_h = sqrt( ...
        (dh_dk .* sigma_k).^2 + ...
        (dh_dT2 .* sigma_T2).^2 + ...
        (dh_dT3 .* sigma_T3).^2 + ...
        (dh_dT4 .* sigma_T4).^2 + ...
        (dh_dL .* sigma_L).^2 + ...
        (dh_dTs .* sigma_Ts).^2);

end
