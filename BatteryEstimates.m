clear; clc;

%% ========== 1. MISSION ==========
mission.duration_min = 20;     % required runtime per session (min)
mission.reserve      = 0.20;   % extra energy margin (20%)
mission.coincident   = true;   % true = assume all motors hit peak at once (worst case)

%% ========== 2. LOADS ==========
motor.N      = 2;                        % # of motors
motor.Kv     = 60;                       % rpm/V 
motor.Kt     = 0.159;                    % Nm/A
motor.R      = 0.475;                    % ohm, phase-to-phase
motor.I_cont = 6.25;                     % A, rated current
motor.I_peak = 23.8;                     % A, peak current
motor.T_rated_out = 8.5;                 % Nm, rated output torque
motor.T_peak_out  = 29.2;                % Nm, peak output torque
motor.I_noload = 200;                    % rad/s
motor.w_noload = 320 * 180/pi;           % no no no
drive.gearRatio = 9;
drive.eta_gear  = 0.88;                  % gearbox efficiency (0.86 at peak, ~0.95 at rated)
drive.eta_ctrl  = 0.93;                  % motor driver efficiency (estimate)

% b = motor.I_noload / motor.w_noload * motor.Kt;
% 
% T_viscous_coeff = b * drive.gearRatio % multiply this by velocity in rad/s

%% Note : Adding different movements into this would be helpful
% Gait/assist profile: [output rpm, output torque (Nm), fraction of time]
%% We can change this later with torque profile info we have
profile = [ 60, 10, 0.30;    % peak assist  
            30,  5, 0.40;    % light assist
             0,  0, 0.30 ];  % idle

assert(abs(sum(profile(:,3)) - 1) < 1e-6, 'Time fractions must sum to 1');

% Worst-case transient: each motor hits the controller current limit at
% low speed (stall, fault, hard stop). Set to your controller's configured limit.
fault.I_limit = motor.I_peak;            % A per motor

% --- Electronics (powered through the distributor) ---
elec.pi_avg_W   = 2.5;      % Raspberry Pi 4B usual wattage
elec.pi_peak_W  = 6;        % Pi using max CPU
elec.other_W    = 1.5;      % pi3hat and motor controllers draw wattage
elec.other_peak = 2.25;     % estimated max
elec.eta_dist   = 0.98;     % distributor/wiring/fuse losses

%% ========== 3. BATTERY OPTIONS (Kobalt 24V Max, 6S Li-ion) ==========

pack.Vmax = 25;  pack.Vnom = 21.6;  pack.Vmin = 20; 
pack.Rint = 0.08;      % ohm, internal resistance estimate. %%Note : We will measure this once we have them
DoD       = 0.80;      % usable fraction of capacity
health    = 1;         % aging factor (1 = new pack)
V_margin  = 0.15;      % required voltage headroom

%             name     Ah   max continuous A
candidates = { '8 Ah',  8,   140}; %Provide lists of battereis you want to consider

%% Note : Everything I have put here is an estimate. Kobalt 24V doesn't give much info unfortunately. We'll probably have to break one open to really figure out if these values are true :/

%% ========== CALCULATIONS ==========
hrs   = mission.duration_min/60;
w_mot = profile(:,1) * drive.gearRatio;                  % motor rpm
T_mot = profile(:,2) / (drive.gearRatio*drive.eta_gear) + T_noLoad; % motor Nm
I     = T_mot / motor.Kt;                                % A per motor
Vreq  = w_mot/motor.Kv + I*motor.R;                      % V per motor
Pm    = max(Vreq .* I, 0);                               % W electrical per motor

% Bus-side power (battery output)
f = profile(:,3)';
Pmot_avg  = motor.N * (f * Pm) / drive.eta_ctrl;

if mission.coincident
    Pmot_peak = motor.N * max(Pm) / drive.eta_ctrl;
else
    Pmot_peak = motor.N * (f * Pm) / drive.eta_ctrl * 1.5;  % rough staggered-peak factor
end

Pelec_avg  = elec.pi_avg_W  + elec.other_W;
Pelec_peak = elec.pi_peak_W + elec.other_peak;

Pbus_avg  = (Pmot_avg  + Pelec_avg ) / elec.eta_dist;
Pbus_peak = (Pmot_peak + Pelec_peak) / elec.eta_dist;

E_req   = Pbus_avg * hrs * (1 + mission.reserve);   % Wh needed
Ah_req  = E_req / (pack.Vnom * DoD * health); % Ah at nominal V
I_rms   = sqrt(f * I.^2);

% Worst-case fault/stall: both motors at current limit, ~zero speed -> P = I^2 R
Pfault     = (motor.N * fault.I_limit^2 * motor.R / drive.eta_ctrl + Pelec_peak) / elec.eta_dist;
Ibus_fault = Pfault / pack.Vmin;


%% ========== REPORT: LOADS ==========
fprintf('===== LOAD SUMMARY =====\n');
fprintf('Motors: avg %.1f W, peak %.1f W (total, battery side)\n', Pmot_avg, Pmot_peak);
fprintf('Pi + electronics: avg %.1f W, peak %.1f W\n', Pelec_avg, Pelec_peak);
fprintf('TOTAL bus power: avg %.1f W, peak %.1f W\n', Pbus_avg, Pbus_peak);
fprintf('Energy for %d min (+%.0f%% reserve): %.1f Wh\n', ...
        mission.duration_min, 100*mission.reserve, E_req);
fprintf('Minimum pack capacity needed: %.2f Ah\n\n', Ah_req);

fprintf('Motor check: peak %.1f A (limit %.1f), RMS %.1f A (rated %.2f), Vreq peak %.1f V\n', ...
        max(I), motor.I_peak, I_rms, motor.I_cont, max(Vreq));
if max(profile(:,2)) > motor.T_rated_out
    fprintf('Note: peak torque %.1f Nm exceeds rated %.1f Nm (OK if intermittent; watch temperature).\n', ...
            max(profile(:,2)), motor.T_rated_out);
end
if max(profile(:,2)) > motor.T_peak_out
    fprintf('WARNING: requested torque exceeds motor peak torque (%.1f Nm)!\n', motor.T_peak_out);
end
fprintf('Max output speed (no load): %.0f rpm at %.0f V, %.0f rpm at %.1f V\n\n', ...
        pack.Vmin*motor.Kv/drive.gearRatio, pack.Vmin, ...
        pack.Vmax*motor.Kv/drive.gearRatio, pack.Vmax);

%% ========== REPORT: PACK COMPARISON ==========
n = size(candidates,1);
names = candidates(:,1);
Ah = cell2mat(candidates(:,2));
Imax = cell2mat(candidates(:,3));

usableWh   = pack.Vnom .* Ah * DoD * health;
runtime    = usableWh / Pbus_avg * 60;                  % min on one pack
packsEnergy= ceil(E_req ./ usableWh);                   % packs for mission (swapped)
Ibus_peak  = Pbus_peak / pack.Vmin;                     % A at worst-case low voltage
Vsag       = pack.Vmin - Ibus_peak * pack.Rint;         % loaded voltage at low SOC
voltOK     = Vsag >= max(Vreq)*(1+V_margin);
currOK     = Ibus_peak <= Imax;
faultOK    = Ibus_fault <= Imax;

results = table(names, Ah, round(usableWh,1), round(runtime,1), packsEnergy, ...
                currOK, faultOK, repmat(voltOK,n,1), ...
    'VariableNames', {'Pack','Ah','UsableWh','RuntimeMin','PacksForMission', ...
                      'CurrentOK','FaultCurrentOK','VoltageOK'});
disp(results);
fprintf('Peak bus current at %.0f V: %.1f A | loaded voltage at low SOC: %.1f V (need >= %.1f V)\n', ...
        pack.Vmin, Ibus_peak, Vsag, max(Vreq)*(1+V_margin));
fprintf('Worst-case fault/stall bus current: %.1f A (both motors at %.1f A)\n\n', ...
        Ibus_fault, fault.I_limit);

%% ========== RECOMMENDATION ==========
fprintf('===== RECOMMENDATION =====\n');
ok = find(currOK & voltOK & packsEnergy == 1, 1);
if ~isempty(ok)
    fprintf('A single %s pack covers the mission (%.0f%% of usable energy).\n', ...
            names{ok}, 100*E_req/usableWh(ok));
else
    [~, best] = max(usableWh .* currOK);
    fprintf(['No single pack covers the mission. Best option: %s, needing %d packs ', ...
             'swapped during use (or carried as spares).\n'], names{best}, packsEnergy(best));
end
if any(~currOK)
    fprintf('Warning: normal peak current exceeds the limit of: %s\n', strjoin(names(~currOK),', '));
end
if any(~faultOK)
    fprintf(['Warning: a stall/fault at the controller current limit could trip the BMS of: %s.\n', ...
             'Consider lowering the controller current limit.\n'], strjoin(names(~faultOK),', '));
end

%% ========== SENSITIVITY: runtime vs. assist level ==========
scale = 0.5:0.1:1.5;                         % scale torque
Is    = (T_mot * scale) / motor.Kt;          % A per motor, [profile x scale]
Vs    = w_mot/motor.Kv + Is*motor.R;         % V per motor
Ps    = max(Vs .* Is, 0);                    % W per motor
Pavg_s = ((motor.N * (f * Ps) / drive.eta_ctrl) + Pelec_avg) / elec.eta_dist;

figure; hold on; grid on;
for k = 1:n
    plot(scale*100, usableWh(k) ./ Pavg_s * 60, 'LineWidth', 1.5);
end
yline(mission.duration_min, 'k--', 'Required');
xlabel('Assist torque (% of nominal)'); ylabel('Runtime (min)');
legend([names; {'Required'}], 'Location','northeast');
title('Runtime vs. assist level');