function s10_RanFor_FeatImp_EF_cur2()
% RandomForest_FeatureImportance_cur2
% Computes RF feature importance using only sensor `cur2`
% (all loads stacked) from the Features/*.mat files.

    % ---- Load saved feature sets (structs) ----
    H = load(fullfile('Features', 'All_Healthy_Features.mat')); % -> features_Healthy_all, feature_labels
    F = load(fullfile('Features', 'All_Eccentric_Fault_Features.mat'));  % -> features_Faulty_all, feature_labels

    % ---- Check sensor availability ----
    if ~isfield(H.All_Healthy_Features, 'cur2') || ~isfield(F.All_Eccentric_Fault_Features, 'cur2')
        error('cur2 not found in one of the MAT files. Run extraction for cur2 first.');
    end

    % ---- Gather all loads for cur2 and stack (rows = segments) ----
    Xh = stackLoads(H.All_Healthy_Features.cur2);         % [Nh x 32]
    Xf = stackLoads(F.All_Eccentric_Fault_Features.cur2); % [Nf x 32]

    % ---- Combine data and build labels ----
    X = [Xh; Xf];                                  % [N x 32]
    Y = [repmat("Healthy", size(Xh,1), 1); ...
         repmat("Eccentric_Fault", size(Xf,1), 1)];% [N x 1]

    % ---- Use feature labels from file and append sensor tag ----
    if isfield(H, 'feature_labels')
        base_labels = H.feature_labels;            % 1x32 cell
    elseif isfield(F, 'feature_labels')
        base_labels = F.feature_labels;
    else
        base_labels = strcat("F", string(1:size(X,2)));
    end
    plot_labels = strcat(string(base_labels), " (cur2)");

    % ---- Train Random Forest with OOB permuted importance ----
    Mdl = TreeBagger(100, X, Y, ...
                     'Method', 'classification', ...
                     'OOBPredictorImportance', 'on', ...
                     'Prior', 'empirical');

    % ---- Get and plot top-N important features ----
    importance = Mdl.OOBPermutedPredictorDeltaError(:);
    [sortedImp, idx] = sort(importance, 'descend');
    topN = min(50, numel(sortedImp));

    % ---- Create output folder for figures (Eccentric_Fault) ----
    outRoot = fullfile(pwd, 'Outputs', 'FeatureImportance');
    if ~exist(outRoot, 'dir'), mkdir(outRoot); end
    outDir  = fullfile(outRoot, 'Eccentric_Fault');
    if ~exist(outDir, 'dir'), mkdir(outDir); end

    % ---- Plot + save (plot on the same handle you save) ----
    f = figure('Visible','on');
    bar(sortedImp(1:topN));
    xticks(1:topN);
    xticklabels(plot_labels(idx(1:topN)));
    xtickangle(45);
    ylabel('Relative Importance');
    xlabel('Feature');
    title('Eccentric Fault Random Forest Feature Importance — cur2 (all loads)');
    grid on;

    % Save both .fig and .png
    figPath = fullfile(outDir, 'RF_FeatureImportance_Eccentric_Fault_cur2.fig');
    pngPath = fullfile(outDir, 'RF_FeatureImportance_Eccentric_Fault_cur2.png');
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
