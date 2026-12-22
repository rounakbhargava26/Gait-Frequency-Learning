clear all
clc
close all

%% Defining constants

m       = 3;
nu      = 1;
epsilon = 1;
f0      = 1;

Fs = 200;
dt = 1/Fs;

%% PART (a)

% Defining constants

% Load accelerometer data

data = readtable('accel_data.csv');

t_raw = data.time_s;
ay    = data.ay;

% Convert acceleration from g to m/s^2
g = 9.81;
ay = ay*g;

% Teaching signal
theta_d = ay - g;

% Sampling frequency

% Resample to uniform 200 Hz
t = (t_raw(1):1/Fs:t_raw(end))';
theta_d = interp1(t_raw,theta_d,t,'linear');

% Time interval

% Initialize AFO

th_cap = zeros(size(t));
E      = zeros(size(t));
omega  = zeros(size(t));

% State vector:
% [phi_1 ... phi_m omega alpha_1 ... alpha_m beta]
y = zeros(1,2*m+2);

% Initial frequency
y(m+1) = 2*pi*f0;

% AFO learning

for x = 1:length(t)

    omega(x)  = y(m+1);

    % Learned signal
    th_cap(x) = y(2*m+2);

    for i = 1:m
        th_cap(x) = th_cap(x) + ...
            y(m+1+i)*sin(y(i));
    end

    % Error
    E(x) = theta_d(x) - th_cap(x);

    % Phase update
    for j = 1:m
        y(j) = y(j) + dt*( ...
            j*y(m+1) + ...
            epsilon*E(x)*cos(y(j)) );
    end

    % Frequency update
    y(m+1) = y(m+1) + ...
        dt*epsilon*E(x)*cos(y(1));

    % Amplitude update
    for k = 1:m
        y(m+1+k) = y(m+1+k) + ...
            dt*nu*E(x)*sin(y(k));
    end

    % Bias update
    y(2*m+2) = y(2*m+2) + ...
        dt*nu*E(x);

end

% AFO learned frequency

learned_frequency = omega/(2*pi);

% Teaching signal frequency

window = 5*Fs;
teaching_frequency = zeros(size(t));

for x = 1:length(t)

    start_index = max(1,x-floor(window/2));
    end_index   = min(length(t),x+floor(window/2));

    signal_window = theta_d(start_index:end_index);

    L = length(signal_window);

    Y = fft(signal_window);

    P2 = abs(Y/L);
    P1 = P2(1:floor(L/2)+1);

    P1(2:end-1) = 2*P1(2:end-1);

    f = Fs*(0:floor(L/2))/L;

    % Ignore DC component
    P1(1) = 0;

    % Frequency range of interest
    valid = (f >= 0.5) & (f <= 5);

    [~,idx] = max(P1(valid));

    f_valid = f(valid);

    teaching_frequency(x) = f_valid(idx);

end

% Plotting

figure

subplot(2,1,1)

plot(t,theta_d,'Color',[0 0.4470 0.7410], ...
    'LineWidth',1.5)
hold on

plot(t,th_cap,'Color',[0.8500 0.3250 0.0980], ...
    'LineWidth',1.5)

xlabel('Time (s)')
ylabel('Acceleration (m/s^2)')
legend('Teaching signal','Adaptive signal')
grid on

title('Part (a) - Teaching Signal vs Adaptive Signal')

subplot(2,1,2)

plot(t,teaching_frequency,'Color',[0 0.4470 0.7410], ...
    'LineWidth',1.5)
hold on

plot(t,omega/(2*pi),'Color',[0.8500 0.3250 0.0980], ...
    'LineWidth',1.5)

xlabel('Time (s)')
ylabel('Frequency (Hz)')
legend('Teaching signal frequency','AFO learned frequency')
grid on

title('Part (a) - Teaching Signal Frequency vs Learned Fundamental Frequency')


%% PART (b)

% Defining constants

% Load accelerometer data

data = readtable('accel_data.csv');

t_raw = data.time_s;
ay    = data.ay;

% Convert acceleration from g to m/s^2
g = 9.81;
ay = ay*g;

% Teaching signal
theta_d = ay - g;

% Sampling frequency

% Create uniform time vector
t = (t_raw(1):1/Fs:t_raw(end))';

% Interpolate teaching signal
theta_d = interp1(t_raw,theta_d,t,'linear');


% Initialize AFO

th_cap = zeros(size(t));
E      = zeros(size(t));
omega  = zeros(size(t));

y = zeros(1,2*m+2);

% Initial frequency
y(m+1) = 2*pi*f0;

% AFO learning

for x = 1:length(t)

    omega(x) = y(m+1);

    % Learned signal
    th_cap(x) = y(2*m+2);

    for i = 1:m
        th_cap(x) = th_cap(x) + ...
            y(m+1+i)*sin(y(i));
    end

    % Error
    E(x) = theta_d(x) - th_cap(x);

    % Phase update
    for j = 1:m
        y(j) = y(j) + dt*( ...
            j*y(m+1) + ...
            epsilon*E(x)*cos(y(j)) );
    end

    % Frequency update
    y(m+1) = y(m+1) + ...
        dt*epsilon*E(x)*cos(y(1));

    % Amplitude update
    for k = 1:m
        y(m+1+k) = y(m+1+k) + ...
            dt*nu*E(x)*sin(y(k));
    end

    % Bias update
    y(2*m+2) = y(2*m+2) + ...
        dt*nu*E(x);

end

% Frequency analysis

N = length(t);

% Remove DC component
theta_d = theta_d - mean(theta_d);
th_cap  = th_cap - mean(th_cap);

% FFT
Y_d = fft(theta_d);
Y_cap = fft(th_cap);

% Magnitude spectrum
P_d = abs(Y_d/N);
P_cap = abs(Y_cap/N);

% One-sided spectrum
P_d = P_d(1:floor(N/2)+1);
P_cap = P_cap(1:floor(N/2)+1);

% Double amplitudes
P_d(2:end-1) = 2*P_d(2:end-1);
P_cap(2:end-1) = 2*P_cap(2:end-1);

% Frequency vector
f = Fs*(0:floor(N/2))/N;

% Plot

figure

subplot(2,1,1)

plot(t,theta_d,'b')
hold on
plot(t,th_cap,'r')

xlabel('Time (s)')
ylabel('Acceleration (m/s^2)')
title('Teaching Signal vs Learned Signal')

legend('Teaching signal','Learned signal')
grid on

subplot(2,1,2)

plot(f,P_d,'b','LineWidth',1.2)
hold on
plot(f,P_cap,'r','LineWidth',1.2)

xlabel('Frequency (Hz)')
ylabel('Magnitude')
title('Frequency Spectrum of Teaching and Learned Signals')

legend('Teaching signal','Learned signal')
grid on

xlim([0 5])

sgtitle('Part (b) - Frequency Analysis')


%% PART (c)

% Defining constants

epsilon = 2;

% Create changing teaching signal


t = 0:dt:120;

% Slow -> Fast -> Slow
f1 = 1;
f2 = 1.5;
f3 = 1;

theta_d = zeros(size(t));

% 0 - 40 s
idx1 = t < 40;
theta_d(idx1) = sin(2*pi*f1*t(idx1));

% 40 - 80 s
idx2 = t >= 40 & t < 80;
theta_d(idx2) = sin(2*pi*f2*t(idx2));

% 80 - 120 s
idx3 = t >= 80;
theta_d(idx3) = sin(2*pi*f3*t(idx3));

% Initialize AFO

th_cap = zeros(size(t));
E      = zeros(size(t));
omega  = zeros(size(t));

y = zeros(1,2*m+2);

% Initial frequency
y(m+1) = 2*pi*f0;

% AFO learning

for x = 1:length(t)

    omega(x) = y(m+1);

    % Learned signal
    th_cap(x) = y(2*m+2);

    for i = 1:m
        th_cap(x) = th_cap(x) + ...
            y(m+1+i)*sin(y(i));
    end

    % Error
    E(x) = theta_d(x) - th_cap(x);

    % Phase update
    for j = 1:m
        y(j) = y(j) + dt*( ...
            j*y(m+1) + ...
            epsilon*E(x)*cos(y(j)) );
    end

    % Frequency update
    y(m+1) = y(m+1) + ...
        dt*epsilon*E(x)*cos(y(1));

    % Amplitude update
    for k = 1:m
        y(m+1+k) = y(m+1+k) + ...
            dt*nu*E(x)*sin(y(k));
    end

    % Bias update
    y(2*m+2) = y(2*m+2) + ...
        dt*nu*E(x);

end

% Convert AFO frequency to Hz

f_AFO = omega/(2*pi);

% Teaching frequency

f_teaching = zeros(size(t));

f_teaching(idx1) = f1;
f_teaching(idx2) = f2;
f_teaching(idx3) = f3;

% Calculate adaptation lag

t_change1 = 40;
t_change2 = 80;

tolerance = 0.05;

% First change: 1 -> 1.5 Hz

target1 = f2;

lower1 = target1*(1-tolerance);
upper1 = target1*(1+tolerance);

start1 = find(t >= t_change1 & ...
              f_AFO >= lower1 & ...
              f_AFO <= upper1,1);

adapt_time1 = t(start1);
lag1 = adapt_time1 - t_change1;

% Second change: 1.5 -> 1 Hz

target2 = f3;

lower2 = target2*(1-tolerance);
upper2 = target2*(1+tolerance);

start2 = find(t >= t_change2 & ...
              f_AFO >= lower2 & ...
              f_AFO <= upper2,1);

adapt_time2 = t(start2);
lag2 = adapt_time2 - t_change2;

% Display results

fprintf('============================================\n');
fprintf('PART (c) - ADAPTATION LAG\n');
fprintf('============================================\n');

fprintf('Epsilon = %.1f\n',epsilon);
fprintf('Nu      = %.1f\n',nu);
fprintf('\n');

fprintf('First frequency change:\n');
fprintf('Teaching frequency: %.1f -> %.1f Hz\n',f1,f2);
fprintf('Change occurs at: %.2f s\n',t_change1);
fprintf('AFO reaches target band at: %.2f s\n',adapt_time1);
fprintf('Adaptation lag: %.2f s\n',lag1);

fprintf('\n');

fprintf('Second frequency change:\n');
fprintf('Teaching frequency: %.1f -> %.1f Hz\n',f2,f3);
fprintf('Change occurs at: %.2f s\n',t_change2);
fprintf('AFO reaches target band at: %.2f s\n',adapt_time2);
fprintf('Adaptation lag: %.2f s\n',lag2);

fprintf('============================================\n');

% Plot

figure

subplot(2,1,1)

plot(t,theta_d,'b')
hold on
plot(t,th_cap,'r')

xlabel('Time (s)')
ylabel('Signal')

title('Changing Teaching Signal vs Adaptive Signal')

legend('Teaching signal','Adaptive signal')

grid on

subplot(2,1,2)

plot(t,f_teaching,'b','LineWidth',2)
hold on
plot(t,f_AFO,'r','LineWidth',1.5)

xlabel('Time (s)')
ylabel('Frequency (Hz)')

title('Teaching Frequency vs AFO Learned Frequency')

legend('Teaching frequency','AFO learned frequency')

grid on

ylim([0.5 2])

sgtitle('Part (c) - Adaptation to Changing Rhythm')


%% PART (d)

% Defining constants



% Load accelerometer data

data = readmatrix('accel_data.csv');

t = data(:,1);
ay = data(:,3);

% Use first 120 seconds
N = min(length(ay),120*Fs);

t_raw = t(1:N);
ay = ay(1:N);

% Convert acceleration from g to m/s^2
theta_d = ay * 9.81;

% Remove gravity / DC component
theta_d = theta_d - mean(theta_d);

% Resample to uniform 200 Hz
t = (t_raw(1):1/Fs:t_raw(end))';
theta_d = interp1(t_raw,theta_d,t,'linear');

% Fixed oscillator

fixed_signal = sin(2*pi*f0*t);

% Adaptive oscillator variables

adaptive_signal = zeros(size(t));
E                = zeros(size(t));
omega            = zeros(size(t));

% State vector
y = zeros(1,2*m+2);

% Initial fundamental frequency
y(m+1) = 2*pi*f0;

% Adaptive oscillator learning

for x = 1:length(t)

    if x == 1
        dt_current = dt;
    else
        dt_current = t(x)-t(x-1);
    end

    omega(x) = y(m+1);

    % Learned signal
    adaptive_signal(x) = y(2*m+2);

    for i = 1:m
        adaptive_signal(x) = adaptive_signal(x) + ...
            y(m+1+i)*sin(y(i));
    end

    % Error
    E(x) = theta_d(x) - adaptive_signal(x);

    % Phase update
    for j = 1:m
        y(j) = y(j) + dt_current*( ...
            j*y(m+1) + ...
            epsilon*E(x)*cos(y(j)) );
    end

    % Frequency update
    y(m+1) = y(m+1) + ...
        dt_current*epsilon*E(x)*cos(y(1));

    % Amplitude update
    for k = 1:m
        y(m+1+k) = y(m+1+k) + ...
            dt_current*nu*E(x)*sin(y(k));
    end

    % Bias update
    y(2*m+2) = y(2*m+2) + ...
        dt_current*nu*E(x);

end

% Learned frequency

learned_frequency = omega/(2*pi);

% Plot

figure

% Fixed oscillator
subplot(2,1,1)

plot(t,theta_d,'LineWidth',1.2)
hold on

plot(t,fixed_signal,'LineWidth',1.2)

xlabel('Time (s)')
ylabel('Acceleration')

title('Part (d) - Fixed Oscillator')

legend('Teaching Signal','Fixed Oscillator')

grid on


% Adaptive oscillator
subplot(2,1,2)

plot(t,theta_d,'LineWidth',1.2)
hold on

plot(t,adaptive_signal,'LineWidth',1.2)

xlabel('Time (s)')
ylabel('Acceleration')

title('Part (d) - Adaptive Oscillator')

legend('Teaching Signal','Adaptive Oscillator')

grid on


%% PART (e)

% Defining constants

epsilon = 2;
f0      = 1.5;

% Create teaching signal


t = 0:dt:120;

% ---------------------------------------------------------
% 1. Amplitude variation
% ---------------------------------------------------------

amplitude = 1 + 0.4*sin(2*pi*0.05*t);

% ---------------------------------------------------------
% 2. Irregular frequency
% ---------------------------------------------------------

frequency = 1.5 + 0.15*sin(2*pi*0.03*t);

phase = zeros(size(t));

for x = 2:length(t)
    phase(x) = phase(x-1) + ...
        2*pi*frequency(x)*dt;
end

% ---------------------------------------------------------
% 3. Multiple rhythmic components
% ---------------------------------------------------------

signal1 = amplitude .* sin(phase);

signal2 = 0.35*sin(2*phase);

% ---------------------------------------------------------
% 4. Noise
% ---------------------------------------------------------

noise = 0.20*randn(size(t));

% Final teaching signal
theta_d = signal1 + signal2 + noise;

% Initialize AFO

th_cap = zeros(size(t));
E      = zeros(size(t));
omega  = zeros(size(t));

y = zeros(1,2*m+2);

% Initial frequency
y(m+1) = 2*pi*f0;

% AFO learning

for x = 1:length(t)

    omega(x) = y(m+1);

    % Learned signal
    th_cap(x) = y(2*m+2);

    for i = 1:m
        th_cap(x) = th_cap(x) + ...
            y(m+1+i)*sin(y(i));
    end

    % Error
    E(x) = theta_d(x) - th_cap(x);

    % Phase update
    for j = 1:m
        y(j) = y(j) + dt*( ...
            j*y(m+1) + ...
            epsilon*E(x)*cos(y(j)) );
    end

    % Frequency update
    y(m+1) = y(m+1) + ...
        dt*epsilon*E(x)*cos(y(1));

    % Amplitude update
    for k = 1:m
        y(m+1+k) = y(m+1+k) + ...
            dt*nu*E(x)*sin(y(k));
    end

    % Bias update
    y(2*m+2) = y(2*m+2) + ...
        dt*nu*E(x);

end

% Convert frequency to Hz

f_AFO = omega/(2*pi);

% Plot

figure

subplot(2,1,1)

plot(t,theta_d,'b')
hold on
plot(t,th_cap,'r','LineWidth',1.2)

xlabel('Time (s)')
ylabel('Signal')

title('Teaching Signal vs Adaptive Signal')

legend('Teaching signal','Adaptive signal')

grid on

subplot(2,1,2)

plot(t,frequency,'b','LineWidth',1.5)
hold on
plot(t,f_AFO,'r','LineWidth',1.5)

xlabel('Time (s)')
ylabel('Frequency (Hz)')

title('Teaching Frequency vs AFO Learned Frequency')

legend('Teaching frequency','AFO learned frequency')

grid on

sgtitle('Part (e) - AFO Robustness Test')

% Results

fprintf('============================================\n');
fprintf('PART (e) - ROBUSTNESS TEST\n');
fprintf('============================================\n');

fprintf('Noise level              = 0.20\n');
fprintf('Amplitude variation      = +/-40%%\n');
fprintf('Frequency variation      = +/-0.15 Hz\n');
fprintf('Additional component     = 2nd harmonic\n');
fprintf('Initial AFO frequency    = %.2f Hz\n',f0);

fprintf('Final AFO frequency      = %.3f Hz\n', ...
    f_AFO(end));

fprintf('============================================\n');


%% PART (f)

% Defining constants


% Teaching signal

t = 0:dt:120;

% Teaching signal with two frequency components
theta_d = sin(2*pi*1.5*t) + ...
          0.5*sin(2*pi*3*t);

% Values to compare

M_values  = [1 2 3];
f0_values = [0.5 1.0 2.0];

% Store results

frequency_results = zeros(length(M_values),length(t));

% AFO learning for different M and initial frequencies

for c = 1:length(M_values)

    m  = M_values(c);
    f0 = f0_values(c);

    th_cap = zeros(size(t));
    E      = zeros(size(t));
    omega  = zeros(size(t));

    % State vector
    y = zeros(1,2*m+2);

    % Initial fundamental frequency
    y(m+1) = 2*pi*f0;

    % AFO learning

    for x = 1:length(t)

        omega(x) = y(m+1);

        % Learned signal
        th_cap(x) = y(2*m+2);

        for i = 1:m
            th_cap(x) = th_cap(x) + ...
                y(m+1+i)*sin(y(i));
        end

        % Error
        E(x) = theta_d(x) - th_cap(x);

        % Phase update
        for j = 1:m
            y(j) = y(j) + dt*( ...
                j*y(m+1) + ...
                epsilon*E(x)*cos(y(j)) );
        end

        % Frequency update
        y(m+1) = y(m+1) + ...
            dt*epsilon*E(x)*cos(y(1));

        % Amplitude update
        for k = 1:m
            y(m+1+k) = y(m+1+k) + ...
                dt*nu*E(x)*sin(y(k));
        end

        % Bias update
        y(2*m+2) = y(2*m+2) + ...
            dt*nu*E(x);

    end

    % Convert frequency to Hz
    frequency_results(c,:) = omega/(2*pi);

end

% Plot

figure

plot(t,frequency_results(1,:),'LineWidth',1.5)
hold on

plot(t,frequency_results(2,:),'LineWidth',1.5)

plot(t,frequency_results(3,:),'LineWidth',1.5)

yline(1.5,'m--','Teaching frequency', ...
    'LineWidth',1.8)

xlabel('Time (s)')
ylabel('Frequency (Hz)')

title('Part (f) - Effect of M and Initial Frequency')

legend('M = 1, f_0 = 0.5 Hz', ...
       'M = 2, f_0 = 1.0 Hz', ...
       'M = 3, f_0 = 2.0 Hz', ...
       'Teaching frequency')

grid on

% Results

fprintf('============================================\n');
fprintf('PART (f) - DIFFERENT M AND INITIAL FREQUENCY\n');
fprintf('============================================\n');

for c = 1:length(M_values)

    fprintf('M = %d\n',M_values(c));
    fprintf('Initial frequency = %.2f Hz\n',f0_values(c));
    fprintf('Final learned frequency = %.3f Hz\n\n', ...
        frequency_results(c,end));

end

fprintf('Teaching fundamental frequency = 1.50 Hz\n');
fprintf('============================================\n');