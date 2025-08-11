module load fsl
output_file="subjects_unsuccessfully_run.txt"

# Start with a clean output file
> "$output_file"

for subject_number in sub-*; do
    if [ -d "./${subject_number}" ]; then
        # Remove "sub-" prefix for consistency
        subject_number_clean=${subject_number#sub-}
        
        # Check for crash logs
        if [ -f ./${subject_number}/log/*/crash* ]; then
            echo "${subject_number_clean}" >> "$output_file"
        fi

        # Check for exclusion file
        if [ -f ./${subject_number}/func/REMOVE_PARTICIPANT.txt ]; then
            echo "${subject_number_clean}" >> "$output_file"
        fi

        # Check for incorrect number of volumes
        vols=$(fslval ./${subject_number}/func/sub-${subject_number_clean}_task-rest_dir-RL_echo-2_desc-preproc_bold.nii.gz dim4)
        if [ "$vols" -ne 767 ]; then
            echo "${subject_number_clean}" >> "$output_file"
        fi
    fi
done

# Remove duplicates and sort the file
sort -u "$output_file" -o "$output_file"

# Output results
echo "Unsuccessfully run subjects saved to $output_file"





