#!/bin/env bash

#SBATCH --job-name=train10fix
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=18
#SBATCH --mem-per-cpu=12G
#SBATCH --time=12:00:00
#SBATCH --mail-user=toby.constable@monash.edu
#SBATCH --mail-type=FAIL
#SBATCH --mail-type=END
#SBATCH --export=ALL
#SBATCH -A kg98


#Copy over mflirt
for sub in $(cat /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/melodic_training_subjects.txt); do
	mcflirt_doc=$(ls /home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/work/fmriprep_23_1_wf/mcflirt_sub-${s}.par 2>/dev/null)
	cd /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-${sub}.ica
	if [ ! -d ./mc ]; then
		mkdir mc
    	cp $mcflirt_doc /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-${sub}.ica/mc/prefiltered_func_data_mcf.par
	fi
done

module purge
module load R
module load matlab/r2019b
module load fsl/6.0.0

cd /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/fix

#R library has been preloaded with required extensions
export R_LIBS="/home/tconstab1/R/x86_64-pc-linux-gnu-library/FIX"
#Handy command for training: vglrun fsleyes -s melodic -ad filtered_func_data.ica/

sh /fs03/kg98/Kane/utils/fix/fix -t SE_FIX -l  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-10.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-13.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-14.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-15.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-17.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-18.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-25.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-33.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-35.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-100.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-101.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-103.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-104.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-105.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-114.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-115.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-121.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-122.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-123.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/MELODIC/sub-131.ica
