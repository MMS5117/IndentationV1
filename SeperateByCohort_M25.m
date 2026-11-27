clc
clear variables
close all

%% Age Category Folders
Post = {'MSA02','MSA06','MSA08','MSA10','MSA11','MSA15','MSA16'};
Pre = {'MSA01','MSA03','MSA04','MSA07'};
Young = {'MSA05','MSA09','MSA12','MSA13','MSA14','MSA17','MSA18'};

TableV = table;
TableD = table;
TableVY = table;
TableDY = table;
TableVPre = table;
TableDPre = table;
TableVPost = table;
TableDPost = table;

%% Folder
% Specify the folder path
% basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\32fit\';
basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\W0.25\';
% CHOOSE THE EXPORT YOU WANT

basefolderPathV = strcat(basefolderPathOG, 'Volar\');
basefolderPathD = strcat(basefolderPathOG, 'Dorsal\');
basefolderPathAges = strcat(basefolderPathOG, 'Ages\');

BFPath = {basefolderPathV,basefolderPathD};

for i = 1:length(BFPath)
    % Get a list of all subfolder
    subfolderList = dir(BFPath{i});
    % Get only the folder names into a cell array.
    % subFolderNames = {subfolderList(4:end-1).name}; % Start at 4 to skip . and .. and Total and old folder
    subFolderNames = {subfolderList(4:end).name}; % Start at 4 to skip . and .. and Total and old/other folder
    % Initialize arrays to store calculated values
    numFolders = length(subFolderNames);

    for subfolder = 1:numFolders
        test_name = string(subFolderNames(subfolder));
        folderPath2 = fullfile(BFPath{i}, test_name);
        T = readtable(folderPath2, 'VariableNamingRule','preserve');

        if contains(test_name,'V')
            TableV = T;
        elseif contains(test_name,'D')
            TableD = T;
        end

        if contains(test_name, Young)
            TableDY = [TableDY; TableD];
            TableVY = [TableVY; TableV];
        elseif contains (test_name, Pre)
            TableDPre = [TableDPre; TableD];
            TableVPre = [TableVPre; TableV];
        elseif contains (test_name, Post)
            TableDPost = [TableDPost; TableD];
            TableVPost = [TableVPost; TableV];
        end

        TableV = [];
        TableD = [];

    end
end


%% Export E
% Output Young Volar and Dorsal Files
outputFileNameVY = strcat(basefolderPathAges,'32Fit_VY.csv');
writetable(TableVY, outputFileNameVY,'WriteRowNames',true)
outputFileNameDY = strcat(basefolderPathAges,'32Fit_DY.csv');
writetable(TableDY, outputFileNameDY,'WriteRowNames',true)

% Output Pre Volar and Dorsal Files
outputFileNameVPre = strcat(basefolderPathAges,'32Fit_VPre.csv');
writetable(TableVPre, outputFileNameVPre,'WriteRowNames',true)
outputFileNameDPre = strcat(basefolderPathAges,'32Fit_DPre.csv'); 
writetable(TableDPre, outputFileNameDPre,'WriteRowNames',true)

% Output Post Volar and Dorsal Files
outputFileNameVPost = strcat(basefolderPathAges,'32Fit_VPost.csv');
writetable(TableVPost, outputFileNameVPost,'WriteRowNames',true)
outputFileNameDPost = strcat(basefolderPathAges,'32Fit_DPost.csv');
writetable(TableDPost, outputFileNameDPost,'WriteRowNames',true)

%% Export W
% Output Young Volar and Dorsal Files
outputFileNameVY = strcat(basefolderPathAges,'W025_VY.csv');
writetable(TableVY, outputFileNameVY,'WriteRowNames',true)
outputFileNameDY = strcat(basefolderPathAges,'W025_DY.csv');
writetable(TableDY, outputFileNameDY,'WriteRowNames',true)

% Output Pre Volar and Dorsal Files
outputFileNameVPre = strcat(basefolderPathAges,'W025_VPre.csv');
writetable(TableVPre, outputFileNameVPre,'WriteRowNames',true)
outputFileNameDPre = strcat(basefolderPathAges,'W025_DPre.csv'); 
writetable(TableDPre, outputFileNameDPre,'WriteRowNames',true)

% Output Post Volar and Dorsal Files
outputFileNameVPost = strcat(basefolderPathAges,'W025_VPost.csv');
writetable(TableVPost, outputFileNameVPost,'WriteRowNames',true)
outputFileNameDPost = strcat(basefolderPathAges,'W025_DPost.csv');
writetable(TableDPost, outputFileNameDPost,'WriteRowNames',true)