clc
clear variables
close all

%% Important Variables
m = 4; % Degree of polynomial

% Define the variable names as a cell array of strings
variableNames = {'Z', 'Fz'};
varOfInterest = {'Name','W loading (Nmm)','W unloading (Nmm)','W (Nmm)','W Norm'};

%% Age Category Folders
Post = {'MSA02','MSA06','MSA08','MSA10','MSA11','MSA15','MSA16'};
Pre = {'MSA01','MSA03','MSA04','MSA07'};
Young = {'MSA05','MSA09','MSA13','MSA14','MSA17','MSA18'};

%% Image Selection
% Specify the folder path
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Indenter\';
basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\W\';

% Create Folder
CreateFolderName = {'Ages','Volar','Dorsal'};
% CreateFolderName = {'Ages','Volar','Dorsal','VD'};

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

% IF YOU WANT INDIVIDAUL XY CROPPED DATA
% basefolderPathVD = strcat(basefolderPathOG, 'VD\');

%%
% Get a list of all subfolder
subfolderList = dir(basefolderPath);
% Get only the folder names into a cell array.
subFolderNames = {subfolderList(3:end).name}; % Start at 3 to skip . and ..
numFolders = length(subFolderNames);

TV = table;
TD = table;
TableVY = table;
TableDY = table;
TableVPre = table;
TableDPre = table;
TableVPost = table;
TableDPost = table;

%% Start For Loop through SubFolders
for subfolder = 1:numFolders
    test_name = string(subFolderNames(subfolder));
    % test_name = '18';
    folderPath2 = fullfile(basefolderPath, test_name, '\');
    
    % Path to the file containing crop points
    WcropFileName = strcat(folderPath2,test_name,'WCropPoints.txt');
    
    % Read the crop points only once and store them in a cell array
    WcropData = read_crop_points(WcropFileName);
    
    % Define folders
    folders = {'Volar', 'Dorsal'};
    
    % Loop through each folder
    for folderIdx = 1:numel(folders)
        % Define path
        folderPath = fullfile(basefolderPath, test_name, folders{folderIdx});
        
%         % Assign colour, figure number and table name based on folderIdx
%         [colour, fig] = ColourAssign3(folders, folderIdx, hFig2, hFig3);
    
        % Get a list of all CSV files in the folder
        fileList = dir(fullfile(folderPath, '*.csv'));
        fileNames = {fileList.name};
        
        % Initialize arrays to store calculated values
        numFiles = length(fileNames);
        numCalcs = length(varOfInterest);
        CalcValues = cell(numFiles, numCalcs);
               
        for i = 1:numFiles
            % Read the file
            filePath = fullfile(folderPath, fileNames{i});
            [~, file_name, ~] = fileparts(fileNames{i}); % Extract the file name without csv
            CalcValues{i,1} = file_name;
           
            % Clean up data to be useable
            data_table_filtered = CleanUp2(filePath, variableNames);
            [Z_positiveNorm,Fz_positiveNorm] = PositiveNorm2(data_table_filtered);
        
            % Apply a moving average filter (window size X) to the column
            maFz = smoothdata(Fz_positiveNorm, 'movmean', 15);
            maZ = smoothdata(Z_positiveNorm, 'movmean', 15);
    
            % Change the legend label for the first curve
            if i == 1
                legend_label = folders{folderIdx};
                handle_vis = 'on';
            else
                legend_label = ''; % Empty string to hide the legend label
                handle_vis = 'off';
            end
    
             [ZZ_crop, FFz_crop] = apply_crop(file_name, WcropData, maZ, maFz);

            %%%%%%%%%%%%%
            % ZERO F & Z
            [Z_positiveZeroed,Fz_positiveZeroed,Zmax,Fzmax] = ZeroData(ZZ_crop, FFz_crop);
%             plot(Z_positiveZeroed,Fz_positiveZeroed, '-');

%             % EXCLUDE START & END OF CURVE using %s
%             Z_interval = Zmax/100;
%             startZval = Z_interval*20;
%             endZval = Z_interval*80;
%             Zindex = (endZval > Z_positiveZeroed) & (Z_positiveZeroed > startZval);
% 
%             % Extract values using logical indexing
%             Z_positiveZeroed2 = Z_positiveZeroed(Zindex);
%             Fz_positiveZeroed2 = Fz_positiveZeroed(Zindex);
% 
%             plot(Z_positiveZeroed2,Fz_positiveZeroed2, '-');
            %%%%%%%%%%%%%

            % Want to limit the graph at the x-axis to remove adhesion


            [Z_load,Fz_load,Z_unload,Fz_unload,Fmax,hmax] = UnloadCurve2(Z_positiveZeroed, Fz_positiveZeroed);

%             figure
%             plot(Z_load,Fz_load)
%             hold on
%             plot(Z_unload,Fz_unload)

            coefficients = polyfit(Z_load, Fz_load, m); % calculate coefficients
            [x_curveL,y_curveL, ~, ~] = FitPol2(Z_load, m, coefficients, hmax);
            
            coefficientsUL = polyfit(Z_unload, Fz_unload, m); % calculate coefficients
            [x_curveUL,y_curveUL, ~, ~] = FitPol2(Z_unload, m, coefficientsUL, hmax);

            % LIMIT UNLOADING AREA TO ABOVE X-AXIS
            % Create a logical index for positive values
            positive_indicesL = y_curveL > 0;
            positive_indicesUL = y_curveUL > 0;
            
            % Extract the positive values using logical indexing
            y_curveLpos = y_curveL(positive_indicesL);
            x_curveLpos = x_curveL(positive_indicesL);
            y_curveULpos = y_curveUL(positive_indicesUL);
            x_curveULpos = x_curveUL(positive_indicesUL);
    
            % Area under Curve using polyfit x and y
            WL = trapz(x_curveLpos, y_curveLpos);
%             WUL = trapz(x_curveUL, y_curveUL);
            WUL = trapz(x_curveULpos, y_curveULpos);
            W = WL - WUL;
            Wnorm = W/(Fmax * hmax); % Normalise
            CalcValues{i,2} = WL;
            CalcValues{i,3} = WUL;
            CalcValues{i,4} = W;
            CalcValues{i,5} = Wnorm;

%             figure
%             subplot(1,2,1)
%             plot(ZZ_crop, FFz_crop)
%             subplot(1,2,2)
%             hold on
%             plot(x_curveLpos, y_curveLpos)
%             area(x_curveLpos, y_curveLpos)
%             hold on
%             plot(x_curveULpos,y_curveULpos)
%             area(x_curveULpos,y_curveULpos)
%             title(file_name)
% %             legend('Cropped data','Loading fit','Loading area', 'Unloading fit','Unloading area')
        
            
        end  
    
        % Export data as either Volar or Dorsal
        if contains(folders{folderIdx}, 'Volar')
            CalcValuesV = CalcValues;
        elseif contains(folders{folderIdx}, 'Dorsal')    
            CalcValuesD = CalcValues;
        end

        close all
    
    end
    
    % Output Volar File
    TableV = array2table(CalcValuesV, 'VariableNames', varOfInterest);
    outputFileNameV = strcat(basefolderPathV,test_name,'W_V.csv'); % CSV without row names
    writetable(TableV, outputFileNameV,'WriteRowNames',true)

    % Output Dorsal File
    TableD = array2table(CalcValuesD, 'VariableNames', varOfInterest);
    outputFileNameD = strcat(basefolderPathD,test_name,'W_D.csv'); % CSV without row names
    writetable(TableD, outputFileNameD,'WriteRowNames',true)

    % Add to Summary V/D table
    TV = [TV;TableV];
    TD = [TD;TableD];

%     % Create a VD table
%     TableVD = [TableV;TableD];
% 
%     % Output VD File
%     outputFileNameVD = strcat(basefolderPathVD,currentFilename,'W_VD.csv'); % CSV without row names
%     writetable(TableVD, outputFileNameVD,'WriteRowNames',true)

    % Now split in terms of age 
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

    % Clear for next participant
    TableD = [];
    TableV = [];
    close all

end

%% Export VD Files for Cohorts
% Output Young Volar and Dorsal Files
outputFileNameVY = strcat(basefolderPathAges,'M25W_VY.csv');
writetable(TableVY, outputFileNameVY,'WriteRowNames',true)
outputFileNameDY = strcat(basefolderPathAges,'M25W_DY.csv');
writetable(TableDY, outputFileNameDY,'WriteRowNames',true)

% Output Pre Volar and Dorsal Files
outputFileNameVPre = strcat(basefolderPathAges,'M25W_VPre.csv');
writetable(TableVPre, outputFileNameVPre,'WriteRowNames',true)
outputFileNameDPre = strcat(basefolderPathAges,'M25W_DPre.csv');
writetable(TableDPre, outputFileNameDPre,'WriteRowNames',true)

% Output Post Volar and Dorsal Files
outputFileNameVPost = strcat(basefolderPathAges,'M25W_VPost.csv');
writetable(TableVPost, outputFileNameVPost,'WriteRowNames',true)
outputFileNameDPost = strcat(basefolderPathAges,'M25W_DPost.csv');
writetable(TableDPost, outputFileNameDPost,'WriteRowNames',true)

%% Export V & D Files for Everyone (blind)
% Output Volar and Dorsal Files
outputFileNameTV = strcat(basefolderPathV,'M25W_TotalV.csv');
writetable(TV, outputFileNameTV,'WriteRowNames',true)
outputFileNameTD = strcat(basefolderPathD,'M25W_TotalD.csv');
writetable(TD, outputFileNameTD,'WriteRowNames',true)