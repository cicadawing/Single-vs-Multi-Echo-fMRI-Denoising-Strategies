#!/bin/env bash

#SBATCH --job-name=Freesurfer
#SBATCH --account=kg98
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem-per-cpu=4G
#SBATCH --time=30:00:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
#SBATCH --array=1-X

# Assign input args
#Script will run presurfer, Freesurfer

SUBJECT_LIST="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt"

s=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ${SUBJECT_LIST})
echo -e "\t\t\t --------------------------- "
echo -e "\t\t\t ----- ${SLURM_ARRAY_TASK_ID} ${subject} ----- "
echo -e "\t\t\t --------------------------- \n"

# Go into the subject raw directory and do the conversion
module purge
module load dcm2niix

if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01" ]; then
	echo "Subject "$s" does not EXIST! OR has not been downloaded from XNAT..."
else

	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"$s"_inv2_T1w.nii" ]; then
		echo "NIFTIing the inv2 file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01" -f $s"_inv2_T1w" "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01"/*INV2/
	else
		echo "Subj-"$s" has a inv2 nifti file already !!!"
	fi


	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"$s"_uni_T1w.nii" ]; then
		echo "NIFTIing the uni file..."
		dcm2niix -o "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01" -f $s"_uni_T1w" "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01"/*UNI*/
	else
		echo "Subj-"$s" has a uni nifti file already !!!"
	fi




	module purge
	module load matlab

	cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace
	
	#Presurfer will deal with MP2RAGE noise
	if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-${s}/anat/sub-${s}_T1w.nii" ]; then
		echo "Presurfing..."
		matlab -nodisplay -r "cd('/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace'); Step2_presurfer_function($s);exit"
		echo "FINISHED PRESURFING!"

		if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/anat" ]; then
			echo "Making subject_"$s" a directory to store the presurfed image in a bids format"
			if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01" ]; then
				echo "Subject does not have a DICOM file to begin with"
			else
				cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis"
				mkdir -p sub-$s/anat
			fi
		fi

		if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/anat/sub-"$s"_T1w.nii" ]; then
			echo "Moving subject nifti file from raw into processed_niftis directory"
			cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/presurf_MPRAGEise/"
			mv *MPRAGEised* "sub-"$s"_T1w.nii"
			mv "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/presurf_MPRAGEise/sub-"$s"_T1w.nii" "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/anat"

		fi

		if [ ! -f "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/anat/sub-"$s"_T1w.json" ]; then
			cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/"
			mv *uni*json "sub-"$s"_T1w.json"
			mv "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/DICOM_DIR/MRH106_MBBP"$s"_MR01/sub-"$s"_T1w.json" "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis/sub-"$s"/anat"
		fi
	fi

#NOW lets do recon-all of the image with the skull from presurfer

	module purge
	module load freesurfer/7.4.0

	export SUBJECTS_DIR="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/freesurfer"
	work_dir="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/processed_niftis"
	export FS_LICENSE="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/license.txt"

	if [ ! -d "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/freesurfer/sub-"$s"" ]; then
		echo "Freesurfing sub-"$s
		recon-all -i ${work_dir}"/sub-"$s"/anat/sub-"$s"_T1w.nii" -all -s "sub-"${s} -qcache
		mri_sclimbic_seg -s sub-$s --write_volumes --write_qa_stats --etiv
	else
		echo "Subject "$s" has already been freesurfed!!!!"
	fi



fi




