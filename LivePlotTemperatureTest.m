
%%
% read_thermistor_live.m
% Continuously reads new thermistor data from a CSV file
% while Python is writing to it.

clear;
clc;
close all;

%% File configuration

filename = fullfile('Test Values', 'readVals_20261119_164306 copy.csv'); %Paste in name of csv

% Time between CSV checks (seconds)
updateInterval = 0.1;

% Number of rows already processed
lastRow = 0;

%% Initialize figure

figure('Name', 'Live Thermistor Data', ...
       'NumberTitle', 'off');

hold on;

% Initialize empty plot lines
p1 = plot(NaN, NaN, '-o', 'DisplayName', 'Thermistor 1');
p2 = plot(NaN, NaN, '-o', 'DisplayName', 'Thermistor 2');
p3 = plot(NaN, NaN, '-o', 'DisplayName', 'Thermistor 3');
p4 = plot(NaN, NaN, '-o', 'DisplayName', 'Thermistor 4');
%p5 = plot(NaN, NaN, '-o', 'DisplayName', 'Thermistor 5');


xlabel('Time (s)');
ylabel('Temperature (°C)');
title('Live Thermistor Data');

legend('Location', 'best');
grid on;

hold off;

%% Data storage

time = [];
thermistor1 = [];
thermistor2 = [];
thermistor3 = [];
thermistor4 = [];
%thermistor5 = [];


disp('Monitoring CSV file for new data...');
disp('Press Ctrl+C to stop.');

%% Main monitoring loop

while true

    % Check whether file exists
    if ~isfile(filename)
        pause(updateInterval);
        continue;
    end

    try
        % Read current CSV contents
        data = readtable(filename, ...
            'VariableNamingRule', 'preserve');

        % Determine number of available rows
        currentRow = height(data);

        % Check if new rows have been added
        if currentRow > lastRow

            % Extract only newly added rows
            newData = data(lastRow+1:currentRow, :);

            % Extract measurements
            newTime = newData.("Time (s)");
            newT1 = newData.("Thermistor 1");
            newT2 = newData.("Thermistor 2");
            newT3 = newData.("Thermistor 3");
            newT4 = newData.("Thermistor 4");
           % newT5 = newData.("Thermistor 5");


            % Append new measurements
            time = [time; newTime];

            thermistor1 = [thermistor1; newT1];
            thermistor2 = [thermistor2; newT2];
            thermistor3 = [thermistor3; newT3];
            thermistor4 = [thermistor4; newT4];
            %thermistor5 = [thermistor5; newT5];


            % Update processed row count
            lastRow = currentRow;

            % Update plots
            set(p1, 'XData', time, 'YData', thermistor1);
            set(p2, 'XData', time, 'YData', thermistor2);
            set(p3, 'XData', time, 'YData', thermistor3);
            set(p4, 'XData', time, 'YData', thermistor4);
           % set(p5, 'XData', time, 'YData', thermistor5);

            

            % Automatically adjust axes
            xlim([min(time), max(time) + 0.1]);

            ylim('auto');

            % Refresh figure
            drawnow;

            % Display number of processed rows
            fprintf('Processed %d rows\n', lastRow);

        end

    catch ME
        % File may temporarily be locked while Python writes
        fprintf('Waiting for readable CSV: %s\n', ME.message);
    end

    % Wait before checking again
    pause(updateInterval);

end
