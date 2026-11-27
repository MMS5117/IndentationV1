clc
clear variables
close all

%% Important Variables
varOfInterest = {'Name','Fmax (N)','hmax (mm)','Max Absolute Error','R2lin','SSElin','K','E* (kPa)','E (kPa)'};

%% Folder Paths
% Specify the folder path
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\';
basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\32fit\';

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
subFileNames = {subFileList(3:end-1).name}; % Start at 3 to skip . and .. and old folder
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
    E_grouped = splitapply(@(x){x}, T3.E_kPa_, G);

    % Create new table with combined rows
    T_grouped = table(uniqueX, E_grouped, ...
        'VariableNames', {'Part.','E (kPa)'});
    
    % Output New File
    outputFileName = strcat(basefolderPathPPart,file_name); % CSV without row names
    writetable(T_grouped, outputFileName,'WriteRowNames',true)

    % Clear all
    T1 = [];
    
end



%%
%     % Find unique groups
%     groups = unique(FirstFourChars);
%     
%     % Add these as a new column to the table
%     T2.FirstFourChars = FirstFourChars;
% 
%     % Group rows by the first 6 characters
%     [G, groupID] = findgroups(TGroups.FirstFourChars);
%     groupID2 = cell2table(groupID);
% 
%     %%% Add groupID to the Table %%%
%     TotalTable = [groupID, T3];
% 
%     for i = 1:numel(files)
%         % Check if the item is a file
%         if files(i).isdir == 0
%             % Get the current file name
%             currentFilename = files(i).name;
% %             placement1 = strcat(currentFilename(1:3),'_',currentFilename(end-5:end-4)); % extract location and take (e.g. v1)
% %             placement1 = strcat(test_name,'_', currentFilename(8:9));
%             filePath2 = fullfile(filePath,currentFilename);
% 
%             % Use readtable with 'VariableNames' option to load the data and set variable names
% %             data_table = readtable(filePath2, "VariableNamingRule","preserve");
%             T1 = readtable(filePath2,ReadRowNames=true);
%             
%             % Remove missing values (NA)
% %             T1b = standardizeMissing(T1, 0); % the 0 is the value to be replaced with NaN
%             T2 = rmmissing(T1);
%             T2b = T2;
%             T2b(13:15,:) = []; % Remove F2-F4
%             
%             % Transform
%             T2Tr = rows2vars(T2b,'VariableNamingRule','preserve');
% 
%             T2c = standardizeMissing(T2Tr, 0);
%             T2T = rmmissing(T2c);
% 
%             % Take first column of table which states Curve #
%             CurveNo = T2T.OriginalVariableNames;
% 
%             % Add Curve # to placement1 name
%             for cn = 1:height(CurveNo)
%                 curveno1 = CurveNo(cn,1);
%                 curveno2 = strrep(curveno1,'urve','');
% %                 curveno3 = strcat(placement1)
%                 placement1 = strcat(currentFilename(1:3),'_',curveno2,'_',currentFilename(end-5:end-4));
%                 CurveNo(cn,1) = placement1;
%             end
% 
% %             T3 = ;
%             T2T.OriginalVariableNames = CurveNo;
%             T3 = renamevars(T2T,'OriginalVariableNames','Take #');
% 
% %             % Make placement a cell of the same height as the table
% %             placement = cell(height(T2T),1);
% %             [placement{1:end,1}] = deal(placement1);
% %             
% %             % Add column to put 'placement' variable
% %             T3 = addvars(T2T, placement,'Before', 1);
% 
% %             % Determine table based on the current filename
% %             if contains(currentFilename, 'v')
% %                 TableV = [TableV; T3];
% %             elseif contains(currentFilename, 'd')
% %                 TableD = [TableD; T3];
% %             else
% %                 continue;
% %             end
%             
%             % Determine table based on the current filename
%             if contains(currentFilename, 'v') && contains(currentFilename, 'GO')
%                 TableVY_WC = [TableVY_WC; T3];
%             elseif contains(currentFilename, 'd') && contains(currentFilename, 'GO')
%                 TableDY_WC = [TableDY_WC; T3];
%             elseif contains(currentFilename, 'v') && contains(currentFilename, 'MS')
%                 TableVO_WC = [TableVO_WC; T3];
%             elseif contains(currentFilename, 'd') && contains(currentFilename, 'MS')
%                 TableDO_WC = [TableDO_WC; T3];
%             else
%                 continue;
%             end
% 
%         end
%     end
% 
%     TableV_GOMS1 = [TableVY_WC;TableVO_WC];
%     TableD_GOMS1 = [TableDY_WC;TableDO_WC];
% 
%     % Output GOMS Files
%     outputFileName = strcat(basefolderPathV,file_name,'_V_GOMS.csv'); % CSV without row names
%     writetable(TableV_GOMS1, outputFileName,'WriteRowNames',true)
%     outputFileNameD_GOMS1 = strcat(basefolderPathD,file_name,'_D_GOMS.csv'); % CSV without row names
%     writetable(TableD_GOMS1, outputFileNameD_GOMS1,'WriteRowNames',true)
% 
%     % Now split in terms of operator
%     TableVY_SAAB = [TableVY_SAAB; TableVY_WC];
%     TableDY_SAAB = [TableDY_SAAB; TableDY_WC];
%     TableVO_SAAB = [TableVO_SAAB; TableVO_WC];
%     TableDO_SAAB = [TableDO_SAAB; TableDO_WC];
% 
%     % Clear for next participant
%     TableD = [];
%     TableV = [];
%     TableVY_WC = [];
%     TableVO_WC = [];
%     TableV_GOMS1 = [];
%     TableDY_WC = [];
%     TableDO_WC = [];
%     TableD_GOMS1 = [];
% 
% %     % Output Volar File
% %     outputFileNameV = strcat(basefolderPathV,test_name,'V.csv'); % CSV without row names
% %     writetable(TableV, outputFileNameV_GO,'WriteRowNames',true)
% % 
% %     % Output Dorsal File
% %     outputFileNameD = strcat(basefolderPathD,test_name,'D.csv'); % CSV without row names
% %     writetable(TableD, outputFileNameD,'WriteRowNames',true)  
% %     
% %     % Create a VD table
% %     TableVD = [TableV;TableD];
% % 
% %     % Output VD File
% %     outputFileNameVD = strcat(basefolderPathVD,test_name,'VD.csv'); % CSV without row names
% %     writetable(TableVD, outputFileNameVD,'WriteRowNames',true)
% % 
% % %     % Now split in terms of age 
% % %     if contains(test_name, Young)
% % %         TableD_GO = [TableD_GO; TableD];
% % %         TableV_GO = [TableV_GO; TableV];
% % %     elseif contains (test_name, Old)
% % %         TableD_MS = [TableD_MS; TableD];
% % %         TableV_MS = [TableV_MS; TableV];
% % %     end
% % % 
% % %     % Now split in terms of age & ethnicity 
% % %     if contains(test_name, Young) && contains(test_name,Young_SAAB)
% % %         TableDY_SAAB = [TableDY_SAAB; TableD];
% % %         TableVY_SAAB = [TableVY_SAAB; TableV];
% % %     elseif contains(test_name, Young) && ~contains(test_name,Young_SAAB)
% % %         TableDY_WC = [TableDY_WC; TableD];
% % %         TableVY_WC = [TableVY_WC; TableV];
% % %     elseif contains (test_name, Old) && contains(test_name,Old_SAAB)
% % %         TableDO_SAAB = [TableDO_SAAB; TableD];
% % %         TableVO_SAAB = [TableVO_SAAB; TableV];
% % %     elseif contains (test_name, Old) && ~contains(test_name,Old_SAAB)
% % %         TableDO_WC = [TableDO_WC; TableD];
% % %         TableVO_WC = [TableVO_WC; TableV];
% % %     end
% % 
% %     TableD = [];
% %     TableV = [];
% end
% 
% 
% %% Export VD Files for Young and Old
% % Output Young Volar and Dorsal Files
% outputFileNameV_GO = strcat(basefolderPathAges,'V_GO.csv'); % CSV without row names
% writetable(TableVY_SAAB, outputFileNameV_GO,'WriteRowNames',true)
% outputFileNameD_GO = strcat(basefolderPathAges,'D_GO.csv'); % CSV without row names
% writetable(TableDY_SAAB, outputFileNameD_GO,'WriteRowNames',true)
% 
% % Output Old Volar and Dorsal Files
% outputFileNameV_MS = strcat(basefolderPathAges,'V_MS.csv'); % CSV without row names
% writetable(TableVO_SAAB, outputFileNameV_MS,'WriteRowNames',true)
% outputFileNameD_MS = strcat(basefolderPathAges,'D_MS.csv'); % CSV without row names
% writetable(TableDO_SAAB, outputFileNameD_MS,'WriteRowNames',true)
