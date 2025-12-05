function s9_RanFor_FeatImp(sensor)
% s9_RanFor_FeatImp(sensor)
% -------------------------------------------------------------
% Purpose
%   Train a Random Forest to separate:
%       Fault (Bearing_Fault + Eccentric_Fault)  vs  Healthy
%   for a single sensor ('cur2' or 'ac2'), using your saved
%   per-load feature matrices. Plot top-N feature importances.
%
% Call from main (two runs):
%   s9_RanFor_FeatImp('cur2');
%   s9_RanFor_FeatImp('ac2');
% -------------------------------------------------------------

    % ---------- validate input ----------
    if nargin < 1 || ~ismember(lower(string(sensor)), ["cur2","ac2"])
        error('sensor must be ''cur2'' or ''ac2''.');
    end
    sensor = char(sensor);  % ensure char for file paths

    % ---------- build file paths for this sensor ----------
    dirFeat = fullfile('Features', sensor);                         % e.g., Features/cur2
    fHealthy = fullfile(dirFeat, 'All_Healthy_Features.mat');       % saved by s8_...
    fBF      = fullfile(dirFeat, 'All_Bearing_Fault_Features.mat');
    fEF      = fullfile(dirFeat, 'All_Eccentric_Fault_Features.mat');

    % ---------- check files exist ----------
    assert(exist(fHealthy,'file')==2, 'Missing file: %s', fHealthy);
    assert(exist(fBF,'file')==2,      'Missing file: %s', fBF);
    assert(exist(fEF,'file')==2,      'Missing file: %s', fEF);

    % ---------- load .mat files ----------
    S_H = load(fHealthy);   % contains: All_Healthy_Features, feature_labels, ...
    S_B = load(fBF);        % contains: All_Bearing_Fault_Features, feature_labels, ...
    S_E = load(fEF);        % contains: All_Eccentric_Fault_Features, feature_labels, ...

    % ---------- fetch main structs (per-load matrices) ----------
    Hname = 'All_Healthy_Features';
    Bname = 'All_Bearing_Fault_Features';
    Ename = 'All_Eccentric_Fault_Features';
    assert(isfield(S_H,Hname) && isstruct(S_H.(Hname)), 'Missing %s in %s', Hname, fHealthy);
    assert(isfield(S_B,Bname) && isstruct(S_B.(Bname)), 'Missing %s in %s', Bname, fBF);
    assert(isfield(S_E,Ename) && isstruct(S_E.(Ename)), 'Missing %s in %s', Ename, fEF);

    H = S_H.(Hname);   % struct with Load_0/50/75/100 => [rows x 32]
    B = S_B.(Bname);
    E = S_E.(Ename);

    % ---------- stack loads vertically for each class ----------
    % rows = segments from all loads; columns = 32 features
    X_healthy = stackLoads(H);
    X_bf      = stackLoads(B);
    X_ef      = stackLoads(E);

    % ---------- combine Fault = BF + EF ----------
    X_fault = [X_bf; X_ef];

    % ---------- build dataset & labels ----------
    X = [X_healthy; X_fault];                         % [N x 32]
    Y = [repmat("Healthy", size(X_healthy,1), 1); ... % [N x 1] string labels
         repmat("Fault",   size(X_fault,1),   1)];

    % ---------- choose feature names for plotting (IGNORE dataset tags) ----------
    raw_labels  = pick_feature_labels(S_H, S_B, S_E, size(X,2));  % 1x32 cell
    % remove any trailing " ( ... )" like "TD14 (BF)" -> "TD14"
    plot_labels = regexprep(raw_labels, '\s*\([^)]+\)\s*$', '');

    % ---------- train Random Forest with OOB permuted importance ----------
    %  - 100 trees is a good default (increase if you want smoother OOB)
    %  - 'Prior','empirical' adjusts for any class imbalance
    Mdl = TreeBagger(100, X, Y, ...
        'Method','classification', ...
        'OOBPredictorImportance','on', ...
        'Prior','empirical');

    % ---------- get and rank importances ----------
    imp = Mdl.OOBPermutedPredictorDeltaError(:);          % [32x1] importance per feature
    [sortedImp, idx] = sort(imp, 'descend');              % sort high → low
    topN = min(50, numel(sortedImp));                    % show up to 50

    % ---------- output folder for this sensor ----------
    outDir = fullfile(pwd, 'Outputs', 'FeatureImportance', sensor);
    if ~exist(outDir,'dir'), mkdir(outDir); end

    % ---------- plot ----------
    f = figure('Visible','on');
    bar(sortedImp(1:topN));                               % bar chart of top-N
    xticks(1:topN);
    xticklabels(plot_labels(idx(1:topN)));                % keep your original labels
    xtickangle(90);
    ylabel('Relative Importance (OOB Permuted)');
    xlabel('Feature');
    title(sprintf('RF Feature Importance — %s', sensor));
    grid on;

    % ---------- save ----------
    pngPath = fullfile(outDir, sprintf('RF_FeatureImportance_Fault_vs_Healthy_%s.png', sensor));
    figPath = fullfile(outDir, sprintf('RF_FeatureImportance_Fault_vs_Healthy_%s.fig', sensor));
    drawnow;
    saveas(f, pngPath);
    savefig(f, figPath);
    fprintf('Saved feature importance to:\n  %s\n  %s\n', pngPath, figPath);
end

% ===== helper: stack [Load_*] matrices vertically =====
function X = stackLoads(perLoadStruct)
% Concatenate available load matrices from a struct:
%   perLoadStruct.Load_0, .Load_50, .Load_75, .Load_100 (if present)
% Each field is [numSegments x numFeatures]. Returns X = [sumSegments x numFeatures].
    X = [];
    if isempty(perLoadStruct) || ~isstruct(perLoadStruct), return; end
    loads = fieldnames(perLoadStruct);
    for i = 1:numel(loads)
        blk = perLoadStruct.(loads{i});
        if ~isempty(blk)
            X = [X; blk]; %#ok<AGROW>  % few loads → growth is fine
        end
    end
end

% ===== helper: pick feature labels from any of the three files =====
function labels = pick_feature_labels(SH, SB, SE, nCols)
% Use the first available label vector that matches the feature count.
% This preserves your original '(BF)/(EF)/(Healthy)' suffixes.
    if isfield(SH,'feature_labels') && numel(SH.feature_labels)==nCols
        labels = SH.feature_labels;
    elseif isfield(SB,'feature_labels') && numel(SB.feature_labels)==nCols
        labels = SB.feature_labels;
    elseif isfield(SE,'feature_labels') && numel(SE.feature_labels)==nCols
        labels = SE.feature_labels;
    else
        labels = arrayfun(@(k) sprintf('F%d',k), 1:nCols, 'uni', false);  % fallback
    end
end
