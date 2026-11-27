clc
clear variables
close all

test_name = 'CallibratingOld';
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Indenter\';

directory = fullfile(basefolderPath, test_name);

%% Create Folders
% Create a Volar, Dorsal and Temp folders
directoryV = CreateFolders(directory,'Volar');
directoryD = CreateFolders(directory,'Dorsal');
directoryT = CreateFolders(directory,'TempFiles');

%%
% Get a list of all .tmp files in the input folder
tmpFiles = dir(fullfile(directory, '*.txt'));

% Loop through each .tmp file
for k = 1:length(tmpFiles)
    inputFilePath = fullfile(directory, tmpFiles(k).name);
    [~, name, ~] = fileparts(tmpFiles(k).name); % Get the file name without extension

    if contains(name,'v')
        outputFilePath = fullfile(directoryV, [name, '.csv']);
    else
        outputFilePath = fullfile(directoryD, [name, '.csv']);
    end

    try
        % Open the input file for reading
        fid = fopen(inputFilePath, 'r');
        if fid == -1
            error('Could not open input file %s.', inputFilePath);
        end

        % Read the header (first line) and discard it
        fgetl(fid);
        
        % Read the data from the file
        % data = textscan(fid, '%f %f', 'Delimiter', '\t', 'MultipleDelimsAsOne', true);
        data = textscan(fid, '%f %f', 'Delimiter', ',', 'MultipleDelimsAsOne', true);
        fclose(fid);

        % Combine the data into a table
        T = table(data{1}, data{2}, 'VariableNames', {'Displacement', 'Force'});

        % Write the table to a CSV file
        writetable(T, outputFilePath);

        fprintf('Converted ''%s'' to ''%s'' successfully.\n', inputFilePath, outputFilePath);
    catch ME
        if exist('fid', 'var') && fid ~= -1
            fclose(fid);
        end
        fprintf('An error occurred with file %s: %s\n', inputFilePath, ME.message);
    end

end
