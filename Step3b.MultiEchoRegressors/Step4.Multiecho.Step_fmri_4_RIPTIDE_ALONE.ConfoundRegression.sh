#!/bin/env bash
s=$1

#p40 of the users manual for rapidtide - we can regress with motfile or do oursleves beforehand. I am doing beforehand because rapidtide does not allow regression of powers - only 6 mot params and their derivs!
#Motion correction - Motion correction is good since you want to actually be looking at the same voxels in each timepoint. Definitely do it. There may be spin history effects even after motion correction, so if you give rapidtide a motion file using --motionfile FILENAME (and various other options to tune how it does the motion regression) it can regress out residual motion prior to estimating sLFO parameters. In cases of extreme motion, this will make rapidtide work a lot better. If you choose to regress out the motion signals yourself, that?s fine too - rapidtide is happy to work on data that?s been run through AROMA (not so much FIX - see a further discussion below).

#CORE ARGS
source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate # path to python venv
module load fsl
riptide_parser=/home/tconstab1/kg98_scratch/Toby/python_venv/lib/python3.9/site-packages/rapidtide/scripts/rapidtide
fmriprepDir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
gm_mask=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/sub-${s}_label-GM_probseg_Native.nii.gz
wm_mask=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/sub-${s}_label-WM_probseg_Native.nii.gz
brain_mask=${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-brain_mask.nii.gz

#This function will iterate over data inputs to run rapidtide
pass_directories_rapidtide() {
    local pipeline_root=$1 #e.g ME-ICA or NO_ME-ICA
    local pipeline_trunk=$2 #e.g. AROMA
    local pipeline_leaf=$3 #e.g. add ons like 24P regression
    
    local directory_pattern="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/${pipeline_root}/${pipeline_trunk}/${pipeline_leaf}/sub-${s}"
    
    # Create and cd to output directory
    cd "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/${pipeline_root}/${pipeline_trunk}/RIPTIDE/"
    
    local minimally_processed_file=""
    local minimally_processed_file_censored=""
    local uncensored_file=""
    local censored_file=""
    local output_prefix=""
    
    cens_file_check=$(compgen -G "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/${pipeline_root}/${pipeline_trunk}/RIPTIDE/${pipeline_leaf}/sub-${s}/sub-${s}*_censored_desc-lfofilterCleaned_bold.nii.gz")
    noncens_file_check=$(compgen -G "/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/${pipeline_root}/${pipeline_trunk}/RIPTIDE/${pipeline_leaf}/sub-${s}/sub-${s}*[^censored]*_desc-lfofilterCleaned_bold.nii.gz")

    
    if [ -z "$cens_file_check" ] && [ -z "$noncens_file_check" ]; then
    	echo "Running RAPIDTIDE for ${pipeline_root} ${pipeline_leaf}"
    	case "${pipeline_leaf}" in
        "Frist24")
            uncensored_file="${directory_pattern}/sub-${s}_frist24_signal_regressed.nii.gz"
            censored_file="${directory_pattern}/sub-${s}_frist24_signal_regressed_censored.nii.gz"
            output_prefix="sub-${s}_ME-RAPIDTIDE_${pipeline_root}_${pipeline_trunk}_frist24"
            mkdir -p Frist24/sub-${s} && cd Frist24/sub-${s}
            ;;
        "+CSF+WM")
            uncensored_file="${directory_pattern}/sub-${s}_csf_wm_signal_regressed.nii.gz"
            censored_file="${directory_pattern}/sub-${s}_csf_wm_signal_regressed_censored.nii.gz"
            output_prefix="sub-${s}_ME-RAPIDTIDE_${pipeline_root}_${pipeline_trunk}_csf_wm"
            mkdir -p '+CSF+WM'/sub-${s} && cd '+CSF+WM'/sub-${s}
            ;;
    	esac

    # For FIX/ME-ICA applications, we will always need to supply a minimally processed referent (no ICA denoising - Frist24). For +CSF/+WM streams, these may remove some haemodynamic signal, in which case, I also supply a referent. 
    	if [[ "${pipeline_root}" == "ME-ICA" || "${pipeline_trunk}" == "FIX" || "${pipeline_leaf}" == "+CSF+WM" || "${pipeline_leaf}" == "+CSF+WM/+GM" ]]; then
        	local minimally_processed_file="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/Frist24/sub-${s}/sub-${s}_frist24_signal_regressed.nii.gz"
        	local minimally_processed_file_censored="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/Frist24/sub-${s}/sub-${s}_frist24_signal_regressed_censored.nii.gz"
    	fi

    # Run Python scripts with error handling
    	if [[ -n "${minimally_processed_file}" ]]; then
        	python ${riptide_parser} "${minimally_processed_file}" "${output_prefix}" --graymattermask ${gm_mask} --whitemattermask ${wm_mask} --brainmask ${brain_mask} --glmsourcefile ${uncensored_file}
        	python ${riptide_parser} "${minimally_processed_file_censored}" "${output_prefix}_censored" --graymattermask ${gm_mask} --whitemattermask ${wm_mask} --brainmask ${brain_mask} --glmsourcefile ${censored_file}
    	else
        	python ${riptide_parser} "${uncensored_file}" "${output_prefix}" --graymattermask ${gm_mask} --whitemattermask ${wm_mask} --brainmask ${brain_mask}
        	python ${riptide_parser} "${censored_file}" "${output_prefix}_censored" --graymattermask ${gm_mask} --whitemattermask ${wm_mask} --brainmask ${brain_mask} 
    	fi
    #else
    #    echo "RAPIDTIDE already run for ${pipeline_root} ${pipeline_leaf}"
    #    echo $noncens_file_check
    #    echo $cens_file_check
    fi
}



# Pass info to the function above
pass_directories_rapidtide "ME-ICA" "NO_AROMA_or_FIX" "Frist24" 
pass_directories_rapidtide "ME-ICA" "NO_AROMA_or_FIX" "+CSF+WM"
pass_directories_rapidtide "ME-ICA" "AROMA" "Frist24"
pass_directories_rapidtide "ME-ICA" "AROMA" "+CSF+WM"
pass_directories_rapidtide "ME-ICA" "FIX" "Frist24"
pass_directories_rapidtide "ME-ICA" "FIX" "+CSF+WM"

pass_directories_rapidtide "NO_ME-ICA" "NO_AROMA_or_FIX" "Frist24" 
pass_directories_rapidtide "NO_ME-ICA" "NO_AROMA_or_FIX" "+CSF+WM"
pass_directories_rapidtide "NO_ME-ICA" "AROMA" "Frist24"
pass_directories_rapidtide "NO_ME-ICA" "AROMA" "+CSF+WM"
pass_directories_rapidtide "NO_ME-ICA" "FIX" "Frist24"
pass_directories_rapidtide "NO_ME-ICA" "FIX" "+CSF+WM"
