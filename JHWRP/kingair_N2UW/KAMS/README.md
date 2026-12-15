# OAP260X data processing
The `kams` code in this directory was used to process the N2UW data files from the JHWRP. `kamsm.f` includes the format of the original tape and `kcalc.f` includes an early translation to what used to be called "DAP" format.

The probe that produced the `ONED` arrays in the JHWRP netCDF files was a PMS OAP260X. (This is verified by a variable "CONC6" in the files that is called the 260X concentration.)
* The bin size for a 260X probe is 10 microns. The first bin is normally ignored because at King Air flight speeds 10-micron drops can't be detected. For this dataset, the first two channels are skipped so the first bin has size 30 microns (limits 25 to 35 microns). Subsequent bins 2 to 11 have incremental sizes stepping up by 10 microns per channel.
* Although all 62 channels of the 260X probe were recorded, only 13 were transferred to the processed data. 
* Channels 12 and 13 were doubled in width, with channel 12 containing the combined results from original 12 and 13 (135 to 155 microns) and channel 13 containing the combined results from original channels 14 and 15 (155 to 175 microns).

# Inconsistencies to be aware of
These data were converted to NetCDF from GENPROII format in 2001. During that process, a couple errors were introduced
* The Aircraft is listed as "N312D" in the NetCDF header. That is incorrect. This project flew the University of Wyoming King Air N2UW. The NSF NCAR King Air N312D is a separate aircraft that was NOT used during this project.
* The netCDF variable says the missing-variable flag is -32767.f. In an ncdump from the JHWRP files the first channel occasionally has 3276.7 where it should be a missing value.
