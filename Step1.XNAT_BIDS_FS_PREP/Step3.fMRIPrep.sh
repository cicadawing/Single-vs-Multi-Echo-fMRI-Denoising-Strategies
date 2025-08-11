#!/bin/env bash

#SBATCH --job-name=fmri_prep
#SBATCH --account=kg98
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem-per-cpu=16G
#SBATCH --time=24:00:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
#SBATCH --array=1-X
#Script will run fMRIPrep
# Assign input args
SUBJECT_LIST="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt"

s=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ${SUBJECT_LIST})
echo -e "\t\t\t --------------------------- "
echo -e "\t\t\t ----- ${SLURM_ARRAY_TASK_ID} ${subject} ----- "
echo -e "\t\t\t --------------------------- \n"

# Go into the subject raw directory and do the conversion
module purge
module load dcm2niix

#If the subject has not downloaded, do not run script
if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01" ]; then
	echo "Subject "$s" does not EXIST! OR has not been downloaded from XNAT...attempting download now."
	
else

#If subject does not have a func directory, make one, and input the nifti files
	if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func" ]; then
		echo "Making a func folder for "$s" ... NOW!"
		cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s
		mkdir func
	fi
	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func/sub-"$s"_task-rest_dir-RL_echo-2_bold.nii.gz" ]; then
		echo "NIFTIing the bold-rest file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func" -f "sub-"$s"_task-rest_dir-RL_bold" -z 'yes' "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"*"Rest"*"/"
	fi
	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func/sub-"$s"_task-momentos_dir-RL_echo-2_bold.nii.gz" ]; then
		echo "NIFTIing the momentos file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func" -f "sub-"$s"_task-momentos_dir-RL_bold" -z 'yes' "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"*"Momentos"*"/"
	fi
	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func/sub-"$s"_task-elevator_dir-RL_echo-2_bold.nii.gz" ]; then 
		echo "NIFTIing the elevator file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/func" -f "sub-"$s"_task-elevator_dir-RL_bold" -z 'yes' "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"*"Elevator"*"/"
	fi

	#FOR THE BOLD IMAGES	
	#SO DCM2niix renames things in an annoying way - i.e. 	sub-7_task-elevator_bold_e1; it needs to be sub-7_dir-RL_task-elevator_echo-1_bold
	#Let's make these conversions
		for echo in 1 2 3 4; do for task in rest momentos elevator; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/func"; mv sub-${s}_task-${task}_dir-RL_bold_e${echo}.nii.gz sub-${s}_task-${task}_dir-RL_echo-${echo}_bold.nii.gz; done; done
		#Also need to do for the json files...
		for echo in 1 2 3 4; do for task in rest momentos elevator; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/func"; mv sub-${s}_task-${task}_dir-RL_bold_e${echo}.json sub-${s}_task-${task}_dir-RL_echo-${echo}_bold.json; done; done
	#Another annoying thing that happens is dcm2niix will consistently not indicate that the first rest file relates to the first echo; ie. sub-25_task-rest_bold should be sub-25_task-rest_echo-1_bold
		for task in rest momentos elevator; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/func"; mv sub-${s}_task-${task}_dir-RL_bold.nii.gz sub-${s}_task-${task}_dir-RL_echo-1_bold.nii.gz; done
		for task in rest momentos elevator; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/func"; mv sub-${s}_task-${task}_dir-RL_bold.json sub-${s}_task-${task}_dir-RL_echo-1_bold.json; done
	
#If subject does not have a fmap directory, make one, and input the nifti files
	if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/fmap" ]; then
		echo "Making a fmap folder for "$s" ... NOW!"
		cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s
		mkdir fmap
	fi

	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/fmap/sub-${s}_dir-LR_epi.nii.gz" ]; then
		echo "NIFTIing the pepolar file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/fmap" -f "sub-"$s"_dir-LR_epi" -z 'yes' "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP${s}_MR01/"*"REV"*"/"
	fi

	#FOR THE REVERSE PE IMAGES
	#SO DCM2niix renames things in an annoying way - i.e. 	sub-7_dir-LR_epi_e1; it needs to be sub-7_dir-LR_echo-1_epi
	for echo in 1 2 3 4; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_epi_e${echo}.nii.gz sub-${s}_dir-LR_echo-${echo}_epi.nii.gz; done
	for echo in 1 2 3 4; do cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_epi_e${echo}.json sub-${s}_dir-LR_echo-${echo}_epi.json; done

	#Another annoying thing that happens is dcm2niix will consistently not indicate that the first rest file relates to the first echo; ie. sub-${s}_dir-LR_epi.nii.gz should be sub-${s}_dir-LR_echo-1_epi.nii.gz
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_epi.nii.gz sub-${s}_dir-LR_echo-1_epi.nii.gz
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_epi.json sub-${s}_dir-LR_echo-1_epi.json

	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"
	#We also need to add an intended for field for the first echo rev pepolar        
	
	for f in *echo-1*.json; do
    		if ! grep -q "IntendedFor" "$f"; then
       			sed -i '1s#{#{\n    "IntendedFor": ["func/sub-'"${s}"'_task-rest_dir-RL_echo-1_bold.nii.gz","func/sub-'"${s}"'_task-momentos_dir-RL_echo-1_bold.nii.gz", "func/sub-'"${s}"'_task-elevator_dir-RL_echo-1_bold.nii.gz"],#' "$f"
    		fi
	done


	#So, in MBBP, the fieldmaps are also collected using a multi-echo sequence. We only need the first echo image for the fmaps - default for fmriprep
	#I send the echo maps we do not need to a "grave" for deletion

	grave=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/graveyard
	
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_echo-1_epi.json sub-${s}_dir-LR_epi.json
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_echo-1_epi.nii.gz sub-${s}_dir-LR_epi.nii.gz
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_echo-2* $grave
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_echo-3* $grave
	cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/fmap"; mv sub-${s}_dir-LR_echo-4* $grave

	echo "Doing fmriprep for SUB-"$s" on their rest data"

	module load fmriprep/23.1.3

	BIDS=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/
	OUPUT_REST=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/
	WORK_REST=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/
	FREESURFER_DIREC=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/freesurfer/
        if [ ! -f ${OUPUT_REST}/sub-${s}.html ]; then
	    fmriprep \
	    $BIDS $OUPUT_REST participant -w $WORK_REST \
	    --participant-label $s \
	    --me-output-echos \
	    --ignore slicetiming \
	    --task-id rest \
	    --fs-license-file /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/license.txt \
	    --fs-subjects-dir $FREESURFER_DIREC \
	    --skip_bids_validation
	fi
	
	#Main analyses focuses on resting state fMRI - but we can also run for the movie based fmri below
	echo "Finished fmriprep for the rest data. "

fi




