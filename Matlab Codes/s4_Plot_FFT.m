function s4_Plot_FFT(Data, label, Data_compare, label_compare, outRoot)
% s4_Plot_FFT - Computes, plots, and saves FFT data of all available signals.
% Usage (as in your main script):
%   s4_Plot_FFT(Data_h, 'Healthy');                          % single dataset
%   s4_Plot_FFT(Data_h, 'Healthy', Data_bf, 'Bearing Fault');% comparison
%
% Optional 5th arg outRoot to change save root (default ./Outputs/FFT).

    if nargin < 5 || isempty(outRoot)
        outRoot = fullfile(pwd, 'Outputs', 'FFT');           % default root
    end
    if ~isfolder(outRoot), mkdir(outRoot); end

    fs = Data.fs;                                            % sampling rate

    % Configure plot types (use 'semilogy' for log Y)
    plotTypeConfig = struct( ...
        'cur2', 'linear', ...
        'ac0',  'linear', ...
        'ac1',  'linear', ...
        'ac2',  'linear' ...
    );

    % Friendly titles by field
    ylabels = struct( ...
        'cur1', 'Phase Current A', ...
        'cur2', 'Phase Current B', ...
        'cur3', 'Phase Current C', ...
        'ac0',  'Vertical Acceleration', ...
        'ac1',  'Horizontal Acceleration', ...
        'ac2',  'Axial Acceleration', ...
        'vol1', 'Line Voltage A-B', ...
        'vol2', 'Line Voltage B-C', ...
        'vol3', 'Line Voltage C-A', ...
        'leakflux', 'Leakage Flux', ...
        'airgflux', 'Airgap Flux' ...
    );

    % Decide save folder (single or compare)
    if nargin > 3 && ~isempty(Data_compare) && ~isempty(label_compare)
        outDir = fullfile(outRoot, 'Compare', ...
                 [sanitize(label) '_vs_' sanitize(label_compare)]);
    else
        outDir = fullfile(outRoot, sanitize(label));
    end
    if ~isfolder(outDir), mkdir(outDir); end

    % Loop over fields in the primary dataset
    signalFields = fieldnames(Data);
    for i = 1:numel(signalFields)
        fieldname = signalFields{i};
        if strcmp(fieldname,'fs'), continue; end
        if isempty(Data.(fieldname)), continue; end

        sig = Data.(fieldname)(:);                        % column
        sig = sig - mean(sig);                            % remove DC
        [f_axis, amp_axis] = FastFourierTransform(sig, fs);

        % Comparison data if present
        compare_exists = (nargin > 3) && isfield(Data_compare, fieldname) ...
                         && ~isempty(Data_compare.(fieldname));
        if compare_exists
            sig2 = Data_compare.(fieldname)(:);
            sig2 = sig2 - mean(sig2);
            [f_axis_cmp, amp_axis_cmp] = FastFourierTransform(sig2, Data_compare.fs);
        end

        % Save FFT arrays to MAT
        FFT_Data = struct();
        FFT_Data.Main.Frequency = f_axis;
        FFT_Data.Main.Amplitude = amp_axis;
        if compare_exists
            FFT_Data.Compare.Frequency = f_axis_cmp;
            FFT_Data.Compare.Amplitude = amp_axis_cmp;
        end
        save(fullfile(outDir, [sanitize(label) '_' fieldname '_FFT.mat']), 'FFT_Data');

        % ---- Plot & Save ----
        f = figure('Visible','on'); clf;
        plot_type = 'linear';
        if isfield(plotTypeConfig, fieldname), plot_type = plotTypeConfig.(fieldname); end

        switch lower(plot_type)
            case 'semilogy'
                semilogy(f_axis, amp_axis, 'b', 'LineWidth', 1); hold on;
                if compare_exists, semilogy(f_axis_cmp, amp_axis_cmp, 'r', 'LineWidth', 1); end
            otherwise
                plot(f_axis, amp_axis, 'b', 'LineWidth', 1); hold on;
                if compare_exists, plot(f_axis_cmp, amp_axis_cmp, 'r', 'LineWidth', 1); end
        end

        grid on;
        xlabel('Frequency (Hz)', 'FontWeight','bold','FontSize',12);
        ylabel('Amplitude (a.u.)', 'FontWeight','bold','FontSize',12);
        xlim([0 200]);                                     % adjust if needed

        % Title + legend
        if isfield(ylabels, fieldname)
            baseName = ylabels.(fieldname);
        else
            baseName = fieldname;
        end
        if compare_exists
            title(sprintf('FFT Comparison: %s vs %s — %s', label, label_compare, baseName), ...
                'FontWeight','bold','FontSize',14);
            legend(label, label_compare, 'Location','best');
            pngName = sprintf('%s_%s_vs_%s_%s.png', sanitize(baseName), ...
                               sanitize(label), sanitize(label_compare), fieldname);
            figName = strrep(pngName,'.png','.fig');
        else
            title(sprintf('%s — %s FFT', label, baseName), 'FontWeight','bold','FontSize',14);
            pngName = sprintf('%s_%s_%s.png', sanitize(baseName), sanitize(label), fieldname);
            figName = strrep(pngName,'.png','.fig');
        end

        savefig(f, fullfile(outDir, figName));              % .fig
        saveas(f, fullfile(outDir, pngName));              % .png
        close(f);
    end
end

% -------------------------------------------------------------------------
function [frequency_axis, amplitude_axis] = FastFourierTransform(signal, fs)
% Single-sided FFT magnitude with Hann window.

    signal = signal(:);                        % column
    N = length(signal);                        % samples
    if N < 2, frequency_axis = []; amplitude_axis = []; return; end

    w = hann(N);                               % Hann window
    xw = signal .* w;                          % apply window
    X = fft(xw);                               % FFT

    frequency_axis = (0:floor(N/2))' * (fs / N);

    amp2 = abs(X) / N;                         % two-sided mag
    amplitude_axis = amp2(1:floor(N/2)+1);     % single-sided
    if numel(amplitude_axis) >= 3
        amplitude_axis(2:end-1) = 2 * amplitude_axis(2:end-1);
    end
end

% -------------------------------------------------------------------------
function s = sanitize(str)
% Safe token for file/folder names
    s = regexprep(str, '[^\w\- ]', '');
    s = strtrim(s);
    s = strrep(s, ' ', '_');
    if isempty(s), s = 'Unnamed'; end
end
