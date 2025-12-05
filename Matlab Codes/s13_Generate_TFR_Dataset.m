function s13_Generate_TFR_Dataset()

% ---------- parameters ----------
winLen  = 10000;  % samples per window (e.g., 10000)
overlap = 50;     % percent overlap (50% required)

outRoot = fullfile(pwd, 'Outputs', 'TFR Dataset');

% ---------- pull cases from base workspace ----------
cases = { ...
    'Healthy Image',         evalin('base','Data_h'); ...
    'Bearing Fault Image',   evalin('base','Data_bf'); ...
    'Eccentric Fault Image', evalin('base','Data_ef')  ...
};

% ---------- generate for each case & signal ----------
for ci = 1:size(cases,1)
    caseFolder = cases{ci,1};
    D          = cases{ci,2};  % struct with fs, cur2, ac2

    % cur2 (current) -> 59–61 Hz notch
    if isfield(D,'cur2') && ~isempty(D.cur2)
        gen_TFR_images_keep_logic(D, 'cur2', winLen, overlap, ...
            fullfile(outRoot, caseFolder, 'cur2'), [59 61]);
    end

    % ac2 (vibration) -> 29–31 Hz notch
    if isfield(D,'ac2') && ~isempty(D.ac2)
        gen_TFR_images_keep_logic(D, 'ac2', winLen, overlap, ...
            fullfile(outRoot, caseFolder, 'ac2'), [29 31]);
    end
end

disp('TFR image generation complete.');

function gen_TFR_images_keep_logic(Data, signalField, winLen, overlapPct, outDir, notchHz)
% Generate CWT & STFT JPGs over overlapped windows using the SAME logic
% as s5_Plot_TimeFrequency_Current (RMS normalization, window-RMS for STFT,
% normalize CWT/STFT magnitude to [0,1], jet colormap, same freq caps).

    assert(isfield(Data,'fs') && ~isempty(Data.fs), 'Data.fs is required.');
    assert(isfield(Data,signalField) && ~isempty(Data.(signalField)), 'Signal missing.');
    x  = Data.(signalField)(:);
    fs = Data.fs;

    % ---- notch filter (per your spec) ----
    bsFilt = designfilt('bandstopiir', ...
        'FilterOrder', 8, ...
        'HalfPowerFrequency1', notchHz(1), ...
        'HalfPowerFrequency2', notchHz(2), ...
        'SampleRate', fs);
    x = filtfilt(bsFilt, x);     % zero-phase

    % ---- RMS normalization (same logic as your s5) ----
    xr = rms(x);  if xr == 0, xr = 1; end
    x  = x ./ xr;

    % ---- windowing with 50% overlap ----
    N   = numel(x);
    hop = max(1, round(winLen * (1 - overlapPct/100)));  % 50% overlap -> hop = winLen/2
    nWins = floor((N - winLen) / hop) + 1;
    if nWins < 1
        warning('%s: signal shorter than window.', signalField); return;
    end

    % ---- output folders ----
    outCWT  = fullfile(outDir, 'CWT');   if ~exist(outCWT,'dir'),  mkdir(outCWT);  end
    outSTFT = fullfile(outDir, 'STFT');  if ~exist(outSTFT,'dir'), mkdir(outSTFT); end

    % ---- plotting params (match your s5 logic) ----
    fmaxPlot  = 1000;      % Hz (both CWT/STFT views)
    caxisMax  = 1.0;       % normalized upper limit
    
    % STFT params
    winLenSTFT = 256;
    overlapSTFT = 128;
    nfftSTFT    = 512;
    winSTFT     = hamming(winLenSTFT,'periodic');

    % time axis for each window (for CWT plot)
    tAxis = (0:winLen-1).'/fs;

    for w = 1:nWins
        idx0 = (w-1)*hop + 1;
        seg  = x(idx0 : idx0 + winLen - 1);

        % ====================== CWT ======================
        [cfs, frq] = cwt(seg, 'amor', fs);
        cfsMag = abs(cfs);
        cfsMag = cfsMag ./ max(cfsMag(:));  % normalize to [0,1]

        fCWT = figure('Visible','off'); clf;
        surf(tAxis, frq, cfsMag, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        ylim([0, fmaxPlot]); xlim([0, tAxis(end)]);
        caxis([0, caxisMax]);
        % dataset images usually without clutter:
        set(gca,'XTickLabel',[],'XLabel',[],'YTickLabel',[],'YLabel',[],'Title',[]);
        drawnow;
        saveas(fCWT, fullfile(outCWT, sprintf('Sample %d.jpg', w)));
        close(fCWT);

        % ====================== STFT ======================
        [S, F, T] = stft(seg, fs, ...
            'Window', winSTFT, ...
            'OverlapLength', overlapSTFT, ...
            'FFTLength', nfftSTFT);

        % window-RMS scaling (your s5 logic), then normalize to [0,1]
        Smag = abs(S) ./ sqrt(sum(winSTFT.^2));
        Smag = Smag ./ max(Smag(:));

        fmask = (F >= 0) & (F <= fmaxPlot);
        Fp = F(fmask);  Sp = Smag(fmask,:);

        fSTFT = figure('Visible','off'); clf;
        surf(T, Fp, Sp, 'EdgeColor', 'none');
        view(2); shading interp; colormap jet;
        xlim([0, max(T)]); ylim([0, fmaxPlot]);
        caxis([0, caxisMax]);
        set(gca,'XTickLabel',[],'XLabel',[],'YTickLabel',[],'YLabel',[],'Title',[]);
        drawnow;
        saveas(fSTFT, fullfile(outSTFT, sprintf('Sample %d.jpg', w)));
        close(fSTFT);
    end

    fprintf('%s: %d windows (win=%d, overlap=%d%%) -> %s\n', ...
        signalField, nWins, winLen, overlapPct, outDir);
end
end