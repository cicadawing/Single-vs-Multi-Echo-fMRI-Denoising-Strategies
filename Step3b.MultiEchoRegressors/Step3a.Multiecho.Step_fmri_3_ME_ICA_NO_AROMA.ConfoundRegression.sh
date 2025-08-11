#!/bin/env bash

s=$1

if [ ! -f /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/Confounds/sub-${s}/merged_csf_wm_gm_confounds.csv ]; then

	module purge

	fmriprepDir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
	#NATIVE SPACE MAPS ONLY
	wm_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/*best*WM*
	csf_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/*best*CSF*
	gm_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/sub-${s}_label-GM_probseg_Native.nii.gz
	brain_mask=${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-brain_mask.nii.gz

	input_file_NO_AROMA_or_FIX=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/tedana_melodic_mix/sub-${s}/sub-${s}_task-rest-Native_desc-denoised_bold.nii.gz

	if [ -f $brain_mask ]; then

		cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX
		mkdir -p Confounds/sub-${s}

		confounds_output=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/Confounds/sub-${s}

		module purge
		module load fsl/6.0.4

		#CHECK
		fslmaths $input_file_NO_AROMA_or_FIX -mas $csf_probability_map ${confounds_output}/sub-${s}_csf_masked.nii.gz
		fslmaths $input_file_NO_AROMA_or_FIX -mas $wm_probability_map ${confounds_output}/sub-${s}_wm_masked.nii.gz
		fslmaths $input_file_NO_AROMA_or_FIX -mas $gm_probability_map ${confounds_output}/sub-${s}_gm_masked.nii.gz


		#Apply the masks to get average signals
		fslmeants -i $input_file_NO_AROMA_or_FIX -m ${csf_probability_map} -o ${confounds_output}/sub-${s}_average_csf_signal.txt
		fslmeants -i $input_file_NO_AROMA_or_FIX -m ${wm_probability_map} -o ${confounds_output}/sub-${s}_average_wm_signal.txt
		fslmeants -i $input_file_NO_AROMA_or_FIX -m ${gm_probability_map} -o ${confounds_output}/sub-${s}_average_gm_signal.txt

		#Join the confounds info into 1) wm +csf (for wm+csf-gsr stream), and 2) wm + csf + gsr (for 2nd stream) in python
		cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM
		mkdir sub-${s}

		cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM/+GM
		mkdir sub-${s}
		
		
		cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/Frist24
		mkdir sub-${s}

		csf_wm_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM/sub-${s}
		csf_wm_gm_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM/+GM/sub-${s}
		frist24_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/Frist24/sub-${s}

		code_dir='/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step1.fMRIPrep_Tedana_MELODIC' # path 		to .py
		source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate
		excess_headmot_frames=${fmriprepDir}/sub-${s}/func/frames_to_remove.csv
		censoring_doc=${fmriprepDir}/sub-${s}/func/frames_to_remove.csv

		python ${code_dir}/Step3.RegressionParamsGenerator.py --excess_headmot_frames $excess_headmot_frames --output_loc ${confounds_output} --fmriprep_confounds_file ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-confounds_timeseries.tsv --eroded_csf_average ${confounds_output}/sub-${s}_average_csf_signal.txt --eroded_wm_average ${confounds_output}/sub-${s}_average_wm_signal.txt --eroded_gm_average ${confounds_output}/sub-${s}_average_gm_signal.txt --input_fmri $input_file_NO_AROMA_or_FIX --two_P $csf_wm_stream --two_P_GMSR $csf_wm_gm_stream --subject_number ${s} --brain_mask $brain_mask --frist24 $frist24_stream

	fi
fi
