#!/bin/bash
# This script will convert ICARTT files, merge the TI3GER-2 CoreTracer and
# O3 data files and create a single netCDF file for each flight. It handles LRT
# and HRT data files.

chem_version=R0
lrt_version=V1.0
# asc2cdfH doesn't currently work with ICARTT-formatted data so keep
# hrt=false for now
hrt=false  # Process HRT data; must be false or true

source ./set_env

# Declare base dir where data lives and chem dir
basedir=/scr/raf/Prod_Data/${PROJ}
chemdir=${basedir}/coreChem_ict

# date (YYYYMMDD) -> flight number
declare -A flight=(
  [20260504]=rf01 [20260507]=rf02 [20260508]=rf03 [20260511]=ff01
  [20260513]=rf04 [20260518]=rf05 [20260520]=rf06 [20260521]=ff02)

# Ensure the output nc/ dir exists
if [ ! -d "${chemdir}/nc" ]; then
    mkdir -p "${chemdir}/nc"
fi

# If there are files in nc/ remove them
/bin/rm ${chemdir}/nc/*


# LRT data merging
for file in ${chemdir}/*_${chem_version}.ict
do
  # Pull the 8 digit date out of the filename
  if [[ $(basename "$file") =~ _([0-9]{8})_ ]]; then
    date=${BASH_REMATCH[1]}
    rf=${flight[$date]}
    if [[ -z $rf ]]; then
      echo "WARNING: no flight mapping for date $date ($file) -- skipping" >&2
      continue
    fi

    # Pull the instrument name and rate out of the filename
    outfile="${file%/*}/nc/${file##*/}" 
    outfile="${outfile%_*_*.ict}_${rf}.nc" 

    # LRT and HRT files have separate converters
    if [[ $file =~ _HR_ ]]; then
        if [[ $HRT == true ]]; then  # If processing HRT data
            # Convert to HRT netCDF
            echo "asc2cdfH -i \"$file\" \"${outfile}\""
            asc2cdfH -i "$file" "${outfile}"

            # Rename O3_HR to FO3_RAF
            ncrename -v O3_HR_ppbv,FO3_RAF ${outfile}
        else
            : # Do nothing
        fi

    else
        # Convert to LRT netCDF
        echo "asc2cdf -i \"$file\" \"${outfile}\""
        asc2cdf -i "$file" "${outfile}"

        # Rename O3 to FO3_RAF
        if [[ $file =~ _O3_ ]]; then
            ncrename -v O3_ppbv,FO3_RAF ${outfile}
        fi
    fi

    # When the merge is run, the long_name in the provided file will overwrite
    # the name in the base LRT file. Correct the names before that is done
    if [[ $file =~ _O3_ ]]; then
        if [[ ! $file =~ _HR_ ]] || { [[ $file =~ _HR_ ]] && [[ $HRT == true ]]; }; then
            ncatted -a long_name,FO3_RAF,o,c,"NSF NCAR Chemiluminescence Ozone Mixing Ratio" ${outfile}
        fi
    fi
    if [[ $file =~ _COCO2CH4N2O_ ]]; then
        # Rename variables
        # The variables called CO2_PIC and CH4_PIC need to be renamed to 
        # corrected (CO2C_PIC2401, CH4C_PIC2401)
        ncrename -v CO2_PICARRO_ppmv,CO2C_PIC2401 ${outfile}
        ncrename -v CO_PICARRO_ppbv,CO_PIC2401 ${outfile}
        ncrename -v CH4_PICARRO_ppbv,CH4C_PIC2401 ${outfile}
        ncrename -v H2O_PICARRO_ppmv,H2O_PIC2401 ${outfile}
        ncrename -v CO_QCL_ppbv,CO_QCL ${outfile}
        ncrename -v N2O_QCL_ppbv,N2O_QCL ${outfile}
        ncrename -v H2O_QCL_ppmv,H2O_QCL ${outfile}

        # Note: Wrapping the line with a backslash causes ncatted to fail so
        # don't split the lines.
        ncatted -a long_name,N2O_QCL,o,c,"Aerodyne Mini 108 Nitrous Oxide Mixing Ratio" ${outfile}
        ncatted -a long_name,H2O_QCL,o,c,"Aerodyne Mini 108 Water Mixing Ratio" ${outfile}
        ncatted -a long_name,H2O_PIC2401,o,c,"Picarro H2O Mixing Ratio" ${outfile}
        ncatted -a long_name,CO2C_PIC2401,o,c,"Picarro Carbon Dioxide Mixing Ratio (Corrected)" ${outfile}
        ncatted -a long_name,CO_QCL,o,c,"Aerodyne Mini 108 Carbon Monoxide Mixing Ratio" ${outfile}
        ncatted -a long_name,CO_PIC2401,o,c,"Picarro Carbon Monoxide Mixing Ratio" ${outfile}
        ncatted -a long_name,CH4C_PIC2401,o,c,"Picarro Methane Mixing Ratio (Corrected)" ${outfile}
    fi

  else
    echo "WARNING: could not parse date from $file -- skipping" >&2
  fi
done


# If running as nimbus, merge into local_productiondata. If running after
# the fact, merge with files copied to /scr/raf/Prod_Data
if [ `whoami` == nimbus ]; then
  filedir=/scr/raf/local_productiondata
else
  filedir=${basedir}/LRT/${lrt_version}

  # Ensure the output LRT/version dir exists
  if [ ! -d "${filedir}" ]; then
      echo "Can't find output files to merge chem data into in ${filedir}"
      exit
  fi
fi

# Merge LRT
for infilepath in ${chemdir}/nc/${PROJ}_*_[rtf]f*.nc
do
  ncfile=$(basename "$infilepath")
  outfile="${ncfile%%_*}${ncfile##*_}"
  outfilepath=${filedir}/${outfile}
  echo "merging $infilepath into $outfilepath"
  ncmerge $outfilepath $infilepath
done

# Merge HRT
if [[ $file =~ _HR_ ]] && [[ $HRT == true ]]; then
  filedir="${filedir/\/LRT\//\/HRT\/}"
  for infilepath in ${chemdir}/nc/${PROJ}_*_[rtf]f*h.nc
  do
    ncfile=$(basename "$infilepath")
    outfile="${ncfile%%_*}${ncfile##*_}"
    outfilepath=${filedir}/${outfile}
    echo "merging $infilepath into $outfilepath"
    ncmerge $outfilepath $infilepath
  done
fi
