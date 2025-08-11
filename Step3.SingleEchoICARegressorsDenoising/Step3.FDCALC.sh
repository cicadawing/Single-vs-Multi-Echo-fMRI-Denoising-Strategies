s=$1

module purge

fmriprepDir=/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest
censor_doc=${fmriprepDir}/sub-${s}/func/frames_to_remove.csv
filtered_fd=${fmriprepDir}/sub-${s}/func/filtered_fd.csv
fd_overall_metrics=${fmriprepDir}/sub-${s}/func/fd_overall_metrics.csv
remove_p=${fmriprepDir}/sub-${s}/func/REMOVE_PARTICIPANT.txt

module purge

code_dir='/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step1.fMRIPrep_AROMA_Confound_Regression' # path to .py
source /home/tconstab1/kg98_scratch/Toby/python_venv/bin/activate

python ${code_dir}/Step3.FDCALC.py --censor_doc_output ${censor_doc} --filtered_fd_doc_output ${filtered_fd} --orig_confounds_tsv ${fmriprepDir}/sub-${s}/func/sub-${s}_task-rest_dir-RL_desc-confounds_timeseries.tsv --remove_p $remove_p --fd_overall_metrics $fd_overall_metrics

