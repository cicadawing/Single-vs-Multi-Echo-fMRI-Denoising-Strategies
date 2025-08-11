#!/bin/env bash
#SBATCH --job-name=ME_Step2
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=15
#SBATCH --mem-per-cpu=14G
#SBATCH --time=30:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98

fmriprep=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
code_dir="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices" # path to .py
source "/home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate" # path to python venv
OutputPath="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho"

directory_regressions_list=(
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/NO_AROMA_or_FIX/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/AROMA/Frist24/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/AROMA/+CSF+WM/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/FIX/Frist24/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/FIX/+CSF+WM/'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/NO_ME-ICA/FIX/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/NO_AROMA_or_FIX/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/AROMA/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/AROMA/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/RIPTIDE/+CSF+WM')

PipelineNames=(
"ME:MP+OC+24P"
"ME:MP+OC+24P+8P"
"ME:MP+OC+24P+8P+GMSR"
"ME:MP+OC+24P+RIPTiDe"
"ME:MP+OC+24P+8P+RIPTiDe"
"ME:MP+OC+ICAAROMA+24P"
"ME:MP+OC+ICAAROMA+24P+8P"
"ME:MP+OC+ICAAROMA+24P+8P+GMSR"
"ME:MP+OC+ICAAROMA+24P+RIPTiDe"
"ME:MP+OC+ICAAROMA+24P+8P+RIPTiDe"
"ME:MP+OC+ICAFIX+24P"
"ME:MP+OC+ICAFIX+24P+8P"
"ME:MP+OC+ICAFIX+24P+8P+GMSR"
"ME:MP+OC+ICAFIX+24P+RIPTiDe"
"ME:MP+OC+ICAFIX+24P+8P+RIPTiDe"
"ME:MP+OC+MEICA+24P"
"ME:MP+OC+MEICA+24P+8P"
"ME:MP+OC+MEICA+24P+8P+GMSR"
"ME:MP+OC+MEICA+24P+RIPTiDe"
"ME:MP+OC+MEICA+24P+8P+RIPTiDe"
"ME:MP+OC+MEICA+ICAAROMA+24P"
"ME:MP+OC+MEICA+ICAAROMA+24P+8P"
"ME:MP+OC+MEICA+ICAAROMA+24P+8P+GMSR"
"ME:MP+OC+MEICA+ICAAROMA+24P+RIPTiDe"
"ME:MP+OC+MEICA+ICAAROMA+24P+8P+RIPTiDe"
"ME:MP+OC+MEICA+ICAFIX+24P"
"ME:MP+OC+MEICA+ICAFIX+24P+8P"
"ME:MP+OC+MEICA+ICAFIX+24P+8P+GMSR"
"ME:MP+OC+MEICA+ICAFIX+24P+RIPTiDe"
"ME:MP+OC+MEICA+ICAFIX+24P+8P+RIPTiDe")

#if [[ ! -f flattened_euclidean_dist_matrix.csv ]]; then
#	python Step2a.EuclideanDistanceMatrix.py
#	python Step2a.EuclideanDistanceMatrix_TIAN.py --tian_schae_atlas_nimg /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_MNI152NLin6Asym_1mm.nii.gz --tian_schae_atlas_labels /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/TianSubcortex/Tian_Atlases/Schaefer2018_400Parcels_7Networks_order_Tian_Subcortex_S2_label.txt
#fi


directory_regrs_forpyr=$(IFS=,; echo "${directory_regressions_list[*]}")
pipelines_forpy=$(IFS=,; echo "${PipelineNames[*]}")
cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices
python "${code_dir}/Step2.Generate_Pipeline_Efficacy_Indices_groupwise_comparing_pipelines_raincloud.py" \
    --step2direc /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices \
    --OutputPath "${OutputPath}" \
    --PipelineNames "${pipelines_forpy}" \
    --directory_regressions_list "${directory_regrs_forpyr}" \
    --subject_list /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/subjects_clean_list.txt \
    --fmriprepdirec $fmriprep




