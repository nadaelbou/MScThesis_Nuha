function s6_Plot_TimeFrequency_Vibration(Data, label, outRoot)
% Plot_TimeFrequency_Vibration - Plots CWT and STFT of vibration signals
% Mirrors s5_Plot_TimeFrequency_Current style/logic, but for ac0/ac1/ac2.
%
% Inputs:
%   Data  - struct with vibration signals (ac0/ac1/ac2) and Data.fs
%   label - label used in titles and output folder (e.g., 'Healthy', 'Faulty')
%   outRoot (optional) - root folder to save plots (default ./Outputs/TimeFrequency)

    if nargin < 3 || isempty(outRoot)
        outRoot = fullfile(pwd, 'Outputs', 'TimeFrequency', 'Vibration');      % default root
    end
    if ~isfolder(outRoot), mkdir(outRoot); end
    outDir = fullfile(outRoot, sanitize(label));                  % per-label folder
    if ~isfolder(outDir), mkdir(outDir); end

    fs = Data.fs;  % Sampling frequency

    % ---------------- Parameters (match current TF style) ----------------
    fmaxPlot   = 1000;    % Max freq to show (Hz)
    tspanPlotS = 1;       % Show 1 second
    caxisMax   = 1.0;     % Normalized color scale
    winLen     = 256;     % STFT window length
    overlap    = 128;     % STFT overlap
    nfft       = 512;     % FFT length

    % Vibration: wider notch around ~30 Hz (as in your original vibration code)
    bsFilt = designfilt('bandstopiir', ...
        'FilterOrder', 8, ...
        'HalfPowerFrequency1', 28, ...
        'HalfPowerFrequency2', 31, ...
        'SampleRate', fs);

    vibrationSignals = {'ac0', 'ac1', 'ac2'};

    for i = 1:length(vibrationSignals)
        fname = vibrationSignals{i};
        if ~isfield(Data, fname) || isempty(Data.(fname))
            continue;  % Skip if field doesn't exist or empty
        end

        % ---------------- Pre-processing (consistent with s5) ----------------
        x_raw = Data.(fname)(:);

        % Trim startup transient
        nDrop1 = min(250000, max(0, numel(x_raw)-1));
        if numel(x_raw) > nDrop1
            x_raw = x_raw(nDrop1:end);
        end

        % Apply bandstop (around 30 Hz) with zero-phase
        x_filt = filtfilt(bsFilt, x_raw);

        % Drop extra transient
        nDrop2 = min(25000, max(0, numel(x_filt)-1));
        if numel(x_filt) > nDrop2
            x_filt = x_filt(nDrop2:end);
        end

        % Normalize by RMS for fair comparison
        xr = rms(x_filt);
        if xr == 0, xr = 1; end
        x_sig = x_filt ./ xr;

        % Time vector for full processed signal
        N = numel(x_sig);
        t = (0:N-1).'/fs;

        % ----------------------------- CWT -----------------------------
        [cfs, frq] = cwt(x_sig, 'amor', fs);
        cfsMag = abs(cfs);
        cfsMag = cfsMag ./ max(cfsMag(:));   % normalize to [0,1]

        fCWT = figure('Visible','on'); clf;
        surf(t, frq, cfsMag, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        ylim([0, fmaxPlot]); xlim([0, tspanPlotS]);
        caxis([0, caxisMax]);
        title([label ' - ' fname ' CWT (normalized)']);
        xlabel('Time (s)'); ylabel('Frequency (Hz)');
        colorbar;

        % Save CWT
        cwtFigName = sprintf('%s_CWT.fig', fname);
        cwtPngName = sprintf('%s_CWT.png', fname);
        savefig(fCWT, fullfile(outDir, cwtFigName));
        saveas(fCWT, fullfile(outDir, cwtPngName));
        close(fCWT);

        % ----------------------------- STFT ----------------------------
        Ns  = min(round(tspanPlotS*fs), numel(x_sig));  % 1-second slice
        x1s = x_sig(1:Ns);

        win = hamming(winLen,'periodic');
        [S, F, Tstft] = stft(x1s, fs, ...
            'Window', win, ...
            'OverlapLength', overlap, ...
            'FFTLength', nfft);

        % Window-RMS scaling + normalize to [0,1]
        Smag = abs(S) ./ sqrt(sum(win.^2));
        Smag = Smag ./ max(Smag(:));

        % Limit frequency axis for plotting
        fmask = (F >= 0) & (F <= fmaxPlot);
        Fp = F(fmask);
        Sp = Smag(fmask, :);

        fSTFT = figure('Visible','on'); clf;
        surf(Tstft, Fp, Sp, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        xlim([0, tspanPlotS]); ylim([0, fmaxPlot]);
        caxis([0, caxisMax]);
        title([label ' - ' fname ' STFT (normalized)']);
        xlabel('Time (s)'); ylabel('Frequency (Hz)');
        colorbar;

        % Save STFT
        stftFigName = sprintf('%s_STFT.fig', fname);
        stftPngName = sprintf('%s_STFT.png', fname);
        savefig(fSTFT, fullfile(outDir, stftFigName));
        saveas(fSTFT, fullfile(outDir, stftPngName));
        close(fSTFT);
    end
end

% ---------- helper to make safe folder names ----------
function s = sanitize(str)
    s = regexprep(str, '[^\w\- ]', '');
    s = strtrim(s);
    s = strrep(s, ' ', '_');
    if isempty(s), s = 'Unnamed'; end
end
