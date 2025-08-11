#!/bin/env bash

#SBATCH --job-name=IQMs
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=12
#SBATCH --mem-per-cpu=14G
#SBATCH --time=24:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
#SBATCH --array=1-X

# Assign input args
SUBJECT_LIST=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt

s=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ${SUBJECT_LIST})
echo -e "\t\t\t --------------------------- "
echo -e "\t\t\t ----- ${SLURM_ARRAY_TASK_ID} ${s} ----- "
echo -e "\t\t\t --------------------------- \n"

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression

sh Step.Initial_1_Melodic.sh $s
sh Step2a.AROMA.sh $s
sh Step2b.FIX.sh $s
sh Step3.FDCALC.sh $s
sh Step3a.NO_AROMA.ConfoundRegression.sh $s
sh Step3b.WITH_AROMA.ConfoundRegression.sh $s
sh Step3c.FIX_ConfoundRegression.sh $s
sh Step4.RIPTIDE_ALONE.ConfoundRegression.sh $s

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices

sh Step1.Execute_Generate_Pipeline_efficacy_indices_1.subjectwise.sh $s

