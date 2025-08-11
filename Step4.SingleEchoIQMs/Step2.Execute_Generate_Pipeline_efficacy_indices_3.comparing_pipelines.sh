#!/bin/env bash
#SBATCH --job-name=SE_Step2
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=25
#SBATCH --mem-per-cpu=16G
#SBATCH --time=15:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98

fmriprep=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
code_dir="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices" # path to .py
source "/home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate" # path to python venv
OutputPath="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho"
directory_regressions_list=(
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/Frist24/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Frist24/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/Frist24/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/+CSF+WM/')
PipelineNames=('SE:MP+24P'
'SE:MP+24P+2P'
'SE:MP+24P+2P+GMSR'
'SE:MP+24P+RIPTiDe'
'SE:MP+24P+2P+RIPTiDe'
'SE:MP+ICAAROMA+24P'
'SE:MP+ICAAROMA+24P+2P'
'SE:MP+ICAAROMA+24P+2P+GMSR'
'SE:MP+ICAAROMA+24P+RIPTiDe'
'SE:MP+ICAAROMA+24P+2P+RIPTiDe'
'SE:MP+ICAFIX+24P'
'SE:MP+ICAFIX+24P+2P'
'SE:MP+ICAFIX+24P+2P+GMSR'
'SE:MP+ICAFIX+24P+RIPTiDe'
'SE:MP+ICAFIX+24P+2P+RIPTiDe')


directory_regrs_forpyr=$(IFS=,; echo "${directory_regressions_list[*]}")
pipelines_forpy=$(IFS=,; echo "${PipelineNames[*]}")
cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices
python "${code_dir}/Step2.Generate_Pipeline_Efficacy_Indices_groupwise_comparing_pipelines_raincloud.py" \
    --step2direc "${OutputPath}"/CODE_STEPS/Step2.Generate_Indices \
    --OutputPath "${OutputPath}" \
    --PipelineNames "${pipelines_forpy}" \
    --directory_regressions_list "${directory_regrs_forpyr}" \
    --subject_list /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/clean_subjects_list.txt \
    --fmriprepdirec $fmriprep


