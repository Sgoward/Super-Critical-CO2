%%
% read_thermistor_data.m
% Reads thermistor data from a CSV file

filename = fullfile('TestValues', 'readValsTylerTest.csv');

data = readtable(filename,'VariableNamingRule','preserve');

% Extract columns
thermistor1 = data.("Thermistor 1");
T1_err = data.("Thermistor 1 Error");

thermistor2 = data.("Thermistor 2");
T2_err = data.("Thermistor 2 Error");

thermistor3 = data.("Thermistor 3");
T3_err = data.("Thermistor 3 Error");

thermistor4 = data.("Thermistor 4");
T4_err = data.("Thermistor 4 Error");

time = data.("Time (s)");

% Display first few rows
disp(data(1:min(5,height(data)), :));

figure;
hold on

fontname(gcf, 'Helvetica');
fontsize(gcf, 16, 'points');

% Thermistor 2
errorbar(time, thermistor2, T2_err, 'Linewidth', 2, ...
    'Color', [0.65 0.65 1], 'CapSize', 5, 'HandleVisibility', 'off');
plot(time, thermistor2, '-', 'LineWidth', 2, ...
    'Color', [0 0 1], 'DisplayName', 'Thermistor 2');

% Thermistor 3
errorbar(time, thermistor3, T3_err,  'Linewidth', 2,  ...
    'Color', [1 0.65 0.65], 'CapSize', 5, 'HandleVisibility', 'off');
plot(time, thermistor3, '-', 'LineWidth', 2, ...
    'Color', [1 0 0], 'DisplayName', 'Thermistor 3');

% Thermistor 4
errorbar(time, thermistor4, T4_err,  'Linewidth', 2,  ...
    'Color', [0.65 0.85 0.65], 'CapSize', 5, 'HandleVisibility', 'off');
plot(time, thermistor4, '-', 'LineWidth', 2, ...
    'Color', [0 0.5 0], 'DisplayName', 'Thermistor 4');

hold off

xlabel('Time (s)', 'FontSize', 24);
ylabel('Temperature (°C)', 'FontName', 'Helvetica', 'FontSize', 24);
title('Thermistor Data', 'FontSize', 28);
legend('Location', 'best', 'FontSize', 15);
grid on;