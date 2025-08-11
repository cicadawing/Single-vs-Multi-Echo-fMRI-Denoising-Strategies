#!/bin/env bash
s=$1

module load fsl/6.0.1
#Spatial smoothing PRIOR TO MELODIC
#Create a dummy melodic file
#NOW run MELODIC
#run fsl FEAT thru GUI for one sject - incl brain extraction - set everything else to 0 - run melodic thru FEAT for a single sject. You are then given a .fsf file - replace the sject name for that file {s} - group or individual level though? ONLY individual - FEAT first level anaylsis FTW 

fmriprep=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
highres_T1w=${fmriprep}/sub-${s}/anat/sub-${s}_desc-preproc_T1w.nii.gz
brain_mask=${fmriprep}/sub-${s}/anat/sub-${s}_desc-brain_mask.nii.gz

#Melodic needs a skull extracted img
fslmaths ${highres_T1w} -mas ${brain_mask} ${fmriprep}/sub-${s}/anat/sub-${s}_desc-preproc_T1w_brain

#Melodic also needs spatial smoothing
# See https://kathleenhupfeld.com/how-to-smooth-imagesub-in-fsl-itsub-different-from-spm/
# Smoothing code 
# fslmaths <input image> -s <smoothing sigma> <output image>
# FWHM = sigma*sqrt(8*ln(2))
# This basically means, FWHM = sigma*2.354
# 3mm smoothing, SO
# 3 = sigma*2.354
# So sigma = 1.2744

nonsmoothed_second_echo=${fmriprep}/sub-${s}/func/sub-${s}_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz
smoothed_second_echo=${fmriprep}/sub-${s}/func/sub-${s}_task-rest_dir-RL_echo-2_desc-preproc_bold_3mm_smooth.nii.gz

fslmaths $nonsmoothed_second_echo -s 1.2744 ${smoothed_second_echo}

mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression

# Do melodic for tedana optcom
design_file_echo2=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression/Step.Initial_Melodic.fsf

cp ${design_file_echo2} sub-${s}_tmp_melodic_echo2.fsf
sed -i "s/SUBX/sub-${s}/g" sub-${s}_tmp_melodic_echo2.fsf

if [ -f /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/filtered_func_data.nii.gz ]; then
    mv /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/ /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/TMP
fi

feat sub-${s}_tmp_melodic_echo2.fsf
#Prepare the file for FIX
mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)

if [ ! -d /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/mc ]; then
	cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica
	mkdir mc
    cp $mcflirt_doc /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-${s}.ica/mc/prefiltered_func_data_mcf.par
fi



#In the feat file - I give the highres boldref (given it is multiband), a skullstrip T1 (stripped with fmriprep mask), and at the end of the file, I have given the subject's alt fmri brain mask + initial fmri to T1 transform - this visibly assists performance (but isn't avail thru GUI)

