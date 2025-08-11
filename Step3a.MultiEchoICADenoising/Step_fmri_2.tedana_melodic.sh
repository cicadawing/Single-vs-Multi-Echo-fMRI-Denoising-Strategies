#!/bin/env bash

#SBATCH --job-name=tedana
#SBATCH --account=kg98
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem-per-cpu=12G
#SBATCH --time=03:30:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98
#SBATCH --array=1-X

#Script will run tedana/melodic/aroma/fix for multi-echo data
# Assign input args
SUBJECT_LIST="/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/subjlist.txt"

s=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ${SUBJECT_LIST})
echo -e "\t\t\t --------------------------- "
echo -e "\t\t\t ----- ${SLURM_ARRAY_TASK_ID} ${s} ----- "
echo -e "\t\t\t --------------------------- \n"

echo "Processing sub-${s}"

code_dir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace # path to .py
source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate # path to python venv
task=rest

out_dir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/tedana_melodic/
echotimes=0.0126,0.02923,0.04586,0.06249
echofiles=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/sub-${s}/func/sub-${s}_task-${task}_dir-RL_echo-1_desc-preproc_bold.nii.gz,/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/sub-${s}/func/sub-${s}_task-${task}_dir-RL_echo-2_desc-preproc_bold.nii.gz,/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/sub-${s}/func/sub-${s}_task-${task}_dir-RL_echo-3_desc-preproc_bold.nii.gz,/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/sub-${s}/func/sub-${s}_task-${task}_dir-RL_echo-4_desc-preproc_bold.nii.gz
mask=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/${task}/sub-${s}/func/sub-${s}_task-${task}_dir-RL_desc-brain_mask.nii.gz

#Prepare melodic - I already ran with a GUI to create a melodic template below
fmriprep=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
highres_T1w=${fmriprep}/sub-${s}/anat/sub-${s}_desc-preproc_T1w.nii.gz
struc_brain_mask=${fmriprep}/sub-${s}/anat/sub-${s}_desc-brain_mask.nii.gz

module purge
module load fsl
fslmaths ${highres_T1w} -mas ${struc_brain_mask} ${fmriprep}/sub-${s}/anat/sub-${s}_desc-preproc_T1w_brain.nii.gz
struc_to_func_transform=${fmriprep}/sub-${s}/func/sub-${s}_task-rest_dir-RL_from-T1w_to-scanner_mode-image_xfm.txt
melodic_template=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic_combined.fsf

#In the feat file - I give the highres boldref (given it is multiband), a skullstrip T1 (stripped with fmriprep mask), and at the end of the file, I have given the subject's alt fmri brain mask + initial fmri to T1 transform - this visibly assists performance (but isn't avail thru GUI)

#Prepare the file for FIX
mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)

python ${code_dir}/Step_fmri_2.tedana_melodic.py --task ${task} --subj_id ${s} --out_dir ${out_dir} --mcflirt_doc ${mcflirt_doc} --echotimes ${echotimes} --echofiles ${echofiles} --mask ${mask} --melodic_template ${melodic_template}


if [ ! -d /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-${s}.ica/mc ]; then
	cd /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-${s}.ica
	mkdir mc
    cp $mcflirt_doc /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-${s}.ica/mc/prefiltered_func_data_mcf.par
fi

#Run FIX using a threshold of 40 (best result)
module purge
module load R
module load matlab/r2019b
module load fsl

export R_LIBS="/home/tconstab1/R/x86_64-pc-linux-gnu-library/FIX"
training=${out_dir}fix/ME-FIX.RData

sh /fs03/kg98/Kane/utils/fix/fix -c ${out_dir}melodic/sub-${s}.ica $training 40

#Now, AROMA and FIX were trained on smoothed data. Lets regress bad components from the non-smooth data
mixmatrix=${out_dir}melodic/sub-${s}.ica/filtered_func_data.ica/melodic_mix
optcom_img=${out_dir}tedana_optcom/sub-${s}/sub-${s}_task-rest-Native_desc-optcom_bold.nii.gz
aroma_noise_freqs=${out_dir}aroma/sub-${s}/classified_motion_ICs.txt
aroma_noise_freqs_array=$(cat "$aroma_noise_freqs")
#Create a fix noise freqs file
tail -n 1 ${out_dir}melodic/sub-${s}.ica/fix4melview_ME-FIX_thr40.txt | sed 's/\[\|\]//g' >> ${out_dir}melodic/sub-${s}.ica/components_rejected_fix.txt
fix_noise_freqs=${out_dir}melodic/sub-${s}.ica/components_rejected_fix.txt
fix_noise_freqs_array=$(cat "$fix_noise_freqs")

fsl_regfilt -i ${optcom_img} -d ${mixmatrix} -o ${out_dir}aroma/sub-${s}/AROMA_denoised_func_data_nonaggr_nonsmooth.nii.gz -f ${aroma_noise_freqs_array}
fsl_regfilt -i ${optcom_img} -d ${mixmatrix} -o ${out_dir}melodic/sub-${s}.ica/FIX_denoised_func_data_nonaggr_nonsmooth.nii.gz -f "${fix_noise_freqs_array[@]}"

#Now start applying the joint ICA denoising
cd ${out_dir}tedana_aroma_fix_rejected
mkdir sub-${s}
cd sub-${s}
file=${out_dir}tedana_melodic_mix/sub-${s}/sub-${s}_task-${task}-Native_desc-ICA_status_table.tsv
ic_list=()
max_ic_number=0
#Generate a list of the BAD components in the tedana status file. Start index=0 for tedana, and 1 for melodic - so we will add 1
while IFS=$'\t' read -r -a components; do
    		last_index=$(( ${#components[@]} - 1 ))
    		if [[ "${components[last_index]}" == "rejected" ]]; then
        			ic_number=$(echo "${components[0]}" | grep -oP 'ICA_\K\d+' | sed 's/^0*//')  # Remove zero padding
        			ic_list+=( $((ic_number + 1)) )  # Non zero-padded index starting at 1
        			if ((ic_number > max_ic_number)); then
            				max_ic_number=$((ic_number + 1))
        			fi
    		fi
done < "$file"

#Good idea to look at what number of ICs tedana extracted
echo "Maximum IC number: $max_ic_number"

result=$(IFS=", "; echo "${ic_list[*]}")
echo $result > components_rejected_tedana.txt

tedana_rejected=components_rejected_tedana.txt
aroma_rejected=${out_dir}aroma/sub-${s}/classified_motion_ICs.txt
fix_rejected=${fix_noise_freqs}
rejected_tedana_aroma_fix=tedana_aroma_fix_rejected.txt
rejected_tedana_fix=tedana_fix_rejected.txt

# Read the rejected components from tedana and aroma
tedana_rejected_array=$(tr ',' '\n' < "$tedana_rejected")
aroma_rejected_array=$(tr ',' '\n' < "$aroma_rejected")
fix_rejected_array=$(tr ',' '\n' < "$fix_rejected")

#Compare and contrast
common_tedana_aroma=$(echo -e "$tedana_rejected_array\n$aroma_rejected_array" | sort | uniq -d | tr '\n' '	')
in_tedana_not_aroma=$(comm -23 <(echo "$tedana_rejected_array" | sort) <(echo "$aroma_rejected_array" | sort) | tr '\n' ',')
in_aroma_not_tedana=$(comm -23 <(echo "$aroma_rejected_array" | sort) <(echo "$tedana_rejected_array" | sort) | tr '\n' ',')
common_tedana_fix=$(echo -e "$tedana_rejected_array\n$fix_rejected_array" | sort | uniq -d | tr '\n' ',')
in_tedana_not_fix=$(comm -23 <(echo "$tedana_rejected_array" | sort) <(echo "$fix_rejected_array" | sort) | tr '\n' ',')
in_fix_not_tedana=$(comm -23 <(echo "$fix_rejected_array" | sort) <(echo "$tedana_rejected_array" | sort) | tr '\n' ',')
common_fix_aroma=$(echo -e "$fix_rejected_array\n$aroma_rejected_array" | sort | uniq -d | tr '\n' ',')
in_fix_not_aroma=$(comm -23 <(echo "$fix_rejected_array" | sort) <(echo "$aroma_rejected_array" | sort) | tr '\n' ',')
in_aroma_not_fix=$(comm -23 <(echo "$aroma_rejected_array" | sort) <(echo "$fix_rejected_array" | sort) | tr '\n' ',')
combined_tedana_aroma=$(echo -e "$tedana_rejected_array\n$aroma_rejected_array" | tr ' ' '\n' | sort -n | uniq | tr '\n' ',' | sed 's/,$//')
combined_tedana_fix=$(echo -e "$tedana_rejected_array\n$fix_rejected_array" | tr ' ' '\n' | sort -n | uniq | tr '\n' ',' | sed 's/,$//')
combined_fix_aroma=$(echo -e "$fix_rejected_array\n$aroma_rejected_array" | tr ' ' '\n' | sort -n | uniq | tr '\n' ',' | sed 's/,$//')


# Remove trailing comma from the above arrays
common_tedana_aroma=$(echo "$common_tedana_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_tedana_not_aroma=$(echo "$in_tedana_not_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_aroma_not_tedana=$(echo "$in_aroma_not_tedana" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
common_tedana_fix=$(echo "$common_tedana_fix" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_tedana_not_fix=$(echo "$in_tedana_not_fix" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_fix_not_tedana=$(echo "$in_fix_not_tedana" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
common_fix_aroma=$(echo "$common_fix_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_fix_not_aroma=$(echo "$in_fix_not_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
in_aroma_not_fix=$(echo "$in_aroma_not_fix" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
combined_tedana_aroma=$(echo "$combined_tedana_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
combined_tedana_fix=$(echo "$combined_tedana_fix" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')
combined_fix_aroma=$(echo "$combined_fix_aroma" | tr ',' '\n' | sort -u | tr '\n' ',' | sed 's/,$//')


#Express as %
common_tedana_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$common_tedana_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_tedana_not_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$in_tedana_not_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_aroma_not_tedana_percent=$(awk "BEGIN {print 100 * $(echo "$in_aroma_not_tedana" | tr ',' '\n' | wc -l) / $max_ic_number}")
common_tedana_fix_percent=$(awk "BEGIN {print 100 * $(echo "$common_tedana_fix" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_tedana_not_fix_percent=$(awk "BEGIN {print 100 * $(echo "$in_tedana_not_fix" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_fix_not_tedana_percent=$(awk "BEGIN {print 100 * $(echo "$in_fix_not_tedana" | tr ',' '\n' | wc -l) / $max_ic_number}")
common_fix_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$common_fix_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_fix_not_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$in_fix_not_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
in_aroma_not_fix_percent=$(awk "BEGIN {print 100 * $(echo "$in_aroma_not_fix" | tr ',' '\n' | wc -l) / $max_ic_number}")
combined_tedana_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$combined_tedana_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
combined_tedana_fix_percent=$(awk "BEGIN {print 100 * $(echo "$combined_tedana_fix" | tr ',' '\n' | wc -l) / $max_ic_number}")
combined_fix_aroma_percent=$(awk "BEGIN {print 100 * $(echo "$combined_fix_aroma" | tr ',' '\n' | wc -l) / $max_ic_number}")
tedana_only=$(awk "BEGIN {print 100 * $(echo "$tedana_rejected_array" | tr ',' '\n' | sort -u | wc -l) / $max_ic_number}")
aroma_only=$(awk "BEGIN {print 100 * $(echo "$aroma_rejected_array" | tr ',' '\n' | sort -u | wc -l) / $max_ic_number}")
fix_only=$(awk "BEGIN {print 100 * $(echo "$fix_rejected_array" | tr ',' '\n' | sort -u | wc -l) / $max_ic_number}")

#Save as a csv
{
    echo "sub_id,common_tedana_aroma_percent,in_tedana_not_aroma_percent,in_aroma_not_tedana_percent,common_tedana_fix_percent,in_tedana_not_fix_percent,in_fix_not_tedana_percent,common_fix_aroma_percent,in_fix_not_aroma_percent,in_aroma_not_fix_percent,combined_tedana_aroma_percent,combined_tedana_fix_percent,combined_fix_aroma_percent,tedana_only,aroma_only,fix_only"
    echo "sub-${s},$common_tedana_aroma_percent,$in_tedana_not_aroma_percent,$in_aroma_not_tedana_percent,$common_tedana_fix_percent,$in_tedana_not_fix_percent,$in_fix_not_tedana_percent,$common_fix_aroma_percent,$in_fix_not_aroma_percent,$in_aroma_not_fix_percent,$combined_tedana_aroma_percent,$combined_tedana_fix_percent,$combined_fix_aroma_percent,$tedana_only,$aroma_only,$fix_only"
} > sub-${s}_ICA_compare_contrast.csv


#Remove components rejected by Tedana and AROMA, and Tedana + FIX - for assessment on whether they can be merged
if [ ! -f "/sub-${s}_ICA-AROMA_Tedana_denoised.nii.gz" ]; then
		module purge
		module load fsl/6.0.4
		fsl_regfilt -i ${optcom_img} -d ${mixmatrix} -o sub-${s}_ICA-AROMA_Tedana_denoised.nii.gz -f ${combined_tedana_aroma}
		fsl_regfilt -i ${optcom_img} -d ${mixmatrix} -o sub-${s}_ICA-FIX_Tedana_denoised.nii.gz -f ${combined_tedana_fix}
fi
