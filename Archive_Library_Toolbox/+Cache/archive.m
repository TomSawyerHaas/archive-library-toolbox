function archive(var, basePath)

    if nargin < 2 || isempty(basePath)
        basePath = 'C:\';
    end

    if ~(ischar(basePath) || isstring(basePath))
        error('Base path must be a valid directory path.');
    end

    basePath = char(basePath);

    if ~exist(basePath,'dir')
        error('Base path does not exist: %s', basePath);
    end

    folder = fullfile(basePath, 'Archived_Matlab_Variables');
    zipFile = fullfile(folder, 'Archived_Matlab_Variables.zip');

    if ~exist(folder,'dir')
        mkdir(folder);
    end

    if exist(zipFile,'file')
        unzip(zipFile, folder);
        delete(zipFile);
    end

    varName = inputname(1);
    if isempty(varName)
        error('Call archive with a named variable.');
    end

    filename = fullfile(folder, [varName '.mat']);

    S.(varName) = var;
    save(filename, '-struct', 'S', '-v7');

    zip(zipFile, folder);

    evalin('caller', ['clear ', varName]);

end