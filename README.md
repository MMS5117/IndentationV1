# IndentationV1
Code to process in vivo indentation of human skin at Volar and Dorsal side of forearm.

No. File Name                    Notes
1   ConvertToCSV_M25             Changes .txt files to .csv
                                 Creates Volar/Dorsal Folders
                                 
2   CropAllGraphsMan_M25         User crops graphs and coordinates saved to a .txt file
                                 Can crop for E (start of indentation of blue line)
                                 Can crop for W (where blue/red lines overlap or where one finishes
                                 
3   IndentationD32ManAllFile_M25 Uses E crop points from above .txt file to crop loading data
                                 Plots loading data in F vs Z^1.5 (excluding the first and last 20%) and then applies a line of best fit
                                 
4   WManAllFiles_M25Uses         W crop points from above .txt file to crop loading/unloading data
                                 Finds area under loading/unloading curves and then normalises
                                 
5   EManM25_PerPart              Separates E data based on repeats per participant

6   WManM25_PerPart              Separates W data based on repeats per participant

7   SeparateByCohort_M25         Separates data by cohort
                                 Applicable to W and 32fit folders

