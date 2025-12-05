function s5_Plot_TimeFrequency_Current(Data, label, outRoot)
% Plot_TimeFrequency_Current
% Applies a 60 Hz notch, then plots CWT and STFT for current signals.
% STFT is styled to LOOK LIKE the CWT plot with consistent energy scaling.
%
% Expects in Data:
%   Data.fs   -> sampling rate (Hz)
%   Data.cur1, Data.cur2, Data.cur3 -> current channels (column vectors)

    if nargin < 3 || isempty(outRoot)
        outRoot = fullfile(pwd, 'Outputs', 'TimeFrequency', 'Current');      % default root
    end
    if ~isfolder(outRoot), mkdir(outRoot); end
    outDir = fullfile(outRoot, sanitize(label));                  % per-label folder
    if ~isfolder(outDir), mkdir(outDir); end

    fs = Data.fs;                                     % Sampling rate (Hz)

    %% ------------------ Parameters ----------------------------
    fmaxPlot   = 1000;                                % Max freq to show (Hz)
    tspanPlotS = 1;                                   % Show 1 second
    caxisMax   = 1.0;                                 % Normalized color scale
    winLen     = 256;                                 % STFT window length
    overlap    = 128;                                 % STFT overlap
    nfft       = 512;                                 % FFT length

    % Design 60 Hz notch filter
    bsFilt = designfilt('bandstopiir', ...
        'FilterOrder', 8, ...
        'HalfPowerFrequency1', 59, ...
        'HalfPowerFrequency2', 61, ...
        'SampleRate', fs);

    %% ------------------ Plot Each Current Channel -------------
    currentSignals = {'cur1','cur2','cur3'};
    for i = 1:numel(currentSignals)
        fname = currentSignals{i};
        if ~isfield(Data, fname) || isempty(Data.(fname))
            continue;
        end

        % --------- Preprocessing ----------
        x_raw = Data.(fname)(:);                      % ensure column

        % Drop startup transient (same guard logic as your main snippet)
        nDrop1 = min(250000, max(0, numel(x_raw)-1));
        if numel(x_raw) > nDrop1
            x_raw = x_raw(nDrop1:end);
        end

        % Apply 60 Hz notch with zero-phase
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

        %% ====================== CWT ======================
        [cfs, frq] = cwt(x_sig, 'amor', fs);         % CWT (complex)
        cfsMag = abs(cfs);
        cfsMag = cfsMag ./ max(cfsMag(:));           % normalize to [0,1]

        fCWT = figure('Visible','on'); clf;
        surf(t, frq, cfsMag, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        ylim([0, fmaxPlot]); xlim([0, tspanPlotS]);
        caxis([0, caxisMax]);
        title([label ' - ' fname ' CWT (normalized)']);
        xlabel('Time (s)'); ylabel('Frequency (Hz)');
        colorbar;

        % ---- save CWT (.fig + .png) ----
        cwtFigName = sprintf('%s_CWT.fig', fname);
        cwtPngName = sprintf('%s_CWT.png', fname);
        savefig(fCWT, fullfile(outDir, cwtFigName));
        saveas(fCWT, fullfile(outDir, cwtPngName));
        close(fCWT);

        %% ====================== STFT ======================
        % Take exactly the same 1-second slice used on the CWT x-axis
        Ns  = min(round(tspanPlotS*fs), numel(x_sig));
        x1s = x_sig(1:Ns);

        % STFT with Hamming window; scale magnitude by window RMS
        win = hamming(winLen,'periodic');
        [S, F, Tstft] = stft(x1s, fs, ...
            'Window', win, ...
            'OverlapLength', overlap, ...
            'FFTLength', nfft);

        Smag = abs(S) ./ sqrt(sum(win.^2));          % window RMS scaling
        Smag = Smag ./ max(Smag(:));                 % normalize to [0,1]

        % Limit frequencies to 0–fmaxPlot Hz
        fmask = (F >= 0) & (F <= fmaxPlot);
        Fp    = F(fmask);
        Sp    = Smag(fmask, :);

        fSTFT = figure('Visible','on'); clf;
        surf(Tstft, Fp, Sp, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        xlim([0, tspanPlotS]); ylim([0, fmaxPlot]);
        caxis([0, caxisMax]);
        title([label ' - ' fname ' STFT (normalized)']);
        xlabel('Time (s)'); ylabel('Frequency (Hz)');
        colorbar;

        % ---- save STFT (.fig + .png) ----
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
