clc
clear variables
close all

%% Important Variables
varOfInterest = {'Name','W loading (Nmm)','W unloading (Nmm)','W (Nmm)','W Norm'};

%% Folder Paths
% Specify the folder path
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\';
basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\W0.25\';

% Create Folder
CreateFolderName = {'Ages','Volar','Dorsal','Per Part.'};

% Check if the folder exists
for crn = 1:length(CreateFolderName)
    folderPathH = fullfile(basefolderPathOG, CreateFolderName{crn});
    if ~isfolder(folderPathH)
        % Create the folder if it doesn't exist
        mkdir(folderPathH);
    end
end

basefolderPathV = strcat(basefolderPathOG, 'Volar\');
basefolderPathD = strcat(basefolderPathOG, 'Dorsal\');
basefolderPathAges = strcat(basefolderPathOG, 'Ages\');
basefolderPathPPart = strcat(basefolderPathOG, 'Per Part.\');

% IF YOU WANT INDIVIDAUL XY CROPPED DATA
% basefolderPathVD = strcat(basefolderPathOG, 'VD\');

%% Begin
% Get a list of all files in Ages Folder
subFileList = dir(basefolderPathAges);
% Get only the folder names into a cell array.
subFileNames = {subFileList(3:end).name}; % Start at 3 to skip . and ..
numFiles = length(subFileNames);

%% Start For Loop through SubFolders
for subfile = 1:numFiles
    file_name = string(subFileNames(subfile));
    filePath = fullfile(basefolderPathAges, file_name);

    T1 = readtable(filePath,"ReadRowNames",true);
    T2 = T1(:,end);
    RN = T1.Properties.RowNames;

    % Extract the first 6 characters of each string in the first column
    FirstSixChars = cellfun(@(x) x(1:5), RN, 'UniformOutput', false);

    FirstSixChars = cell2table(FirstSixChars);
    A1 = readtable(filePath);
    A2 = A1(:,end);
    T3 = [FirstSixChars, A2];
    [G, uniqueX] = findgroups(T3.FirstSixChars);
    W_grouped = splitapply(@(x){x}, T3.WNorm, G);

    % Create new table with combined rows
    T_grouped = table(uniqueX, W_grouped, ...
        'VariableNames', {'Part.','WNorm'});
    
    
    % Output New File
    outputFileName = strcat(basefolderPathPPart,file_name); % CSV without row names
    writetable(T_grouped, outputFileName,'WriteRowNames',true)

    % Clear all
    T1 = [];
    
end

