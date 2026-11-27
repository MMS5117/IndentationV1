clc
clear variables
close all

%% Important Variables

% Define the variable names as a cell array of strings
variableNames = {'Z', 'Fz'};
varOfInterest = {'Name','Zcut','Fzcut'};

%%
% Specify the folder path
test_name = 'CallibratingOld';
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Indenter';

% Define folders
folders = {'Volar', 'Dorsal'};

% File to store crop points
% outputFile = strcat(basefolderPath,'\',test_name,'\',test_name,'CropPoints.txt');
outputFile = strcat(basefolderPath,'\',test_name,'\',test_name,'WCropPoints.txt');
fid = fopen(outputFile, 'w');

% Loop through each folder
for folderIdx = 1:numel(folders)
    % Define path
    folderPath = fullfile(basefolderPath, test_name, folders{folderIdx});

    % Get a list of all CSV files in the folder
    fileList = dir(fullfile(folderPath, '*.csv'));
    fileNames = {fileList.name};
    
    % Initialize arrays to store calculated values
    numFiles = length(fileNames);
        
    for i = 1:numFiles
        % Read the file
        filePath = fullfile(folderPath, fileNames{i});
        [~, file_name, ~] = fileparts(fileNames{i}); % Extract the file name without csv
    
        % Clean up data to be useable
        data_table_filtered = CleanUp2(filePath, variableNames);
        [Z_positiveNorm,Fz_positiveNorm] = PositiveNorm2(data_table_filtered);
    
        % Apply a moving average filter (window size 5) to the column
        maFz = smoothdata(Fz_positiveNorm, 'movmean', 15);
        maZ = smoothdata(Z_positiveNorm, 'movmean', 15);
        [Z_load,Fz_load,Z_unload,Fz_unload,~,~] = UnloadCurve2(maZ, maFz);
        
        % % CHECK DATA
        % figure
        % plot(Z_load,Fz_load,'b')
        % hold on
        % plot(Z_unload,Fz_unload, 'r')

        % CROP GRAPHS
        [Z_cutindex,Fz_cutindex,cropStart] = CropGraphs4(Z_positiveNorm,Fz_positiveNorm,Z_load,Fz_load,Z_unload,Fz_unload, file_name);
        
        % Write to the text file
        fprintf(fid, '%s %f\n', fileNames{i}, cropStart);
        
    end

end

fclose(fid);
disp(['Crop points saved to ', outputFile]);
