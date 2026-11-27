clc
clear variables
close all

%% Important Variables
v = 0.48; % Poisson's ratio of skin
vv = 0.29; % Poisson's ratio of indenter
R = 2.5; % Indenter radius (mm)
Ei = 300*10^3; % Indenter Young's Modulus (MPa)

% Define the variable names as a cell array of strings
variableNames = {'Z', 'Fz'};
varOfInterest = {'Name','Fmax (N)','hmax (mm)','Max Absolute Error','R2lin','SSElin','K','E* (kPa)','E (kPa)'};

%% Age Category Folders
Post = {'MSA02','MSA06','MSA08','MSA10','MSA11','MSA15','MSA16'};
Pre = {'MSA01','MSA03','MSA04','MSA07'};
Young = {'MSA05','MSA09','MSA13','MSA14','MSA17','MSA18'};

%% Image Selection
% Specify the folder path
basefolderPath = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Indenter\';
basefolderPathOG = 'C:\Users\mms5117\OneDrive - Imperial College London\PhD\Manchester\UoM Study\Manual Summary\32fit\';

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
% subFolderNames = {'MSA01','MSA02','MSA03','MSA04','MSA05','MSA06'};
subFolderNames = {subfolderList(3:end).name}; % Start at 3 to skip . and ..
% Initialize arrays to store calculated values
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
    folderPath2 = fullfile(basefolderPath, test_name,'\');
    
    % Path to the file containing crop points
    cropFileName = strcat(folderPath2,test_name,'CropPoints.txt');
    
    % Read the crop points only once and store them in a cell array
    cropData = read_crop_points(cropFileName);
    
    % Define folders
    folders = {'Volar', 'Dorsal'};
    
    fig = 1;
    figUp = 0;
    
    % Loop through each folder
    for folderIdx = 1:numel(folders)
        % Define path
        folderPath = fullfile(basefolderPath, test_name,folders{folderIdx});
        
        % Assign colour, figure number and table name based on folderIdx
        [colour] = ColourAssign(folders, folderIdx);
    
        % Get a list of all CSV files in the folder
        fileList = dir(fullfile(folderPath, '*.csv'));
        fileNames = {fileList.name};
        
        % Initialize arrays to store calculated values
        numFiles = length(fileNames);
        numCalcs = length(varOfInterest);
        CalcValues_load = cell(numFiles, numCalcs);
            
        for i = 1:numFiles
            % Read the file
            filePath = fullfile(folderPath, fileNames{i});
            [~, file_name, ~] = fileparts(fileNames{i}); % Extract the file name without csv
            CalcValues_load{i,1} = file_name;
        
            % Clean up data to be useable
            data_table_filtered = CleanUp2(filePath, variableNames);
            [Z_positiveNorm,Fz_positiveNorm] = PositiveNorm2(data_table_filtered);

            % Apply a moving average filter (window size 5) to the column
            maFz = smoothdata(Fz_positiveNorm, 'movmean', 15);
            maZ = smoothdata(Z_positiveNorm, 'movmean', 15);
            [Z_load,Fz_load,Z_unload,Fz_unload,Fmax,hmax] = UnloadCurve(maZ, maFz);
%             [CalcValues_load{i,2},CalcValues_energy{i,2}] = deal(Fmax);
%             [CalcValues_load{i,3},CalcValues_energy{i,3}] = deal(hmax);
        
            % Change the legend label for the first and 9th curves
            if i == 1
                legend_label = folders{folderIdx};
                handle_vis = 'on';
            else
                legend_label = ''; % Empty string to hide the legend label
                handle_vis = 'off';
            end
            
    %         % Plot the smoothed data
    %         figure(1);
    %         subplot(3,3,i)
    %         plot(maZ, maFz, '-', 'Color', colour, 'DisplayName', legend_label, 'HandleVisibility', handle_vis);
    %         hold on
    %         set(gca,'FontSize', captionFontSize);
    %         xlabel('Vertical Displacement (mm)', 'FontSize', captionFontSize, 'FontWeight','bold');
    %         ylabel('Vertical Force (N)', 'FontSize', captionFontSize, 'FontWeight','bold');
    
            for curvetype = 1:2 % Load & Unload
                if curvetype == 1
                    ZZ = Z_load;
                    FFz = Fz_load;
                    fig = 2 + figUp;
                    C = strcat('Load (',folders{folderIdx},')');
                    CC = 'Load';
    
                    % Now pass the cropData to the apply_crop function
                    [ZZ_crop, FFz_crop] = apply_crop(file_name, cropData, ZZ, FFz);
                    
                    %%%%%%%%%%%%%
                    % ZERO F & Z
                    [Z_positiveZeroed,Fz_positiveZeroed,Zmax,Fzmax] = ZeroData(ZZ_crop, FFz_crop);
%                     plot(Z_positiveZeroed,Fz_positiveZeroed, '-', 'Color', colour, 'DisplayName', legend_label, 'HandleVisibility', handle_vis);
                    
                    % EXCLUDE START & END OF CURVE using %s
                    Z_interval = Zmax/100;
                    startZval = Z_interval*20;
                    endZval = Z_interval*80;
                    Zindex = (endZval > Z_positiveZeroed) & (Z_positiveZeroed > startZval);

                    % Extract values using logical indexing
                    Z_positiveZeroed2 = Z_positiveZeroed(Zindex);
                    Fz_positiveZeroed2 = Fz_positiveZeroed(Zindex);
                    %%%%%%%%%%%%%

                    % Add to CalcValues
                    CalcValues_load{i,2} = Fzmax;
                    CalcValues_load{i,3} = Zmax;

                    % Want to plot a F vs Z^(3/2) graph
                    Z32 = Z_positiveZeroed2.^(3/2);

                    % Create a Linear Fit
                    [fitresultlin, goflin,coefficientValueslin,max_diff] = createFitLin2(Z32, Fz_positiveZeroed2);
                    CalcValues_load{i,4} = max_diff;
                    CalcValues_load{i,5} = goflin.rsquare;
                    CalcValues_load{i,6} = goflin.sse;
    
                    K = coefficientValueslin(1);
                    CalcValues_load{i,7} = K;
                    
                    % Calculate E* and E
                    [Estar] = FindEstar2(K,R);
                    [E] = CalcE2(Estar,v,vv,Ei);
                    CalcValues_load{i,8} = Estar*10^3; % Change to kPa
                    CalcValues_load{i,9} = E*10^3;
    
                    % Calculate new line
                    FFznew = K*Z32 + coefficientValueslin(2);
                    
%                     % Plot back onto original graph
%                     figure(fig+2)
%                     subplot(3,3,i)
%                     plot(Z_positiveZeroed2, Fz_positiveZeroed2, '-', 'Color', colour, 'DisplayName', legend_label, 'HandleVisibility', handle_vis);
%                     hold on
%                     plot(Z_positiveZeroed2, FFznew, 'k-');
%                     set(gca,'FontSize', captionFontSize);
%                     xlabel('Vertical Displacement ^{(3/2)} (mm)', 'FontSize', captionFontSize, 'FontWeight','bold');
%                     ylabel('Vertical Force (N)', 'FontSize', captionFontSize, 'FontWeight','bold');
%                    
                else
  
                end
            end
        end
                % Update Fig so that it now plots the next body site (e.g. V or D)
            figUp = 5; 
    
        % Export data as either Volar or Dorsal
        if contains(folders{folderIdx}, 'Volar')
            CalcValuesV = CalcValues_load;
        elseif contains(folders{folderIdx}, 'Dorsal')    
            CalcValuesD = CalcValues_load;
        end
    
    end
    
    % Output Volar File
    TableV = array2table(CalcValuesV, 'VariableNames', varOfInterest);
    outputFileNameV = strcat(basefolderPathV,test_name,'_32Fit_V.csv'); % CSV without row names
    writetable(TableV, outputFileNameV,'WriteRowNames',true)

    % Output Dorsal File
    TableD = array2table(CalcValuesD, 'VariableNames', varOfInterest);
    outputFileNameD = strcat(basefolderPathD,test_name,'_32Fit_D.csv'); % CSV without row names
    writetable(TableD, outputFileNameD,'WriteRowNames',true)

    % Add to Summary V/D table
    TV = [TV;TableV];
    TD = [TD;TableD];

%     % Create a VD table
%     TableVD = [TableV;TableD];
% 
%     % Output VD File
%     outputFileNameVD = strcat(basefolderPathVD,currentFilename,'32Fit_VD.csv'); % CSV without row names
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
outputFileNameVY = strcat(basefolderPathAges,'M25_32Fit_VY.csv');
writetable(TableVY, outputFileNameVY,'WriteRowNames',true)
outputFileNameDY = strcat(basefolderPathAges,'M25_32Fit_DY.csv');
writetable(TableDY, outputFileNameDY,'WriteRowNames',true)

% Output Pre Volar and Dorsal Files
outputFileNameVPre = strcat(basefolderPathAges,'M25_32Fit_VPre.csv');
writetable(TableVPre, outputFileNameVPre,'WriteRowNames',true)
outputFileNameDPre = strcat(basefolderPathAges,'M25_32Fit_DPre.csv'); 
writetable(TableDPre, outputFileNameDPre,'WriteRowNames',true)

% Output Post Volar and Dorsal Files
outputFileNameVPost = strcat(basefolderPathAges,'M25_32Fit_VPost.csv');
writetable(TableVPost, outputFileNameVPost,'WriteRowNames',true)
outputFileNameDPost = strcat(basefolderPathAges,'M25_32Fit_DPost.csv');
writetable(TableDPost, outputFileNameDPost,'WriteRowNames',true)

%% Export V & D Files for Everyone (blind)
% Output Volar and Dorsal Files
outputFileNameTV = strcat(basefolderPathV,'M25_32Fit_TotalV.csv');
writetable(TV, outputFileNameTV,'WriteRowNames',true)
outputFileNameTD = strcat(basefolderPathD,'M25_32Fit_TotalD.csv');
writetable(TD, outputFileNameTD,'WriteRowNames',true)

%% Export VD Files for Cohorts
% % Output Young Volar and Dorsal Files
% outputFileNameVY = strcat(basefolderPathAges,'32Fit_VY.csv');
% writetable(TableVY, outputFileNameVY,'WriteRowNames',true)
% outputFileNameDY = strcat(basefolderPathAges,'32Fit_DY.csv');
% writetable(TableDY, outputFileNameDY,'WriteRowNames',true)
% 
% % Output Pre Volar and Dorsal Files
% outputFileNameVPre = strcat(basefolderPathAges,'32Fit_VPre.csv');
% writetable(TableVPre, outputFileNameVPre,'WriteRowNames',true)
% outputFileNameDPre = strcat(basefolderPathAges,'32Fit_DPre.csv'); 
% writetable(TableDPre, outputFileNameDPre,'WriteRowNames',true)
% 
% % Output Post Volar and Dorsal Files
% outputFileNameVPost = strcat(basefolderPathAges,'32Fit_VPost.csv');
% writetable(TableVPost, outputFileNameVPost,'WriteRowNames',true)
% outputFileNameDPost = strcat(basefolderPathAges,'32Fit_DPost.csv');
% writetable(TableDPost, outputFileNameDPost,'WriteRowNames',true)