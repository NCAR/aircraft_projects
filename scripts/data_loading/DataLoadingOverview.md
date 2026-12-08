# Data Loading Overview

The EOL data policy states "At the conclusion of each field campaign, EOL will provide access to the initial set of preliminary EOL data via a centralized, password protected location.", so before the field data storage is taken down, the data need to be loaded into the FDA, password protected, and made available to the team.

The first, **time-critical step** is to **make sure you obtain a copy of all the necessary data before the field phase ends**. After that, archiving EOL data requires two additional steps. The first, setting up the archive environment, need only be done once. The second, loading a dataset, needs to be done for each dataset that is being archived.

## A note on configuring your work environment
EOL/RAF maintains a set of environment variables and aliases to streamline workflows. As root directory paths vary between systems, this set of easy-to-remember commands simplifies and standardizes navigation. For example, the [aircraft_projects](https://github.com/NCAR/aircraft_projects) repository is checked out at:
| machine(s) | path |
| --- | --- |
| ground servers (eol-saturn, mercury) | /net/jlocal/projects |
| aircraft servers (acserver, steam), groundstations (eol-groundstation3) | /home/local/projects |

Once configured, both of these directories can be reached by simply typing the alias `proj` on the command line. This is achieved by adding `alias proj='cd $PROJ_DIR'` to your `.my_defaults` file in your linux home dir and sourcing Jeffco_only and .my_defaults from your shell config file (`.bashrc` or `.cshrc`, etc)

> [!TIP]
> See https://github.com/NCAR/RAFSE/blob/main/onboarding/README.md for instructions on how to configure your environment.

Common environment variables used in the instructions below:
- `$PROJ_DIR`: Location of `aircraft_projects` repository checkout
- `$RAW_DATA_DIR`: Location where ads files and camera images are stored
- `$DATA_DIR`: Location where field data and other intermediate data files are stored
- `$PROD_DATA`: Location where production (nimbus) runs are written. Not to be confused with the Prod_Data dir.
- `/scr/raf/Prod_Data` on the ground servers: local copy of final, archival data


## 1. Make sure you have access to all the data

- If Google Drive, ftp, or syncthing were used for field data storage, turn off syncing between the staging directory and local disk
  - `ssh -AY ads@eol-rosetta.eol.ucar.edu`
  - `crontab -e`
  - Comment out the relevant rclone and sync_field_data.

  ```bash
  # Get data from Google Drive to local ingest point
  */5 * * * * . /h/eol/ads/.bashrc && rclone copy gdrive_eolfield:$PROJECT $RAW_DATA_DIR/$PROJECT/field_sync --ignore-existing > /tmp/sync.log 2>&1
  # Distribute from local ingest point to data dirs
  */5 * * * * . /h/eol/ads/.bashrc && $PROJ_DIR/scripts/data_flow/sync_field_data.py > /tmp/sync.log 2>&1

  ```
- If using rclone, be sure to turn off syncing from the ground station as well

- Before the field data storage is taken down, be sure that all field-phase data have been copied back to EOL servers and that you know where they are. This applies not only to RAF datasets, but to PI preliminary field-phase data.
  - For PI data, send DMS an email enumerating the data that needs to be loaded and ask them to take care of it.
  - For RAF datasets, continue to step 2.

## 2. Set up the dataset archive environment

1. Confirm that the EOL project page exists (`https://www.eol.ucar.edu/field_projects/<project>`). If not, create it. The RAF Project Managers (PMs) generally create this page before the project, so if you have questions, determine who is the PM for this project and ask them.
2. Check if the project exists in the FDA. Go to <https://data.eol.ucar.edu/> and search for the project. If it does not exist, then you likely need to create the project page, as well as the DTS dataset page.
3. Add the EOL Project homepage as an xlink to the project page in the FDA.
4. Add a link from the EOL project page to the FDA project page to the Data Access right navigation block.

## 3. Archive a dataset

For each field project in which RAF is involved, the following data is generally created during the field phase: ADS files, camera images, preliminary LRT data, preliminary KML data, PMS2D data. Optionally, HRT and SRT data are also created. **Any data that is archived as preliminary should have a final version created, so ensure that data will be quality controlled before archiving**. If a preliminary dataset is archived and later a final version is not created, that dataset can be hidden after the project data becomes public.

> A note on authorship: Individuals can be authors where appropriate, such as Julie for the MTP. When a group of individuals are involved, then a team can be a dataset author, such as the Digital Camera Imagery team. The publisher should always be EOL and the primary point of contact should always be EOL Data Support.

For more information on the load data scripts located in `/net/work/bin/scripts/insert`refer to the loaddata documentation and repository (previously in SVN) for more details: [User Documentation](https://docs.google.com/document/d/1aVVNo_54ndl3DpHomTE-fZMALAKPYwPzgEWlYkvJC-s/edit?tab=t.0#heading=h.alm7n6amq6xt) and [Github Repository](https://github.com/NCAR/eol-svn-repository/tree/main/tools/database/insert_scripts/trunk)

**Dataset-specific notes:**

- For the ADS data, archive the RF, FF, TF, and CF files. Hangar flights, other than the CF files, do NOT need to be archived unless requested.
- Before archiving the camera images, run filterImages.sh from the `$PROJ_DIR/<project>/<platform>/scripts` dir. This will remove ground images and dark images and put them in a subdirectory so archAC won't include them in the hourly tar files. At the moment, the script asks the user to repeatedly press enter. If this has not been updated before the next field project, reach out to an SE to have this done. (No need to watch it and hit enter repeatedly - this can be fixed.)

For each of these datasets, perform the following steps to add the data to the archive. Unless otherwise noted, run them as yourself:

1. If not there already, copy the ads, camera, PMS2D and other raw data files to `$RAW_DATA_DIR/<project>`. Copy all data that receives processing (LRT, HRT, SRT, KML, etc) to `$DATA_DIR/<project>/field_data` for preliminary or `/scr/raf/Prod_Data/<project>` for final. The files in `$DATA_DIR/<project>`, `$PROD_DATA` and individual PMs ftp areas are subject to being overwritten. By copying the files here, it is possible to cleanly keep track of file versions. Files should be put into subdirectories by version number.

**A note on versioning:**
Versioning should be handled as follows:
| Data phase | Version number |
| --- | --- |
| 0.1, 0.2, ... | Field phase data |
| 0.9 | Last in-house version (contains all variables) from $DATA_DIR. Files will be owned by an individual employee |
| 1.0, 1.1, etc | Final data run as user nimbus from $PROD_DATA

2. The data will be copied to Campaign Storage or local archive location, depending on data type.
   - All data that is not LRT netCDF data and movies needs to be loaded to Campaign Storage under `/glade/campaign/eol/archive/<year>/<project>` as user `eoldata` / group `eoldmg`.

   - LRT netCDF data should be archived to `/net/archive/data/<project>`, so that the files can be made available via OPeNDAP. This is done by checking the Dodsable box in the FDA (which is configured to happen automatically when using the scripts below). Preliminary files are not to be made available via OPeNDAP, but it is cleaner to keep all versions of a dataset in the same archive location (DOES NOT CURRENTLY WORK, but still archive LRT netcdf here)

   2.1 Change directories to `$PROJ_DIR/<project>/<aircraft>/Production`. Confirm that the `archive` dir exists. If not, copy it from a recent project. `cd` to the `archive` dir.
   ```
   ssh eol-saturn.eol.ucar.edu (or mercury)
   cd $PROJ_DIR/<project>/<aircraft>/Production
   ```

   2.2 Edit `archAC.sh` and set `PROJECT`, `YEAR`, `PLATFORM`, and `EMAIL` near the top of the file. Uncomment the line for the data you are working with, and make sure all other lines are commented out, except the variable assignments. Save your changes.  If you need to figure out the archive path, you can login:
   ```
   sudo /bin/su eoldata
   ssh data-access.ucar.edu
   cd /glade/campaign/eol/archive/... (as appropriate)
   ```

   2.3 Run `./archAC.sh` as user eoldata.  The script calls `archAC.py` which automatically computes sha256 checksums for each file before transfer, rsyncs the files to the archive, then verifies the checksums on the archive server and reports a match or mismatch per file. Results are written to `checksums.txt` in the archive location. If a mismatch is reported, re-copy the affected files and re-run.
   ```
   sudo /bin/su eoldata
   ./archAC.sh
   ```

**If this is a new version, jump to adding files to an existing dataset below**

3. Generate the dataset YAML config files and load to the FDA and the DTS
   - See [readme.md](readme.md) for setup requirements. **Don't skip this step! The code will fail if your environment is not configured correctly**
   - Copy `project_template.yml` from `$PROJ_DIR/Configuration/scripts/project_template.yml` to `$PROJ_DIR/<PROJECT>/<aircraft>/scripts/project_template.yml`.
   - Edit `project_template.yml`. There are blocks separated by comment lines.
     - In the variables block:
       - Replace 'PROJECT' with the project name in upper case, and 'project' with it in lower case.
       - Add the aircraft and year. The year must be in single quotes, eg '2026'.
     - In the fields block:
       - Update the project dates and add the lat/lon in single quotes
       - If not provided the lat/lon for a project can be found using command `flt_area $DATA_DIR/<PROJECT>/field_data/LRT/<PROJECT>rf*.nc`.
     - In the archive_ids block:
       - Add the dataset id and version number for each dataset for which you want to create a YAML file
     - Update the internal_contact_id_dts, load_contact_id_dts, and author_id_dts to be your DTS id. You can find your contactID by logging in to the DTS and looking at the URL for your entry on the Add/Edit Users page
     - Update the internal_contact_id_codiac to be your CODIAC id. To find your internal contact ID, login to data.eol.ucar.edu, switch to editor mode, go to Contact List, search for your name and find your id in the URL of your entry.
   - From the `$PROJ_DIR/scripts/data_loading` directory, run `python3 replace_yaml.py <PROJECT>`. This script reads the `project_template.yml` for the project and all base config templates, automatically substitutes all variables (e.g. `<PROJECT>`, `<year>`, archive IDs), and saves the generated YAML files to `$CFG_FILES_DIR/<PROJECT>*/` (default: `/net/work/cfg-files/<PROJECT>*/`).
   - Required edits to YAML files generated in `/net/work/cfg-files/<PROJECT>*/` 
     - Update ingest_location, archive_location, and filename_pattern as needed.
     - Version note description should be updated to 'This version contains field-phase data.' for preliminary datasets. 
     - Filelength is set at 6 hours for ADS and ICARTT datasets for ease of loading doesn't need to be changed.
   - Now `cd /net/work/bin/scripts/insert` and run `./load_a_dataset.pl /net/work/cfg-files/<PROJECT>/</dataset>.yml`, giving the full path to each yml file generated above. This script will create an FDA dataset, create a DTS entry, and add all the data files to the new dataset. Hit return when prompted. When the script completes, it will prompt you to perform additional tasks by hand. (These would all be great areas to automate in the future. Adding all the data files to the new dataset is not yet automated use command `/net/work/bin/scripts/insert/insert_multiple_files -u user /net/work/cfg-files/<PROJECT>/</dataset>.yml` to add the files)

4. Run `/net/work/bin/emdac/lsdsfiles -lv <archive_ident>` on datasets with files archived locally to `/net/archive/data` (`lsdsfiles` does not work with files on campaign storage)
   - `lsdsfiles` is a script that performs a set of sanity checks on a dataset and can help identify common errors.
   - To see the usage statement, run `perldoc lsdsfiles`

5. Check and test order the dataset by hand.

6. For all data except ADS files, make it visible in the FDA.

7. Currently, the scripts are not able to add all the required metadata. That functionality will be added as we can, but in the meantime the following items need to be added by hand through the GUI.
    - Add an FDA user password and the EULA.html file from `/net/archive/data` for these preliminary (restricted) datasets. Do not assign a DOI for preliminary datasets.
    - Add links to documentation as xlinks — be sure to add the EOL Project Homepage to the dataset. You can also add a link to the missions table in the field catalog.
    - When you receive the Project Managers Data Quality Report, add it as a related `link:info`
    - If loading browseable files, such as camera movies, hand add browse_extract program (sti).
    - For camera movies, set FDA Plot Type as `static_image` to avoid default playback image.
    - For the camera imagery datasets, make the other camera datasets companions using the `related link:companion` function.
    - Add GCMD science keywords — use a recent past-project to get an idea of what to add. The YAML files offer the base GCMD keywords needed for a project, but for more complex air chemistry, cloud physics etc, additional keywords need to be added. (#TODO: Create automated keyword additions based on file contents)
    - For netCDF files, add a link to the aircraft_nc_utils repo and the NCAR-RAF netCDF conventions webpage
    - For oap data add links to the appropriate xpms2d pages.
    - *(As other datasets with specific links come to light, add them here. We can use this as a reference for updating the script to do this automatically.)*
  
8. Index the newly loaded data files. When metadata is updated via the Zinc interface that indexing happens automatically. However, when metadata is updated via an external script such as the insert_multiple_files script, the file metadata needs to be index using the `index files` button in zinc.
   ```
   - Select `Data files` in zinc
   - Select `Index files` from the upper right
   ```
You will see "File indexing started"

9. Update DTS to inform Janine that the new version is ready to be checked. It is a best practice to have a second set of eyes take a look at anything that "goes out the door" (is available to the public), so please have someone familiar with data loading take a look at every dataset.

10. Once checked, update the DTS (<http://dmg.eol.ucar.edu/dts/dln/>) for your dataset and mark it done.

11. Return to step 1 for the next dataset.

---

**You are done archiving a new dataset.**

---

## To add a set of files for a new version to an existing dataset

1. Update DTS and assign yourself the dataset to change. Assign Janine as the checker.

2. The files will be copied from the ingest location to the archive location (see step 2 above for more details)

   2.1 `cd $PROJ_DIR/<PROJECT>/<AIRCRAFT>/Production/archive`
   Note the aircraft that flew for this project. You will need that info in the next step.

   2.2 Edit `archAC.sh`
   - Comment out all existing uncommented lines.
   - Create a new line for the data you want to load.
   - Log in as user `eoldata`
   - If you are loading data to campaign storage
     - ssh data-access.ucar.edu
   - Create a subdir for the new version
   - exit data-access so you are back on the EOL server if needed
   - Run `./archAC.sh`

4. Go to the dataset in the FDA and hide all the files in the existing version. Hide the EULA, if it exists, so that it will stay with the preliminary data.
   ```
   https://data.eol.ucar.edu/zinc
   - Login
   - Start the editor (upper left of left nav)
   - Navigate to your dataset
   - Select `Versions` from left nav and `Bulk file update` from the tabs below the table
   - Select data and Eula (if it exists); Visibility All; Operation Hide; Confirm
   - Select `Data Files` and visually confirm it worked
   ```
   - If you are loading final data, uncheck "Eula Reqd" on the main "Edit Dataset" page for the dataset and select `Update`.

5. Create a new version with the version number you want. **See the note on versioning above.** Be careful not to add the just-hidden files to the new version. Keep this window open so you can refer to it in step 6.

6. If you are moving from a preliminary to final version of the data, update the description in the FDA to match your new `.yml` file. The version number change handled by `update_version.py` in the next step will automatically set the quality from preliminary to final.

7. Update the dataset YAML config manually or with `update_version.py` and add new files to the FDA using `insert_multiple_files`.
   - `cd /net/work/cfg-files/<PROJECT>`
   - Update the version (and optionally ingest location or filename pattern) in the existing `.yml` file by running `update_version.py` from the `$PROJ_DIR/scripts/data_loading/` directory:
     `python3 update_version.py <PROJECT> <DATASET> --version 1.0 [--ingest /new/path] [--archive /new/path] [--pattern new_pattern]`
   - If there is no existing `.yml` file, generate one by running `python3 replace_yaml.py <PROJECT>` from `$PROJ_DIR/scripts/data_loading/` as described in step 3 above.
   - Log in as user `eoldata`
   - Run `./insert_multiple_files -u <YOUR_USERNAME> XXX.yml` (from `/net/work/bin/scripts/insert/`)
   - Run `/net/work/bin/emdac/lsdsfiles -lv ###.###` to check dataset if data files are archived locally to `/net/archive/data/<project>` (does not work with campaign storage)
   - Test order dataset

8. Go back to the FDA, under the version tab and confirm the new files are under the new version.

9. Index the newly loaded data files. When metadata is updated via the Zinc interface that indexing happens automatically. However, when metadata is updated via an external script such as the insert_multiple_files script, the file metadata needs to be index using the `index files` button in zinc.
   ```
   - Select `Data files` in zinc
   - Select `Index files` from the upper right
   ```
You will see "File indexing started"

9. Perform a test order

10. Update DTS to inform Janine (for now) that the new version is ready to be checked.

11. Mint a DOI or update the DOI if this is FINAL data
   ```
   - Select `DOIs` in zinc
   - Either select "Create new DOI" (if there isn't one and this is FINAL data)  or "Update"
   ```

12. Once checked, update the DTS (<http://dmg.eol.ucar.edu/dts/dln/>) for your dataset and mark it done.

13. Run `whods <archive_ident>` (e.g. `whods 87.050`) to get a list of email addresses of people who have ordered the data and the date they ordered it. Send an email to all these folks letting them know the data have been updated, the changes that were made, and where they can download the updated data. Alternatively, look at 'Stats' on the FDA.

---

**You are done updating an existing dataset with a new version.**

---

## Updating load_data_proj and other insert scripts

Occasionally you will need to update the template yaml files, or even less frequently the scripts, in `/net/work/bin/scripts/insert`. **Do not make changes to that dir.** Follow the instructions in the README file to check out your own copy of the repository, make changes, and deploy to the production.
