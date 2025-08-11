#!/bin/env bash

s=$1

echo "Running AROMA for sub-${s}!"

module load fsl/6.0.4

aroma_path="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RUN-AROMA"
brain_mask="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-brain_mask.nii.gz"
fmri_data_file="sub-${s}_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz"
fmri_data_path="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/sub-${s}/func"

#fMRIPrep was annoying and labelled some things weirdly across participants for the mcflirt doc - so have to use find and * command
mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)

if [ -d $fmri_data_path ]; then

	mkdir -p "${aroma_path}/sub-${s}"
	cd "${aroma_path}/sub-${s}"

	tasks=("rest")

	echo "Smoothing fMRIPrep processed images for sub-${s}! File being smoothed is ${fmri_data_path}/${fmri_data_file}. Storing data as ${aroma_path}/sub-${s}"
# Iterate over tasks and subjects
	for task in "${tasks[@]}"; do
    		if [ ! -f "${aroma_path}/sub-${s}/smooth_3mm_task_${task}_${fmri_data_file}" ]; then
        		# Apply spatial smoothing 3mm using sigma 1.2744
        		fslmaths "${fmri_data_path}/${fmri_data_file}" -s 1.2744 "${aroma_path}/sub-${s}/smooth_3mm_task_${task}_${fmri_data_file}"
    		fi
	done

	func_smoothed="${aroma_path}/sub-${s}/smooth_3mm_task_${task}_${fmri_data_file}"

	if [ ! -f ~/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/sub-${s}/ICA_AROMA/denoised_func_data_nonaggr.nii.gz ]; then

		code_dir="/home/tconstab1/kg98_scratch/Toby/python_venv/lib/python3.9/site-packages/ICA-AROMA" # path to .py
		source "/home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate" # path to python venv


		aroma_output="${aroma_path}/sub-${s}/ICA_AROMA"

		echo "Last STEP! Running AROMA for sub-${s}!"

		python "${code_dir}/ICA_AROMA.py" -in "${func_smoothed}" -out ${aroma_output} -m "${brain_mask}" -mc "${mcflirt_doc}" -overwrite

		cd $aroma_output
		#Apply the regression on the NON smooth data
		motion_ics=$(cat ./classified_motion_ICs.txt)
		fsl_regfilt -i ${fmri_data_path}/${fmri_data_file} -d ./melodic.ica/melodic_mix -f $motion_ics -m $brain_mask -o nonsmooth_denoised_func_data_nonaggr.nii.gz

		cd $aroma_path

	fi

fi
