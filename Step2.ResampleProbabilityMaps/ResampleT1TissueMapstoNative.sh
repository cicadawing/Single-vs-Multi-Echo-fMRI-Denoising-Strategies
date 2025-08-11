#!/bin/env bash
#Here, I resample the T1 probability maps to NATIVE space, and use associated masks to extract timeseries

subject_list=$(cat /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt)
for s in $subject_list; do
echo 'sub-${s}'
module load fsl
module load ants

#https://neurostars.org/t/moving-images-from-mni-to-bold-epi-native-space/3833/8
output_dir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative
fmriprep=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest

cd $output_dir

if [ ! -d ${output_dir}/sub-${s}/sub-${s}/*best*CSF* ]; then
	mkdir sub-${s}
	#Take first volume
	fslroi ${fmriprep}/sub-${s}/func/sub-${s}_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz sub-${s}/sub-${s}_firstvolume_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz 0 1
	for TISSUE in CSF WM GM
	do
	#Resample to first vol
	antsApplyTransforms -d 3 -i ${fmriprep}/sub-${s}/anat/sub-${s}_label-${TISSUE}_probseg.nii.gz -r $output_dir/sub-${s}/sub-${s}_firstvolume_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz -o sub-${s}/sub-${s}_label-${TISSUE}_probseg_Native.nii.gz -n Linear -t ${fmriprep}/sub-${s}/func/sub-${s}_task-rest_dir-RL_from-T1w_to-scanner_mode-image_xfm.txt
	done
fi

#Erosion to avoid partial voluming effects 
output_dir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}
cd $output_dir
wm_probability_map=sub-${s}_label-WM_probseg_Native.nii.gz
csf_probability_map=sub-${s}_label-CSF_probseg_Native.nii.gz
gm_probability_map=sub-${s}_label-GM_probseg_Native.nii.gz

if [ ! -f ${output_dir}/*best*CSF* ]; then
    		#Erode CSF mask once
    		fslmaths ${csf_probability_map} -ero -kernel 3D sub-${s}_space-NATIVE_label-CSF_probseg_eroded_1_times.nii.gz
    		#Erode wm mask 5x
    		input_mask=${wm_probability_map}
    		for ((i = 1; i < 6; i++)); do
        			output_mask="sub-${s}_space-NATIVE_label-WM_probseg_eroded_${i}_times.nii.gz"
        			fslmaths "${input_mask}" -ero -kernel 3D "${output_mask}"
        			input_mask="${output_mask}"
    		done
			# Find the file with most erosions and at least 5 voxels
		selected_wm_mask=""
		for ((i = 5; i >= 1; i--)); do
    				mask="sub-${s}_space-NATIVE_label-WM_probseg_eroded_${i}_times.nii.gz"
    				voxel_count=$(fslstats "${mask}" -V | awk '{print $1}')
            
    				if [ "${voxel_count}" -ge 5 ]; then
        				selected_wm_mask="${mask}"
        				break
    				fi
		done

		# Define filenames for the best eroded WM mask and eroded CSF mask
		mv ${selected_wm_mask} best_erosion_${selected_wm_mask}

			#The CSF erosion sometimes deletes ALL voxels. If so, use original mask
			selected_eroded_csf_mask=sub-${s}_space-NATIVE_label-CSF_probseg_eroded_1_times.nii.gz
            		voxel_count_CSF=$(fslstats "sub-${s}_space-NATIVE_label-CSF_probseg_eroded_1_times.nii.gz" -V | awk '{print $1}')
    		if [ "${voxel_count_CSF}" -le 5 ]; then
        		selected_eroded_csf_mask=${csf_probability_map}
    		fi
		mv ${selected_eroded_csf_mask} best_erosion_${selected_eroded_csf_mask}
fi

done
