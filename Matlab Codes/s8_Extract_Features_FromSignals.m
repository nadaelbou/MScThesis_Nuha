function s8_Extract_Features_FromSignals(FeData, label)
% s8_Extract_Features_FromSignals
%
% Purpose:
%   Extract 20 Time-Domain (TD) + 12 Frequency-Domain (FD) features
%   from each (sensor, load) pair inside FeData, and save them to
%   structured .mat files for later use.
%
% Output:
%   - One file per (sensor, label) → Features/<sensor>/All_<label>_Features.mat
%   - Inside each file:
%       All_<label>_Features.Load_0   = [numSegments x 32]
%       All_<label>_Features.Load_50  = [numSegments x 32]
%       All_<label>_Features.Load_75  = [numSegments x 32]
%       All_<label>_Features.Load_100 = [numSegments x 32]
%       feature_labels = {'TD1 (BF)', ..., 'FD12 (EF)', 'TD1 (Healthy)', ...}
%       fs             = sampling rate
%       sensor         = 'cur2' or 'ac2'
%       label          = dataset label
%
% Example use:
%   s8_Extract_Features_FromSignals(FeData_h,  'Healthy');
%   s8_Extract_Features_FromSignals(FeData_bf, 'Bearing_Fault');
%   s8_Extract_Features_FromSignals(FeData_ef, 'Eccentric_Fault');

    % ---------------- CONFIGURATION ----------------
    fs       = FeData.fs;                % Sampling frequency
    win_len  = 500;                      % Length of each segment (samples)
    overlap  = 0;                        % Overlap between consecutive segments
    sensors_to_check = {'cur2','ac2'};   % Candidate sensors to process
    out_root = 'Features';               % Folder where results are saved

    % Create Features folder if it does not exist
    if ~exist(out_root,'dir'), mkdir(out_root); end

    % Base feature names (later tagged with label like (BF), (EF), (Healthy))
    base_labels = { ...
        'TD1','TD2','TD3','TD4','TD5','TD6','TD7','TD8','TD9','TD10', ...
        'TD11','TD12','TD13','TD14','TD15','TD16','TD17','TD18','TD19','TD20', ...
        'FD1','FD2','FD3','FD4','FD5','FD6','FD7','FD8','FD9','FD10','FD11','FD12'};

    % Struct/file prefix, e.g. "All_Bearing_Fault_Features"
    varname_prefix = ['All_' char(label) '_Features'];

    % ---------------- SET SHORT TAG ----------------
    % Map dataset label to short tag for feature_labels
    %   Bearing Fault   → (BF)
    %   Eccentric Fault → (EF)
    %   Healthy         → (Healthy)
    L = lower(char(label));
    if contains(L,'bearing')
        tag = 'BF';
    elseif contains(L,'eccentric')
        tag = 'EF';
    elseif contains(L,'healthy')
        tag = 'Healthy';
    else
        tag = char(label);  % fallback: just reuse label
    end

    % ---------------- LOOP OVER SENSORS ----------------
    for s = 1:numel(sensors_to_check)
        sensor = sensors_to_check{s};    % Current sensor name, e.g. 'cur2'

        % Skip sensor if not present in FeData
        if ~isfield(FeData, sensor) || isempty(FeData.(sensor)), continue; end

        % Create sensor-specific folder, e.g. Features/cur2
        sensor_out_dir = fullfile(out_root, sensor);
        if ~exist(sensor_out_dir,'dir'), mkdir(sensor_out_dir); end

        % Create feature labels with dataset tag
        % Example: "TD1 (BF)", "FD3 (EF)", "TD5 (Healthy)"
        feature_labels = cellfun(@(t) sprintf('%s (%s)', t, tag), ...
                                 base_labels, 'uni', false);

        % Struct to hold features for all loads
        perLoadStruct = struct();

        % ---------------- LOOP OVER LOADS ----------------
        loads = fieldnames(FeData.(sensor));   % e.g. {'Load_0','Load_50',...}
        for li = 1:numel(loads)
            load_name = loads{li};             % e.g. "Load_0"
            x = FeData.(sensor).(load_name);   % raw signal vector

            % Skip if no data
            if isempty(x), continue; end

            % Segment signal into windows of length win_len
            segments = buffer(x, win_len, overlap, 'nodelay');
            num_segments = size(segments, 2);

            % Allocate feature matrix: one row per segment, 32 features
            feats = zeros(num_segments, 32);

            % ---- LOOP THROUGH SEGMENTS ----
            for j = 1:num_segments
                xj  = segments(:, j);          % Current segment
                N   = length(xj);              % Segment length
                mu  = mean(xj);                % Mean value
                axj = abs(xj);                 % Absolute values

                % ---------- TIME DOMAIN FEATURES ----------
                TD1  = max(xj);                        % Max
                TD2  = rms(xj);                        % RMS
                TD3  = kurtosis(xj);                   % Kurtosis
                TD4  = skewness(xj);                   % Skewness
                TD5  = min(xj);                        % Min
                TD6  = var(xj);                        % Variance
                TD7  = TD1 - TD5;                      % Peak-to-peak
                TD8  = mean(abs(xj - mu));             % Mean abs deviation
                TD9  = TD1 / TD2;                      % Peak-to-RMS
                TD10 = max(axj);                       % Absolute peak
                TD11 = mean(axj);                      % Mean absolute value
                TD12 = TD1 / TD11;                     % Peak factor
                TD13 = TD2 / TD11;                     % Shape factor
                TD14 = TD10 / TD2;                     % Crest factor
                TD15 = TD10 / TD11;                    % Impulse factor
                TD16 = (mean(axj.^0.5))^2;             % Square-root amplitude
                TD17 = TD1 / TD16;                     % Margin factor
                TD18 = mean(xj.^2);                    % Average power
                TD19 = sqrt(sum(axj.^2)/N);            % Root-sum-square
                TD20 = TD10 / TD16;                    % Clearance factor

                % ---------- FREQUENCY DOMAIN FEATURES ----------
                Y  = fft(xj);                          % FFT
                P2 = abs(Y / N);                       % Two-sided spectrum
                P1 = P2(1:floor(N/2)+1);               % One-sided spectrum
                if numel(P1) > 2
                    P1(2:end-1) = 2 * P1(2:end-1);     % Double non-DC terms
                end
                f  = fs * (0:floor(N/2)) / N;          % Frequency axis
                K  = numel(f);                         % Number of bins
                Sk = P1(:); fk = f(:);                 % Magnitudes and freqs

                FD1  = sum(Sk) / K;                                           % Mean spectrum
                FD2  = sum((Sk - FD1).^2) / max(1,(K-1));                      % Variance
                FD3  = sum((Sk - FD1).^3) / (K * (sqrt(max(FD2,eps))^3));      % Skewness
                FD4  = sum((Sk - FD1).^4) / (K * max(FD2,eps)^2);              % Kurtosis
                FD5  = sum(fk .* Sk) / max(sum(Sk), eps);                      % Centroid
                FD6  = sum(((fk - FD5).^2) .* Sk) / K;                         % Spread
                FD7  = sqrt(sum(fk.^2 .* Sk) / max(sum(Sk), eps));             % RMS frequency
                FD8  = sqrt(sum(fk.^4 .* Sk) / max(sum(fk.^2 .* Sk), eps));    % Shape measure
                FD9  = sum(fk .* Sk) / sqrt(max(sum(Sk),eps) * max(sum(fk.^4 .* Sk),eps));
                FD10 = FD6 / max(FD5, eps);                                    % Spread / centroid
                FD11 = sum(((fk - FD5).^3) .* Sk) / (K * (max(FD6,eps)^1.5));  % Alt skewness
                FD12 = sum(((fk - FD5).^4) .* Sk) / (K * (max(FD6,eps)^2));    % Alt kurtosis

                % Collect all 32 features in one row
                feats(j,:) = [TD1 TD2 TD3 TD4 TD5 TD6 TD7 TD8 TD9 TD10, ...
                              TD11 TD12 TD13 TD14 TD15 TD16 TD17 TD18 TD19 TD20, ...
                              FD1 FD2 FD3 FD4 FD5 FD6 FD7 FD8 FD9 FD10 FD11 FD12];
            end

            % Store features matrix into per-load struct
            perLoadStruct.(load_name) = feats;
        end

        % ---------------- SAVE RESULTS ----------------
        % File path: Features/<sensor>/All_<label>_Features.mat
        out_path = fullfile(sensor_out_dir, [varname_prefix '.mat']);

        % Package everything into struct S
        S = struct();
        S.(varname_prefix) = perLoadStruct;   % Struct with Load_0, Load_50, ...
        S.feature_labels   = feature_labels;  % Feature names with tag
        S.fs               = fs;              % Sampling rate
        S.sensor           = sensor;          % Sensor name
        S.label            = char(label);     % Dataset label

        % Also push results into workspace (optional)
        assignin('base', varname_prefix, perLoadStruct);
        assignin('base', 'feature_labels', feature_labels);

        % Save to .mat file
        save(out_path, '-struct', 'S');
    end
end



