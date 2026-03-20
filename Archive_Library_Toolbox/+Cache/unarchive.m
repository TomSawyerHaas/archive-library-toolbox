function unarchive(varName, basePath)

    % unarchive('pizza')
    % unarchive('pizza','D:\')
    %
    % Restores variable from:
    % <basePath>\Archived_Matlab_Variables.zip
    % Defaults to C:\

    if nargin < 2 || isempty(basePath)
        basePath = 'C:\';
    end

    if ~(ischar(varName) || isstring(varName))
        error('Variable name must be a string.');
    end

    varName = char(varName);
    basePath = char(basePath);

    if ~exist(basePath,'dir')
        error('Base path does not exist: %s', basePath);
    end

    folder = fullfile(basePath, 'Archived_Matlab_Variables');
    zipFile = fullfile(basePath, 'Archived_Matlab_Variables.zip');

    % If zip exists, extract it
    if exist(zipFile,'file')
        unzip(zipFile, basePath);
        delete(zipFile);   % delete old zip before rebuilding
    end

    if ~exist(folder,'dir')
        error('Archive folder not found.');
    end

    filename = fullfile(folder, [varName '.mat']);
    if ~exist(filename,'file')
        error('Archived file not found: %s', filename);
    end

    % Load variable
    S = load(filename);

    if isfield(S, varName)
        value = S.(varName);
    else
        f = fieldnames(S);
        if isscalar(f)
            value = S.(f{1});
        else
            error('File does not contain "%s".', varName);
        end
    end

    % Restore to caller workspace
    assignin('caller', varName, value);

    % Remove from archive
    delete(filename);

    % Re-zip only if files remain
    remainingFiles = dir(fullfile(folder, '*.mat'));
    if ~isempty(remainingFiles)
        zip(zipFile, folder);
    end

    % Clean up extracted folder
    if exist(folder,'dir')
        rmdir(folder,'s');
    end

end