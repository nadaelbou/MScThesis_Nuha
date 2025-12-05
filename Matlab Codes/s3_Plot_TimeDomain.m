function s3_Plot_TimeDomain(Data, label, outRoot)
% s3_Plot_TimeDomain - Plots time-domain signals and saves figures                % comment: function signature (3rd arg optional)
% Inputs:
%   Data  : struct containing signals and Data.fs                                 % comment: Data must have fs
%   label : text shown in plot titles, also used for folder name                  % comment: e.g., 'Healthy', 'Bearing Fault', 'Eccentric Fault'
%   outRoot (optional): root folder to save plots (default ./Outputs/TimeDomain)  % comment: optional override

    if nargin < 3 || isempty(outRoot)                                             % comment: if caller didn't provide outRoot
        outRoot = fullfile(pwd,'Outputs','TimeDomain');                           % comment: default output root
    end
    if ~isfield(Data,'fs')                                                        % comment: make sure sampling freq exists
        error('Data.fs (sampling frequency) is required.');                       % comment: fail early if missing
    end
    if ~isfolder(outRoot)                                                         % comment: ensure the root folder exists
        mkdir(outRoot);                                                           % comment: create it when missing
    end
    outDir = fullfile(outRoot, sanitize(label));                                  % comment: per-label subfolder (e.g., Eccentric_Fault)
    if ~isfolder(outDir)                                                          % comment: ensure per-label folder exists
        mkdir(outDir);                                                            % comment: create it
    end

    L  = getSignalLength(Data);                                                   % comment: get a valid signal length from Data
    Ts = 1 / Data.fs;                                                             % comment: sampling period (s)
    t  = (0:Ts:(L - 1) * Ts)';                                                    % comment: time vector (column)

    signalFields = fieldnames(Data);                                              % comment: list all fields in Data
    for i = 1:length(signalFields)                                                % comment: loop through each field
        fname = signalFields{i};                                                  % comment: current field name
        if ~strcmp(fname,'fs') && ~isempty(Data.(fname))                          % comment: skip fs / empty fields
            xi = Data.(fname)(:);                                                 % comment: take as column vector
            Data.(fname) = xi - mean(xi) * ones(length(xi),1);                    % comment: remove DC using explicit vector form
        end
    end

    % Vibration (will include eccentric cases too—label is used in title) --------
    maybePlot(Data,'ac0',      t,'Vertical Acceleration (m/s^2)',   [label ' - Vibration: Vertical'],   outDir);  % comment: plot if present
    maybePlot(Data,'ac1',      t,'Horizontal Acceleration (m/s^2)', [label ' - Vibration: Horizontal'], outDir);  % comment: plot if present
    maybePlot(Data,'ac2',      t,'Axial Acceleration (m/s^2)',      [label ' - Vibration: Axial'],      outDir);  % comment: plot if present

    % Flux -----------------------------------------------------------------------
    maybePlot(Data,'leakflux', t,'Leakage Flux (Volts)',            [label ' - Leakage Flux'],          outDir);  % comment: plot if present
    maybePlot(Data,'airgflux', t,'Airgap Flux (Volts)',             [label ' - Airgap Flux'],           outDir);  % comment: plot if present

    % Voltages -------------------------------------------------------------------
    maybePlot(Data,'vol1',     t,'Line Voltage A-B (Volts)',        [label ' - Voltage: A-B'],          outDir);  % comment: plot if present
    maybePlot(Data,'vol2',     t,'Line Voltage B-C (Volts)',        [label ' - Voltage: B-C'],          outDir);  % comment: plot if present
    maybePlot(Data,'vol3',     t,'Line Voltage C-A (Volts)',        [label ' - Voltage: C-A'],          outDir);  % comment: plot if present

    % Currents -------------------------------------------------------------------
    maybePlot(Data,'cur1',     t,'Phase Current A (Amp)',           [label ' - Current: Phase A'],      outDir);  % comment: plot if present
    maybePlot(Data,'cur2',     t,'Phase Current B (Amp)',           [label ' - Current: Phase B'],      outDir);  % comment: plot if present
    maybePlot(Data,'cur3',     t,'Phase Current C (Amp)',           [label ' - Current: Phase C'],      outDir);  % comment: plot if present
end

function maybePlot(Data, fieldname, t, ylabelText, titleText, outDir)
% maybePlot - If a field exists, plot and save it
    if isfield(Data,fieldname) && ~isempty(Data.(fieldname))                       % comment: guard check
        y  = Data.(fieldname)(:);                                                  % comment: signal as column
        tt = t(1:min(numel(t),numel(y)));                                          % comment: match time vector to signal length
        yy = y(1:numel(tt));                                                       % comment: match signal length to time vector
        plotSignal(tt,yy,ylabelText,titleText,outDir,fieldname);                   % comment: plot & save
    end
end

function plotSignal(t,y,ylabelText,titleText,outDir,fieldname)
% plotSignal - Headless plot + save .fig and .png
    f = figure('Visible','on'); clf;                                               % comment: create hidden figure for speed
    plot(t,y,'LineWidth',1); grid on;                                              % comment: plot and enable grid
    xlabel('Time (s)','FontWeight','bold','FontSize',12);                          % comment: x label
    ylabel(ylabelText,'FontWeight','bold','FontSize',12);                          % comment: y label
    title(titleText,'FontWeight','bold','FontSize',14);                            % comment: title includes label
    base = sprintf('%s',fieldname);                                                % comment: base filename from field name
    saveas(f, fullfile(outDir,[base '.fig']));                                     % comment: save MATLAB figure
    saveas(f, fullfile(outDir,[base '.png']));                                     % comment: save PNG
    close(f);                                                                      % comment: close figure to free memory
end

function L = getSignalLength(Data)
% getSignalLength - Returns the length of the first valid vector in Data (ignores fs)
    signalFields = fieldnames(Data);                                                % comment: get all fields
    for i = 1:length(signalFields)                                                  % comment: loop
        fname = signalFields{i};                                                    % comment: current field
        if ~strcmp(fname,'fs') && isvector(Data.(fname)) && ~isempty(Data.(fname))  % comment: valid data field?
            L = length(Data.(fname));                                               % comment: return its length
            return                                                                  % comment: stop after first valid field
        end
    end
    error('No valid signal field found in Data struct.');                           % comment: if nothing found
end

function s = sanitize(str)
% sanitize - Make label safe for folder names
    s = regexprep(str,'[^\w\- ]','');                                              % comment: keep letters/numbers/space/-
    s = strtrim(s);                                                                % comment: trim edges
    s = strrep(s,' ','_');                                                         % comment: spaces -> underscores
    if isempty(s), s = 'Unnamed'; end                                              % comment: fallback
end
