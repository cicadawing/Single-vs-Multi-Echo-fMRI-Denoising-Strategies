#!/bin/bash
#This is ran from the command line in my work directory
#IMPORTANT NOTE - inclusion/exclusion criteria changes from MBBP634. Manually remove MBBP634+ for medication naive cohort.

source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate
module load xnat-utils

#Delete old sublists, generate new sublist using xnat ls
cd ./DICOM_DIR/
rm -r sublistxnat.txt
xnat-ls -p MRH106 > sublistxnat.txt

#Keep lines with MBBP in it - Monash Brain and Behaviour Project
grep 'MBBP' sublistxnat.txt > temp_file && mv temp_file sublistxnat.txt

#NOTE: sublist.txt file will be saved in the directory you run this from.
#Some begin with 00 - e.g MRH106_002_MR01 or MRH106_028_MR01. These are still valid MBBP IDs
#LIST:
#MRH106_003
#MRH106_004
#MRH106_005
#MRH106_028

#I have edited their names manually in DICOM DIR to MRH106_MBBP28_MR01
#Some also have MRH106_MBBP_41
#LIST:
#MRH106_MBBP_11
#MRH106_MBBP_18
#MRH106_MBBP_41

#This also downloads other data e.g. DTI - but only Rest, Rev PE and T1 scans are necessary here

#Run a for loop over the sublist file. i is equal to each of the MBBP IDs. It just means it will execute the following command for every line in the sublist.txt file.

subject_list=$(cat /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/sublistxnat.txt)
for i in $subject_list; do
  if [[ ! -d ./${i}_MR01 ]]; then
    echo "Downloading data for $i";
    #Download T1 data
    if [[ ! -d ./${i}_MR01/*INV2* ]]; then xnat-get -p MRH106 -j ${i} --scans '5000TR_t1_mp2rage_sag_p3_iso_INV2'; fi;
    if [[ ! -d ./${i}_MR01/*UNI* ]]; then xnat-get -p MRH106 -j ${i} --scans '5000TR_t1_mp2rage_sag_p3_iso_UNI_Images'; fi;
    #Download fMRI data
    if [[ ! -d ./${i}_MR01/*Rest* ]]; then xnat-get -p MRH106 -j ${i} --scans 'Rest_R-L_.*'; fi;
    if [[ ! -d ./${i}_MR01/*Momentos* ]]; then xnat-get -p MRH106 -j ${i} --scans 'Momentos_R-L_mmb_4_4_cmrr_mbep2d_bold_TE_12.6_29.23_45.86_62.49'; fi;
    if [[ ! -d ./${i}_MR01/*Elevator* ]]; then xnat-get -p MRH106 -j ${i} --scans 'Elevator_R-L_mmb_4_4_cmrr_mbep2d_bold_TE_12.6_29.23_45.86_62.49'; fi;
    if [[ ! -d ./${i}_MR01/*REV* ]]; then xnat-get -p MRH106 -j ${i} --scans 'REV_PE_L-R_mmb_.*'; fi;
    #Download DTI data
    if [[ ! -d ./${i}_MR01/*L-R*dti* ]]; then xnat-get -p MRH106 -j ${i} --scans 'L-R_SMS_ep2d_dti_2.5mm_iso_mrtrix_71_dx'; fi;
    if [[ ! -d ./${i}_MR01/*'R-L'*dti* ]]; then xnat-get -p MRH106 -j ${i} --scans 'R-L_SMS_ep2d_dti_2.5mm_iso_mrtrix_71_dx'; fi;
    if [[ ! -d ./${i}_MR01/*L_R*dti* ]]; then xnat-get -p MRH106 -j ${i} --scans 'L_R_ep2d_dti_2_5mm_iso_mrtrix_71_dx'; fi;
    if [[ ! -d ./${i}_MR01/*R_L*dti* ]]; then xnat-get -p MRH106 -j ${i} --scans 'R_L_ep2d_dti_2_5mm_iso_mrtrix_71_dx'; fi;

  fi;
done


#NOTE: the folders will be downloaded into the directory you changed into; ie DICOM_DIR/


#Now lets prep for step 2
cd ~/kg98_scratch/Toby/WHOLEMBBP/workspace

# Assign input args
XNAT_LIST=./DICOM_DIR/"sublistxnat.txt" #where is your subject list from XNAT? This is generated from Step1 (in the form of MRH106_MBBP${i}_MR01, where i = ID number)

#The following section will generate a NEW sublist on the basis of that xnat list. ie does not contain MRH106_MBBP in the list of IDs - just makes things easier
grep 'MRH106_MBBP' $XNAT_LIST | awk -F'MBBP' '{print $2}' | awk '{print $NF}' >subjlist.txt

