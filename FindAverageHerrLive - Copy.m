clc; clear;
% Specify CSV filename
filename = 'Testing.csv';

% Time between CSV checks (seconds)
updateInterval = 0.1;

% Number of rows already processed
lastRow = 0;

%% Initialize figure

figure('Name', 'Live Thermistor Data', ...
       'NumberTitle', 'off');

hold on;

figure;
hold on;
plot(NaN, NaN, 'LineWidth', 1.5, 'DisplayName', 'newHeatLoss');
%RadialSmooth = smoothdata(RadialHeatLoss, "movmean", 5);
xlabel('Time (s)');
ylabel('New Heat Loss Coeff. (W/(m^2*K))');
grid on;
hold off;

%% Data storage

time = [];
thermistor1 = [];
thermistor2 = [];
thermistor3 = [];
thermistor4 = [];

newH = [];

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
        data = readtable(filename,'VariableNamingRule','preserve');


        % Determine number of available rows
        currentRow = height(data);

        % Check if new rows have been added
        if currentRow > lastRow

            newData = data(lastRow+1:currentRow, :);
   

            newT1 = newData.("Thermistor 1");

            newT1_err = newData.("Thermistor 1 Error");

            newT2 = newData.("Thermistor 2");

            newT2_err = data.("Thermistor 2 Error");


            newT3 = newData.("Thermistor 3");
            
            newT3_err = newData.("Thermistor 3 Error");


            newT4 = newData.("Thermistor 4");

            newT4_err = newData.("Thermistor 4 Error");


            %TSpray = data.("Thermistor 5");
            TSpray = 17;
            Tspray_err = 0.5;

            time = data.("Time (s)");

            time = [time; newTime];

            [delta23, delta23_err] = suberr([newT2, newT3],[newT2_err, newT3_err]);
            [gradient23, gradient23_err] = divideerr([delta23, L], [delta23_err, L_err]);

            [delta34, delta34_err] = suberr([newT3, newT4],[newT3_err, newT4_err]);
            [gradient34, gradient34_err] = divideerr([delta34, L], [delta34_err, L_err]);

            [avggradient, avggradient_err] = adderr([gradient23, gradient34], [gradient23_err, gradient34_err]) ./ 2
            
            [Tsurface, Turface_err] = 

            thermistor1 = [thermistor1; newT1];
            thermistor2 = [thermistor2; newT2];
            thermistor3 = [thermistor3; newT3];
            thermistor4 = [thermistor4; newT4];

            thermistor1_err = [thermistor1_err; newT1_err];
            thermistor2_err = [thermistor2_err; newT2_err];
            thermistor3_err = [thermistor3_err; newT3_err];
            thermistor4_err = [thermistor4_err; newT4_err];



            gradient23 = (thermistor2-thermistor3) ./ L;
            gradient34 = (thermistor3-thermistor4) ./ L;

            %avgGradient = (gradient12 + gradient23 + gradient34) ./ 3;

            avgGradient = (gradient23 + gradient34) ./ 2;

            k = 51.9;
            Tsurface = thermistor4 + (avgGradient * L);
            TsurfaceExact = thermistor4 + (gradient34 * L)


            % h = k*(T4-T1)/(L*(T_surface-T_spray))

            h = k .* avgGradient ./ (Tsurface - TSpray);

            A = pi * D^2 / 4;

            Q = k.*A.*avgGradient;



            %Q12 = k.*A.*gradient12
            Q23 = k.*A.*gradient23
            Q34 = k.*A.*gradient34

            %RadialHeatLoss = (Q12 - Q23) .* 4;
            RadialHeatLoss = (Q23 - Q34) .* 4;

            %newh = ((Q12 - RadialHeatLoss) ./ (A .* (TsurfaceExact - TSpray)))

            newh = ((Q23 - RadialHeatLoss) ./ (A .* (TsurfaceExact - TSpray)))



            % Update processed row
            % count%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            lastRow = currentRow;




            % Update plots
            set(p1, 'XData', time, 'YData', thermistor1);
            set(p2, 'XData', time, 'YData', thermistor2);
            set(p3, 'XData', time, 'YData', thermistor3);
            set(p4, 'XData', time, 'YData', thermistor4);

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



% Extract columns
thermistor1 = data.("Thermistor 1");
thermistor1 = smoothdata(thermistor1, "movmean", 5);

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


%TSpray = data.("Thermistor 5");
TSpray = 17;
Tspray_err = 0.5;

time = data.("Time (s)");

k = 51.9;       % W/(m*K), 1018 steel

L = 0.01;
D = 0.015;

% Diameter uncertainty [m]
sigma_D_in = 0.010 * 0.0254;

% Individual spacing uncertainty [m]
sigma_deltaX_in = 0.010 * 0.0254;

L_err = 0.010* 0.0254; %in

suberr([thermistor2,thermistor3], [thermistor2_err, thermistor3_err])

%gradient12 = (thermistor1-thermistor2) ./ L;
gradient23 = (thermistor2-thermistor3) ./ L;
gradient34 = (thermistor3-thermistor4) ./ L;

%avgGradient = (gradient12 + gradient23 + gradient34) ./ 3;

avgGradient = (gradient23 + gradient34) ./ 2;

k = 51.9;
Tsurface = thermistor4 + (avgGradient * L);
TsurfaceExact = thermistor4 + (gradient34 * L)


% h = k*(T4-T1)/(L*(T_surface-T_spray))

h = k .* avgGradient ./ (Tsurface - TSpray);

A = pi * D^2 / 4;

Q = k.*A.*avgGradient;



%Q12 = k.*A.*gradient12
Q23 = k.*A.*gradient23
Q34 = k.*A.*gradient34

%RadialHeatLoss = (Q12 - Q23) .* 4;
RadialHeatLoss = (Q23 - Q34) .* 4;

%newh = ((Q12 - RadialHeatLoss) ./ (A .* (TsurfaceExact - TSpray)))

newh = ((Q23 - RadialHeatLoss) ./ (A .* (TsurfaceExact - TSpray)))

% Plot the calculated heat transfer coefficient over time
hold on;
figure;
subplot(3,1,1)
plot(time, h, 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Heat transfer coefficient, h (W/(m^2*K))');
grid on;
hold off;
subplot(3,1,2)
hold on;
%plot(time, thermistor1, 'DisplayName', 'Thermistor 1', 'LineWidth', 1.5);
plot(time, thermistor2, 'DisplayName', 'Thermistor 2', 'LineWidth', 1.5);
plot(time, thermistor3, 'DisplayName', 'Thermistor 3', 'LineWidth', 1.5);
plot(time, thermistor4, 'DisplayName', 'Thermistor 4', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Temperature Degrees Celsius');
grid on;
hold off
hold on
subplot(3,1,3)
plot(time, Q, 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Heat transfer, Q (W)');
grid on;
hold off;

figure;
hold on;
%Q12Smooth = smoothdata(Q12, "movmean", 5);
Q23Smooth = smoothdata(Q23, "movmean", 5);
Q34Smooth = smoothdata(Q34, "movmean", 5);
%plot(time, Q12Smooth, 'LineWidth', 1.5, 'DisplayName', 'Q12');
%plot(time, Q23Smooth, 'LineWidth', 1.5, 'DisplayName', 'Q23');
%plot(time, Q34Smooth, 'LineWidth', 1.5, 'DisplayName', 'Q34');
%plot(time, Q12, 'LineWidth', 1.5, 'DisplayName', 'Q12');
plot(time, Q23, 'LineWidth', 1.5, 'DisplayName', 'Q23');
plot(time, Q34, 'LineWidth', 1.5, 'DisplayName', 'Q34');
%legend('Q12', 'Q23', 'Q34');
xlabel('Time (s)');
ylabel('Heat transfer, Q (W)');
grid on;
hold off;


figure;
hold on;
plot(time, RadialHeatLoss, 'LineWidth', 1.5, 'DisplayName', 'HeatLoss');
%RadialSmooth = smoothdata(RadialHeatLoss, "movmean", 5);

xlabel('Time (s)');
ylabel('Heat Loss (W)');
grid on;
hold off;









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


function sigma_h = hCorrelatedErr( ...
    k, T2, T4, x1, L, T_spray, ...
    sigma_k, sigma_T2, sigma_T4, sigma_x1, ...
    sigma_L, T_spray_error)

DeltaT = T2 - T4;

T_surface = T4 + (DeltaT / 2);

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
