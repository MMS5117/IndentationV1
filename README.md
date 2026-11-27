# IndentationV1
Code to process in vivo indentation of human skin at Volar and Dorsal side of forearm.

| No. | File Name | Notes |
|---:|---|---|
| 1 | `ConvertToCSV_M25` | Changes `.txt` files to `.csv` files.<br>Creates Volar/Dorsal folders. |
| 2 | `CropAllGraphsMan_M25` | User crops graphs, with coordinates saved to a `.txt` file.<br>Can crop for E: start of indentation of the blue line.<br>Can crop for W: where the blue and red lines overlap, or where one line finishes. |
| 3 | `IndentationD32ManAllFile_M25` | Uses E crop points from the `.txt` file above to crop loading data.<br>Plots loading data as F vs Z<sup>1.5</sup>, excluding the first and last 20%, and applies a line of best fit. |
| 4 | `WManAllFiles_M25` | Uses W crop points from the `.txt` file above to crop loading/unloading data.<br>Finds the area under the loading/unloading curves and then normalises the data. |
| 5 | `EManM25_PerPart` | Separates E data based on repeats per participant. |
| 6 | `WManM25_PerPart` | Separates W data based on repeats per participant. |
| 7 | `SeparateByCohort_M25` | Separates data by cohort.<br>Applicable to W and 32fit folders. |

