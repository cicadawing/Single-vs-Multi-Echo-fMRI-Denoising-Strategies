#!/bin/env bash

SubjectList=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/410_clean_subjects_list.txt
PipelineLocs=(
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
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/ME-ICA/FIX/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/NO_AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/AROMA/RIPTIDE/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/+CSF+WM/+GM'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/Frist24'
'/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/FIX/RIPTIDE/+CSF+WM'
)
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
"ME:MP+OC+MEICA+ICAFIX+24P+8P+RIPTiDe"
'SE:MP+24P'
'SE:MP+24P+8P'
'SE:MP+24P+8P+GMSR'
'SE:MP+24P+RIPTiDe'
'SE:MP+24P+8P+RIPTiDe'
'SE:MP+ICAAROMA+24P'
'SE:MP+ICAAROMA+24P+8P'
'SE:MP+ICAAROMA+24P+8P+GMSR'
'SE:MP+ICAAROMA+24P+RIPTiDe'
'SE:MP+ICAAROMA+24P+8P+RIPTiDe'
'SE:MP+ICAFIX+24P'
'SE:MP+ICAFIX+24P+8P'
'SE:MP+ICAFIX+24P+8P+GMSR'
'SE:MP+ICAFIX+24P+RIPTiDe'
'SE:MP+ICAFIX+24P+8P+RIPTiDe'
)

cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step3.BehaviourPrediction
module load matlab

for ((i=0; i<${#PipelineLocs[@]}; i++)); do
  for censorstatus in 'censored' 'NOT_censored'; do
    FCMat="${PipelineLocs[i]}/${PipelineNames[i]}_${censorstatus}_group_fc.csv"
    
    if [ "$censorstatus" = "NOT_censored" ]; then
      Pipeline="${PipelineNames[i]}+SR"
    else
      Pipeline="${PipelineNames[i]}"
    fi

    echo "Running KRRs for ${Pipeline}; FC mat in ${FCMat} "

    # Create the script with SLURM header and MATLAB command
    cat <<EOT > DO_${Pipeline}_KRR.sh
#!/bin/env bash
#SBATCH --job-name=${Pipeline}_KRR
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem-per-cpu=14G
#SBATCH --time=4:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
module load matlab/r2022b
matlab -nodisplay -r "Step1KRR_Run('${Pipeline}','${FCMat}'); exit;"
EOT

    echo "Script DO_${Pipeline}_KRR.sh created for ${Pipeline}!"
  done
done


    	
