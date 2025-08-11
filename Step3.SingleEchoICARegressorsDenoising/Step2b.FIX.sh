#!/bin/env bash

s=$1
echo "Processing sub-${s}"

module purge
module load R
module load matlab/r2019b
module load fsl
export R_LIBS="/home/tconstab1/R/x86_64-pc-linux-gnu-library/FIX"

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC
fix_train_weights=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/TRAIN/SE_FIX.RData

mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)
mkdir /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/mc
cp $mcflirt_doc /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/mc/prefiltered_func_data_mcf.par

#Load fix
sh /fs03/kg98/Kane/utils/fix/fix -c ./sub-${s}.ica ${fix_train_weights} 40

#Create a fix noise freqs file
tail -n 1 ./sub-${s}.ica/fix4melview_SE_FIX_thr40.txt | sed 's/\[\|\]//g' >> ./sub-${s}.ica/components_rejected_fix.txt
fix_noise_freqs=./sub-${s}.ica/components_rejected_fix.txt
fix_noise_freqs_array=$(cat "$fix_noise_freqs")
orig_fmri=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/sub-${s}/func/sub-${s}_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz
brain_mask="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-brain_mask.nii.gz"
fsl_regfilt -i ${orig_fmri} -d ./sub-${s}.ica/filtered_func_data.ica/melodic_mix -o ./sub-${s}.ica/FIX_denoised_func_data_nonaggr_nonsmooth.nii.gz -f "${fix_noise_freqs_array[@]}" -m $brain_mask


