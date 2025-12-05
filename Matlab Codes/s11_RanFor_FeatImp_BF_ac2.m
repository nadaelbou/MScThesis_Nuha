function s11_RanFor_FeatImp_BF_ac2()
% RandomForest_FeatureImportance_ac2
% Computes RF feature importance using only sensor `ac2`
% (all loads stacked) from the Features/*.mat files.

    % ---- Load saved feature sets (structs) ----
    H = load(fullfile('Features', 'All_Healthy_Features.mat')); % -> features_Healthy_all, feature_labels
    F = load(fullfile('Features', 'All_Bearing_Fault_Features.mat'));  % -> features_Faulty_all, feature_labels

    % ---- Check sensor availability ----
    if ~isfield(H.All_Healthy_Features, 'ac2') || ~isfield(F.All_Bearing_Fault_Features, 'ac2')
        error('ac2 not found in one of the MAT files. Run extraction for ac2 first.');
    end

    % ---- Gather all loads for ac2 and stack (rows = segments) ----
    Xh = stackLoads(H.All_Healthy_Features.ac2);   % [Nh x 32]
    Xf = stackLoads(F.All_Bearing_Fault_Features.ac2);    % [Nf x 32]

    % ---- Combine data and build labels ----
    X = [Xh; Xf];                                  % [N x 32]
    Y = [repmat("Healthy", size(Xh,1), 1); ...
         repmat("Bearing_Fault",  size(Xf,1),  1)];       % [N x 1] string labels

    % ---- Use feature labels from file and append sensor tag ----
    if isfield(H, 'feature_labels')
        base_labels = H.feature_labels;            % 1x32 cell
    elseif isfield(F, 'feature_labels')
        base_labels = F.feature_labels;
    else
        base_labels = strcat("F", string(1:size(X,2)));
    end
    plot_labels = strcat(string(base_labels), " (ac2)");

    % ---- Train Random Forest with OOB permuted importance ----
    Mdl = TreeBagger(100, X, Y, ...
                     'Method', 'classification', ...
                     'OOBPredictorImportance', 'on', ...
                     'Prior', 'empirical');   % handles any class imbalance

    % ---- Get and plot top-N important features ----
    importance = Mdl.OOBPermutedPredictorDeltaError(:);
    [sortedImp, idx] = sort(importance, 'descend');

    topN = min(50, numel(sortedImp));

    % ---- Create output folder for figures (Bearing_Fault) ----
    outRoot = fullfile(pwd, 'Outputs', 'FeatureImportance');
    if ~exist(outRoot, 'dir'), mkdir(outRoot); end
    outDir  = fullfile(outRoot, 'Bearing_Fault');
    if ~exist(outDir, 'dir'), mkdir(outDir); end

    % ---- Plot + save ----
    f = figure('Visible','on');
    bar(sortedImp(1:topN));
    xticks(1:topN);
    xticklabels(plot_labels(idx(1:topN)));
    xtickangle(45);
    ylabel('Relative Importance');
    xlabel('Feature');
    title('Bearing Fault Random Forest Feature Importance — ac2 (all loads)');
    grid on;

    % Save both .fig and .png
    figPath = fullfile(outDir, 'RF_FeatureImportance_Bearing_Fault_ac2.fig');
    pngPath = fullfile(outDir, 'RF_FeatureImportance_Bearing_Fault_ac2.png');
    drawnow;                   % ensure render complete
    savefig(f, figPath);       % FIG (compact format)
    saveas(f, pngPath);        % PNG
    % close(f);                % uncomment if you don’t want the window left open
end


% ---------- helper: stack [Load_*] matrices vertically ----------
function X = stackLoads(sensorStruct)
% sensorStruct has fields like Load_0, Load_50, Load_75, Load_100
% Each is [numSegments x 32]. We vertcat them (ignoring missing loads).

    X = [];
    if isempty(sensorStruct) || ~isstruct(sensorStruct), return; end

    loads = fieldnames(sensorStruct);
    for i = 1:numel(loads)
        blk = sensorStruct.(loads{i});
        if ~isempty(blk)
            X = [X; blk];
        end
    end
end
