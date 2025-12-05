%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Folderpaths %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%{
folder_path_1 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Healthy\DOL";

folder_path_2 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Bearing defect\DOL";

folder_path_3 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Eccentric rotor\DOL";

folder_path_4 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Healthy\VFD";

folder_path_5 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Bearing defect\VFD";

folder_path_6 = "C:\Users\mdtan\OneDrive - Aalto University\Nuha Nurjahan's" + ...
    " files - Thesis\Dataset\1. Common Sensor, Steady State\Eccentric rotor\VFD";
%}
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Folderpaths %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

folder_path_1 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS' ...
    '\Thesis\Dataset\1. Common Sensor, Steady State\Healthy\DOL\'];

folder_path_2 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS' ...
    '\Thesis\Dataset\1. Common Sensor, Steady State\Bearing defect\DOL\'];

folder_path_3 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS\' ...
    'Thesis\Dataset\1. Common Sensor, Steady State\Eccentric rotor\DOL'];

folder_path_4 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS' ...
    '\Thesis\Dataset\1. Common Sensor, Steady State\Healthy\VFD\'];

folder_path_5 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS' ...
    '\Thesis\Dataset\1. Common Sensor, Steady State\Bearing defect\VFD\'];

folder_path_6 = ['C:\Users\namin\OneDrive - Aalto University\Desktop\MASTERS\' ...
    'Thesis\Dataset\1. Common Sensor, Steady State\Eccentric rotor\VFD'];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% HEALTHY DOL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_1, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Healthy_DOL\d+hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    load_number = tokens{1}{1};
    signal = tokens{1}{2};
    load_level = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_1, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.Healthy.DOL.(load_level).(signal_field) = data;
    else
        CommonSensorStdState.Healthy.DOL.(load_level).(signal_field) = temp;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%% BEARING FAULT DOL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_2, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Bearing06_DOL\d+hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    load_number = tokens{1}{1};
    signal = tokens{1}{2};
    load_level = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_2, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.BearingFault.DOL.(load_level).(signal_field) = data;
    else
        CommonSensorStdState.BearingFault.DOL.(load_level).(signal_field) = temp;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Eccentric FAULT DOL %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_3, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Ecc_DOL\d+hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    load_number = tokens{1}{1};
    signal = tokens{1}{2};
    load_level = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_3, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.EccentricFault.DOL.(load_level).(signal_field) = data;
    else
        CommonSensorStdState.EccentricFault.DOL.(load_level).(signal_field) = temp;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% HEALTHY VFD %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_4, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Healthy_VFD(\d+)hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    freq_hz = tokens{1}{1};
    load_number = tokens{1}{2};
    signal = tokens{1}{3};
    
    freq_field = ['F' freq_hz 'hz'];
    load_field = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_4, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.Healthy.VFD.(freq_field).(load_field).(signal_field) = data;
    else
        CommonSensorStdState.Healthy.VFD.(freq_field).(load_field).(signal_field) = temp;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%% BEARING FAULT VFD %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_5, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Bearing06_VFD(\d+)hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    freq_hz = tokens{1}{1};
    load_number = tokens{1}{2};
    signal = tokens{1}{3};
    
    freq_field = ['F' freq_hz 'hz'];
    load_field = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_5, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.BearingFault.VFD.(freq_field).(load_field).(signal_field) = data;
    else
        CommonSensorStdState.BearingFault.VFD.(freq_field).(load_field).(signal_field) = temp;
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Eccentric FAULT VFD %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

files = dir(fullfile(folder_path_6, '*.mat'));

for i = 1:length(files)
    filename = files(i).name;
    tokens = regexp(filename, 'Ecc_VFD(\d+)hz_(\d+)_(\w+)\.mat', 'tokens');
    
    if isempty(tokens)
        warning('Skipping file: %s', filename);
        continue;
    end

    freq_hz = tokens{1}{1};
    load_number = tokens{1}{2};
    signal = tokens{1}{3};
    
    freq_field = ['F' freq_hz 'hz'];
    load_field = ['Load_' load_number];
    signal_field = matlab.lang.makeValidName(signal);
    
    temp = load(fullfile(folder_path_6, filename));
    fieldNames = fieldnames(temp);
    
    if length(fieldNames) == 1
        data = temp.(fieldNames{1});
        if any(strcmp(signal_field, {'vol1', 'vol2', 'vol3'}))
            data = data * 100;
        elseif any(strcmp(signal_field, {'cur1', 'cur2', 'cur3'}))
            data = data * 100;
        end
        CommonSensorStdState.EccentricFault.VFD.(freq_field).(load_field).(signal_field) = data;
    else
        CommonSensorStdState.EccentricFault.VFD.(freq_field).(load_field).(signal_field) = temp;
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% FINAL CLEANUP %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clearvars -except CommonSensorStdState
