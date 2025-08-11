#!/bin/env bash

#SBATCH --job-name=ME_AROMA
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem-per-cpu=12G
#SBATCH --time=24:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
#SBATCH --array=1-8

# Assign input args
SUBJECT_LIST="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt"

s=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ${SUBJECT_LIST})
echo -e "\t\t\t --------------------------- "
echo -e "\t\t\t ----- ${SLURM_ARRAY_TASK_ID} ${s} ----- "
echo -e "\t\t\t --------------------------- \n"

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step1.fMRIPrep_Tedana_MELODIC

sh Step3.FDCALC.sh $s
sh Step3a.Multiecho.Step_fmri_3_ME_ICA_NO_AROMA.ConfoundRegression.sh $s
sh Step3b.Multiecho.Step_fmri_3_NO_ME_ICA_NO_AROMA.ConfoundRegression.sh $s
sh Step3c.Multiecho.Step_fmri_3_NO_ME_ICA_WITH_AROMA.ConfoundRegression.sh $s
sh Step3d.Multiecho.Step_fmri_3_ME_ICA_AROMA.ConfoundRegression.sh $s
sh Step3e.Multiecho.Step_fmri_3_NO_ME_ICA_FIX.ConfoundRegression.sh $s
sh Step3f.Multiecho.Step_fmri_3_ME_ICA_FIX.ConfoundRegression.sh $s
sh Step4.Multiecho.Step_fmri_4_RIPTIDE_ALONE.ConfoundRegression.sh $s

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices

sh Chapter3Step1.Execute_Generate_Pipeline_efficacy_indices_1.subjectwise.sh $s

