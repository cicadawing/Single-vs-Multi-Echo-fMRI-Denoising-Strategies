#!/bin/env bash

#SBATCH --job-name=train10fix_MULTIECHO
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

export R_LIBS="/home/tconstab1/R/x86_64-pc-linux-gnu-library/FIX"

sh /fs03/kg98/Kane/utils/fix/fix -t ME-FIX -l  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-10.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-13.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-14.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-15.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-17.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-18.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-25.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-33.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-35.ica /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-100.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-101.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-103.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-104.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-105.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-114.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-115.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-121.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-122.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-123.ica  /fs03/kg98/Toby/WHOLEMBBP/workspace/derivatives/fmriPREP_pepolar/rest/tedana_melodic/melodic/sub-131.ica


