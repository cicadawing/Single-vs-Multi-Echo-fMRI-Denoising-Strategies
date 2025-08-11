#!/bin/env bash

s=$1

module load fsl
module load freesurfer
module load ants

fmriprepDir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
wholebrain_mask_loc=${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_space-MNI152NLin2009cAsym_desc-brain_mask.nii.gz
wm_probseg_loc=${fmriprepDir}/sub-${s}/anat/sub-${s}_space-MNI152NLin2009cAsym_label-WM_probseg.nii.gz
csf_probseg_loc=${fmriprepDir}/sub-${s}/anat/sub-${s}_space-MNI152NLin2009cAsym_label-CSF_probseg.nii.gz
gm_probseg_loc=${fmriprepDir}/sub-${s}/anat/sub-${s}_space-MNI152NLin2009cAsym_label-GM_probseg.nii.gz
tr=0.91
confounds_file=${fmriprepDir}/"sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-confounds_timeseries.tsv"


echo "Running Efficacy Indices - Subject Level - for sub-${s}!"

code_dir="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices"
source "/home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate"

directories_no_rapidtide=(
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM/+GM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/+GM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM/+GM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/Frist24'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Frist24'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/Frist24'
)

PipelineNames=("SE:fMRIPrep+2P"
		"SE:fMRIPrep+2P+GMSR"
		"SE:fMRIPrep+AROMA+2P"
		"SE:fMRIPrep+AROMA+2P+GMSR"
		"SE:fMRIPrep+FIX+2P"
		"SE:fMRIPrep+FIX+2P+GMSR"
		"SE:fMRIPrep+Frist"
		"SE:fMRIPrep+AROMA+Frist"
		"SE:fMRIPrep+FIX+Frist")

regressed_fmri_filenames=("sub-${s}_csf_wm_signal_regressed"
			"sub-${s}_csf_wm_gm_signal_regressed"
			"sub-${s}_csf_wm_signal_regressed"
			"sub-${s}_csf_wm_gm_signal_regressed"
			"sub-${s}_csf_wm_signal_regressed"
			"sub-${s}_csf_wm_gm_signal_regressed"
			"sub-${s}_frist24_signal_regressed"
			"sub-${s}_frist24_signal_regressed"
			"sub-${s}_frist24_signal_regressed")

file_extensions=('_censored.nii.gz' '.nii.gz')

for ((i=0; i<${#directories_no_rapidtide[@]}; i++)); do
  for file_ext in "${file_extensions[@]}"; do
    dir="${directories_no_rapidtide[i]}"
    PipelineName="${PipelineNames[i]}"
    regressed_fmri_filename="${regressed_fmri_filenames[i]}"$file_ext

	if [[ ! -f 	"${directories_no_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"$file_ext ]]; then
	antsApplyTransforms --dimensionality 3 \
 	--input-image-type 3 \
 	--input "${directories_no_rapidtide[i]}"/sub-${s}/"${regressed_fmri_filenames[i]}"$file_ext \
 	--reference-image ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_space-MNI152NLin2009cAsym_boldref.nii.gz  \
	--output "${directories_no_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"$file_ext \
 	--interpolation LanczosWindowedSinc  \
 	--transform ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_from-scanner_to-T1w_mode-image_xfm.txt \
 	--transform ${fmriprepDir}/sub-${s}/anat/sub-${s}_from-T1w_to-MNI152NLin2009cAsym_mode-image_xfm.h5 \
 	--default-value 0 \
 	--float 1 \
 	--verbose 1
	fi

    echo "Processing sub-${s} for ${PipelineName}; i.e., in ${dir}"

    python ${code_dir}/Step1.Generate_Pipeline_Efficacy_Indices_subjectwise.py --PipelineName ${PipelineName} --subject sub-${s} --outdir "${directories_no_rapidtide[i]}"/sub-${s} --fmri_file "${directories_no_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"  --gm_probseg_loc ${gm_probseg_loc} --wm_probseg_loc ${wm_probseg_loc} --csf_probseg_loc ${csf_probseg_loc} --wholebrain_mask ${wholebrain_mask_loc} --tr ${tr} --tian_schae_atlas_nimg /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_MNI152NLin6Asym_1mm.nii.gz --tian_schae_atlas_labels /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_label.txt

done
done


directories_rapidtide=(
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/Frist24'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/+CSF+WM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/Frist24'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/+CSF+WM'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/Frist24'
    '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/+CSF+WM'
)


PipelineNames_Rapid=("SE:fMRIPrep+AROMA+Frist24+Rapidtide"
			"SE:fMRIPrep+AROMA+Frist24+2P+Rapidtide"
			"SE:fMRIPrep+Frist24+Rapidtide"
			"SE:fMRIPrep+Frist24+2P+Rapidtide"
			"SE:fMRIPrep+FIX+24P+Rapidtide"
			"SE:fMRIPrep+FIX+24P+2P+Rapidtide")

regressed_fmri_filenames=("sub-${s}_SE-RAPIDTIDE_AROMA_frist24"
			"sub-${s}_SE-RAPIDTIDE_AROMA_csf_wm"
			"sub-${s}_SE-RAPIDTIDE_NO_AROMA_frist24"
			"sub-${s}_SE-RAPIDTIDE_NO_AROMA_csf_wm"
			"sub-${s}_SE-RAPIDTIDE_FIX_frist24"
			"sub-${s}_SE-RAPIDTIDE_FIX_csf_wm")
			
file_extensions=('_censored_desc-lfofilterCleaned_bold.nii.gz' '_desc-lfofilterCleaned_bold.nii.gz')


for ((i=0; i<${#directories_rapidtide[@]}; i++)); do
  for file_ext in "${file_extensions[@]}"; do
    dir_rapid="${directories_rapidtide[i]}"
    PipelineNameRapid="${PipelineNames_Rapid[i]}"
    regressed_fmri_filename="${regressed_fmri_filenames[i]}"$file_ext

	if [[ ! -f 	"${directories_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"$file_ext ]]; then
	antsApplyTransforms --dimensionality 3 \
 	--input-image-type 3 \
 	--input "${directories_rapidtide[i]}"/sub-${s}/"${regressed_fmri_filenames[i]}"$file_ext \
 	--reference-image ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_space-MNI152NLin2009cAsym_boldref.nii.gz  \
	--output "${directories_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"$file_ext \
 	--interpolation LanczosWindowedSinc  \
 	--transform ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_from-scanner_to-T1w_mode-image_xfm.txt \
 	--transform ${fmriprepDir}/sub-${s}/anat/sub-${s}_from-T1w_to-MNI152NLin2009cAsym_mode-image_xfm.h5 \
 	--default-value 0 \
 	--float 1 \
 	--verbose 1
	fi

    echo "Processing sub-${s} for ${PipelineNameRapid}; i.e., in ${dir_rapid}"

     python ${code_dir}/Step1.Generate_Pipeline_Efficacy_Indices_subjectwise.py --PipelineName ${PipelineNameRapid} --subject sub-${s} --outdir "${directories_rapidtide[i]}"/sub-${s} --fmri_file "${directories_rapidtide[i]}"/sub-${s}/MNI152_"${regressed_fmri_filenames[i]}"  --gm_probseg_loc ${gm_probseg_loc} --wm_probseg_loc ${wm_probseg_loc} --csf_probseg_loc ${csf_probseg_loc} --wholebrain_mask ${wholebrain_mask_loc} --tr ${tr} --tian_schae_atlas_nimg /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_MNI152NLin6Asym_1mm.nii.gz --tian_schae_atlas_labels /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_label.txt

done
done




