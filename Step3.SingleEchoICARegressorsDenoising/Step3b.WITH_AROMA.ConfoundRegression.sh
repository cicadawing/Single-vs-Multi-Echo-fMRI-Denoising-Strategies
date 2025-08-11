#!/bin/env bash
s=$1

if [ ! -f /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Confounds/sub-${s}/merged_csf_wm_gm_confounds.csv ]; then

fmriprepDir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
#NATIVE SPACE MAPS ONLY
wm_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/*best*WM*
csf_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/*best*CSF*
gm_probability_map=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/ResampleT1TisseuMaskstoNative/sub-${s}/sub-${s}_label-GM_probseg_Native.nii.gz
brain_mask=${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-brain_mask.nii.gz
input_file_aroma=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RUN-AROMA/sub-${s}/ICA_AROMA/nonsmooth_denoised_func_data_nonaggr.nii.gz
anat_file_no_aroma=${fmriprepDir}/sub-${s}/anat/sub-${s}_desc-preproc_T1w.nii.gz

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA
mkdir -p Confounds/sub-${s}

confounds_output=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Confounds/sub-${s}

module purge
module load fsl/6.0.4

#Apply the masks to get average signals
fslmeants -i $input_file_aroma -m ${csf_probability_map} -o ${confounds_output}/sub-${s}_average_csf_signal.txt
fslmeants -i $input_file_aroma -m ${wm_probability_map} -o ${confounds_output}/sub-${s}_average_wm_signal.txt
fslmeants -i $input_file_aroma -m ${gm_probability_map} -o ${confounds_output}/sub-${s}_average_gm_signal.txt

#Join the confounds info into 1) wm +csf (for wm+csf-gsr stream), and 2) wm + csf + gsr (for 2nd stream) in python

code_dir='/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression' # path to .py
source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate

#Join the confounds info into 1) wm +csf (for wm+csf-gsr stream), and 2) wm + csf + gsr (for 2nd stream) in python
cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM
mkdir sub-${s}

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/+GM
mkdir sub-${s}

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Frist24
mkdir sub-${s}

csf_wm_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/sub-${s}
csf_wm_gm_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/+GM/sub-${s}
frist24_stream=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Frist24/sub-${s}

code_dir='/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression' # path to .py
source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate

excess_headmot_frames=${fmriprepDir}/sub-${s}/func/frames_to_remove.csv

python ${code_dir}/Step3.RegressionParamsGenerator.py --excess_headmot_frames $excess_headmot_frames --output_loc ${confounds_output} --fmriprep_confounds_file ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-confounds_timeseries.tsv  --eroded_csf_average ${confounds_output}/sub-${s}_average_csf_signal.txt --eroded_wm_average ${confounds_output}/sub-${s}_average_wm_signal.txt --eroded_gm_average ${confounds_output}/sub-${s}_average_gm_signal.txt --input_fmri $input_file_aroma --two_P $csf_wm_stream --two_P_GMSR $csf_wm_gm_stream --subject_number ${s} --brain_mask $brain_mask --frist24 $frist24_stream

fi
