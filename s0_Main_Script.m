clc; clear; close all

% Load datasets
s1_LoadDatafiles();     % Save datafiles in workspace
fs_common = 10240;      % Sampling frequency (same for all datasets)
s2_Select_Datasets();   % Select necessary data for processing from workspace

%% Plot Chosen Datasets

%s3_Plot_TimeDomain(Data_h, 'Healthy');             % Healthy data plot in TD
%s3_Plot_TimeDomain(Data_bf, 'Bearing Fault');      % Bearing Fault data plot in TD
%s3_Plot_TimeDomain(Data_ef, 'Eccentric Fault');    % Eccentric Fault data plot in TD

%s4_Plot_FFT(Data_h, 'Healthy');                                % Only Healthy FFT
%s4_Plot_FFT(Data_bf, 'Bearing Fault');                         % Only Faulty FFT
%s4_Plot_FFT(Data_ef, 'Eccentric Fault');                       % Only Faulty FFT
%s4_Plot_FFT(Data_h, 'Healthy', Data_bf, 'Bearing Fault');      % Healthy vs Faulty FFT
%s4_Plot_FFT(Data_h, 'Healthy', Data_ef, 'Eccentric Fault');    % Healthy vs Eccentric FFT

%s5_Plot_TimeFrequency_Current(Data_h, 'Healthy');               % Healthy current data in Time-Frequency (CWT & STFT)
%s5_Plot_TimeFrequency_Current(Data_bf, 'Bearing Fault');        % Bearing Fault current data in Time-Frequency (CWT & STFT)
%s5_Plot_TimeFrequency_Current(Data_ef, 'Eccentric Fault');      % Eccentric Fault current data in Time-Frequency (CWT & STFT)

%s6_Plot_TimeFrequency_Vibration(Data_h, 'Healthy');            % Healthy current data in Time-Frequency (CWT & STFT)
%s6_Plot_TimeFrequency_Vibration(Data_bf, 'Bearing Fault');     % Bearing Fault current data in Time-Frequency (CWT & STFT)
%s6_Plot_TimeFrequency_Vibration(Data_ef, 'Eccentric Fault');   % Eccentric Fault current data in Time-Frequency (CWT & STFT)

%% Feature Segment
% After LoadDatafiles.m
%s7_Load_FeData();                                           % Select dataset for feature extraction
%s8_Extract_Features_FromSignals(FeData_h, 'Healthy');           % Extract Healthy (cur2 + ac2, all loads) dataset features
%s8_Extract_Features_FromSignals(FeData_bf, 'Bearing_Fault');    % Extract Bearing Fault (cur2 + ac2, all loads) dataset features
%s8_Extract_Features_FromSignals(FeData_ef, 'Eccentric_Fault');  % Extract Eccentric Fault (cur2 + ac2, all loads) dataset features

% Random Forest of Current (cur2)
%s9_RanFor_FeatImp('cur2');

% Random Forest of Vibration (ac2)
%s9_RanFor_FeatImp('ac2');

%% Generate Images
%s13_Generate_TFR_Dataset();

%% Select Top Features

%cols = [1 2 5 6 7 8 10 11 16 18 19 21 22 26 30 32];          % <— columns to keep (edit here)

% Bearing Fault, ac2 only:
%s14_SaveCols('bearing', 'ac2', cols);

% Other examples:
% s14_SaveCols('bearing',  'both', cols);
% s14_SaveCols('eccentric','cur2', cols);