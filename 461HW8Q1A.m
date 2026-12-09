clear;
clc;
close all;


num = 0.075;
den = [1 0.82 0.084 0.001];

G = tf(num, den);

disp('Plant Transfer Function:');
G

figure;

margin(G);
grid on;

title('Bode Plot of Pharmaceutical Model');


[GM, PM, Wcg, Wcp] = margin(G);

GM_dB = 20*log10(GM);

fprintf('\nStability Margins:\n');
fprintf('----------------------------------\n');
fprintf('Gain Margin:       %.4f (absolute)\n', GM);
fprintf('Gain Margin:       %.4f dB\n', GM_dB);
fprintf('Phase Margin:      %.4f degrees\n', PM);
fprintf('Phase Crossover:   %.4f rad/s\n', Wcg);
fprintf('Gain Crossover:    %.4f rad/s\n', Wcp);


T = feedback(G, 1);

fprintf('\nClosed-Loop Poles:\n');
disp(pole(T));

if isstable(T)
    fprintf('Closed-loop system is STABLE.\n');
else
    fprintf('Closed-loop system is UNSTABLE.\n');
end
