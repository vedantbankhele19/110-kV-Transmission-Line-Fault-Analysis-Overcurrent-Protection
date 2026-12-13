%% Automated 5-Fault Protection Study (MATLAB R2026b)
% Tests: L-G, L-L, L-L-G, L-L-L, and L-L-L-G with Overcurrent Relay Connected
clear all;
clc; 
close all;

% --- 1. USER CONFIGURATION ---
modelName  = 'DAY_3AND4_POWER_SYSTEM_FAULT_MODEL_RELAY_PROTECTION';
faultBlock = [modelName '/Fault (Three-Phase)'];
paramName  = 'fault_type_option';

load_system(modelName);

% --- 2. DEFINE ALL 5 FAULT SCENARIOS ---
faultTypes = {'1', ...   % Single-phase to ground (a-g)
              '4', ...   % Two-phase (a-b)
              '7', ...   % Two-phase to ground (a-b-g)
              '10', ...  % Three-phase (a-b-c)
              '11'};     % Three-phase to ground (a-b-c-g)

labels = {'L-G (a-g)', ...
          'L-L (a-b)', ...
          'L-L-G (a-b-g)', ...
          'L-L-L (a-b-c)', ...
          'L-L-L-G (a-b-c-g)'};

numFaults    = length(faultTypes);
peakCurrents = zeros(numFaults, 1);
minVoltages  = zeros(numFaults, 1);

figure('Name', 'Automated 5-Fault Protection Study', 'Color', 'w', 'Position', [100 100 1100 750]);

% --- 3. RUN BATCH SIMULATIONS ---
for i = 1:numFaults
    fprintf('Running simulation %d/%d: %s...\n', i, numFaults, labels{i});
    
    % Update Fault Type in Simulink
    set_param(faultBlock, paramName, faultTypes{i});
    
    % Execute Simulation (Relay Connected)
    simOut = sim(modelName, 'StopTime', '0.3');
    
    % Extract Logged Scope Data
    rawV = simOut.get('outV');
    rawI = simOut.get('outI');

    tI    = rawI{1}.Values.Time;
    I_abc = squeeze(rawI{1}.Values.Data);
    
    tV    = rawV{1}.Values.Time;
    V_abc = squeeze(rawV{1}.Values.Data);
    
    % FIX: Ensure rows = Time steps and columns = Phases [N x 3]
    if size(I_abc, 1) ~= length(tI)
        I_abc = I_abc.';
    end
    if size(V_abc, 1) ~= length(tV)
        V_abc = V_abc.';
    end
    
    % Measure Peak Fault Current & Minimum Phase Voltage during fault window (0.10s - 0.15s)
    faultIdxI       = (tI >= 0.10) & (tI <= 0.15);
    faultIdxV       = (tV >= 0.10) & (tV <= 0.15);
    
    peakCurrents(i) = max(abs(I_abc(faultIdxI, :)), [], 'all');
    minVoltages(i)  = min(max(abs(V_abc(faultIdxV, :)), [], 1));
    
    % Plot Current Waveform in a 3x2 Grid
    subplot(3, 2, i);
    plot(tI, I_abc, 'LineWidth', 1.2);
    grid on;
    title([labels{i} ' | Peak I = ' num2str(round(peakCurrents(i))) ' A']);
    xlabel('Time (s)');
    ylabel('Current (A)');
    xlim([0.05 0.25]);
    if i == 1
        legend('Phase A', 'Phase B', 'Phase C', 'Location', 'northeast');
    end
end

% --- 4. DISPLAY SUMMARY TABLE ---
ResultsTable = table(labels', round(peakCurrents, 1), round(minVoltages / 1e3, 2), ...
    'VariableNames', {'Fault_Type', 'Peak_Fault_Current_A', 'Min_Voltage_kV'});

disp(' ');
disp('================ AUTOMATED 5-FAULT PROTECTION SUMMARY ================');
disp(ResultsTable);
