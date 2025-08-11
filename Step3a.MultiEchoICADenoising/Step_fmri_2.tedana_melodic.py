import pandas as pd
pd.set_option('display.max_rows', None)
pd.set_option('display.max_columns', None)
pd.set_option('display.width', None)
pd.set_option('display.max_colwidth', None)
import nibabel as nib
import glob
import numpy as np
from tedana.utils import make_adaptive_mask
import tedana.utils as tdu
import subprocess
from tedana import workflows
import json
import os
import re
from nilearn import image
import tedana.io
import sys
import argparse
from multiprocessing import Pool

# Use argparse to pass arguments identify where bids and fmriprep info is information
parser = argparse.ArgumentParser(
    description='Give me a path to your fmriprep output and number of cores to run')
parser.add_argument('--task', default=None, type=str, help="This is the task name (e.g. rest)")
parser.add_argument('--mcflirt_doc', default=None, type=str, help="mcflirt_doc")
parser.add_argument('--subj_id', default=None, type=int, help="Subj number")
parser.add_argument('--out_dir', default=None, type=str, help="out_dir for tedana and aroma")
parser.add_argument('--echotimes', default=None, type=str, help="echotimes")
parser.add_argument('--echofiles', default=None, type=str, help="echo files")
parser.add_argument('--mask', default=None, type=str, help="prep mask")
parser.add_argument('--melodic_template', default=None, type=str, help="prep mask")


args = parser.parse_args()
mask = args.mask
task = args.task
subj_id = args.subj_id
mcflirt_doc = args.mcflirt_doc
out_dir = args.out_dir
melodic_template = args.melodic_template
echofiles = args.echofiles.split(',')
echotimes = [float(value) for value in args.echotimes.split(',')]

#Prepare optcom args
out_dir_optcom = os.path.join(os.path.abspath(os.path.dirname(out_dir)), "tedana_optcom", "sub-%s" % subj_id)

###########################
## Tedana optcom ###
if os.path.isfile(os.path.join(out_dir_optcom, "sub-%s_task-rest-Native_desc-optcom_bold.nii.gz" % subj_id)):
    print("Tedana optcom has already been run; proceeding to AROMA")
else:
    print("Running tedana optcom")
    os.makedirs(out_dir_optcom, exist_ok=True)
    os.chdir(out_dir_optcom)
    print("Running tedana optcom")
    workflows.t2smap_workflow(
            echofiles,
            echotimes,
            out_dir=out_dir_optcom,
            prefix="sub-%s_task-%s-Native" % (subj_id, task),
            fittype="curvefit",
            mask=mask
    )

#####################################################################################
## MELODIC section ###
optcom_non_denoised = os.path.join(out_dir_optcom, f"sub-{subj_id}_task-rest-Native_desc-optcom_bold.nii.gz")

#Apply some smoothing to the optcom - use 3mm kernel - needed for MELODIC and AROMA
optcom_img_loaded = nib.load(optcom_non_denoised)
smooth_optcom_img = image.smooth_img(optcom_img_loaded, 3.0)
smooth_optcom_non_denoised = os.path.join(out_dir_optcom, f"sub-{subj_id}_task-rest-Native_desc-optcom_bold_3mm_smooth.nii.gz")
nib.save(smooth_optcom_img, smooth_optcom_non_denoised)



#Change to where .fsf file is located, and make a copy for the subject
os.chdir(out_dir)
temp_file = f"sub-{subj_id}_tmp_melodic_combined.fsf"
os.system(f"cp {melodic_template} {temp_file}")

#Read the tmp file
with open(temp_file, 'r') as file:
    data = file.read()

data = data.replace("SUBX", f"sub-{subj_id}")

with open(temp_file, 'w') as file:
    file.write(data)

#Run melodic
out_dir_melodic = os.path.join(os.path.abspath(os.path.dirname(out_dir)), "melodic", "sub-%s.ica" % subj_id, 'filtered_func_data.ica')
if os.path.isdir(out_dir_melodic):
    print('Melodic already run')
else:
    print('Running Melodic')
    melodic_command = ['feat', f'sub-{subj_id}_tmp_melodic_combined.fsf']
    subprocess.run(melodic_command)



#Run AROMA

out_dir_aroma = os.path.join(os.path.abspath(os.path.dirname(out_dir)), "aroma", "sub-%s" % subj_id)
code_dir = "/home/tconstab1/kg98_scratch/Toby/python_venv/lib/python3.9/site-packages/ICA-AROMA"

if os.path.isdir(out_dir_aroma):
    print(f"AROMA has already run for sub-%s (in {out_dir_aroma}); proceeding to running Tedana using the melodic mix matrix" % (subj_id))
else:
    os.makedirs(out_dir_aroma, exist_ok=True)
    affmat = os.path.join(os.path.abspath(os.path.dirname(out_dir_melodic)), "reg", "sub-%s" % subj_id)
    print("AROMA WILL EXECUTE WITH THE FOLLOWING FILES:")
    print("3mm smooth optcom_non_denoised by tedana:", smooth_optcom_non_denoised)
    print("melodic direc", out_dir_melodic)
    print("mask", mask)
    print("mcflirt doc:", mcflirt_doc)
    print("Results will be stored in:", out_dir_aroma)

    script_cmd = f"python {code_dir}/ICA_AROMA.py -in {smooth_optcom_non_denoised} -out {out_dir_aroma} -m {mask} -mc {mcflirt_doc} -md {out_dir_melodic} -overwrite"
    subprocess.run(script_cmd, shell=True)


#####################################################################################
## Tedana with AROMA mix-matrix ###

out_dir_tedana_mix = os.path.join(os.path.abspath(os.path.dirname(out_dir)), "tedana_melodic_mix", "sub-%s" % subj_id)
t2star = os.path.join(out_dir_optcom, "sub-%s_task-%s-Native_T2starmap.nii.gz" % (subj_id, task))

#Load AROMA mix matrix
mixmat_melodic_path = os.path.join(out_dir_melodic,"melodic_mix")
mixmat_melodic = pd.read_csv(mixmat_melodic_path, header=None, delim_whitespace=True)

#Then save the mixmat as a tsv as Tedana does. This will save with a header - which is necessary for Tedana (it reads the mix file automatically assuming a header). 
column_prefix = 'ICA_'
mixmat_melodic.columns = [f'{column_prefix}{i:02d}' for i in range(len(mixmat_melodic.columns))]

mixmat_melodic.to_csv(
    os.path.join(out_dir, "aroma/sub-%s" % (subj_id), "melodic.ica/melodic_mix.tsv"),
    sep='\t',  # Specify the tab as the delimiter for TSV
    index=False,
    header=True  # Include column headers in the file
)

#Now save the path for the tsv - and feed to Tedana
mixmat_melodic_tsv = os.path.join(out_dir, "aroma", "sub-%s" % (subj_id), "melodic.ica", "melodic_mix.tsv")

if not glob.glob(os.path.join(out_dir_tedana_mix, "*denoised*gz")):
    print("Tedana is running with AROMA mixmat")
    os.makedirs(out_dir_tedana_mix, exist_ok=True)
    workflows.tedana_workflow(
            echofiles,
            echotimes,
            out_dir=out_dir_tedana_mix,
            overwrite=True,
            prefix="sub-%s_task-%s-Native" % (subj_id, task),
            t2smap=t2star,
            mixm=mixmat_melodic_tsv,
            fittype="curvefit",
            tedpca="kic",
            verbose=True,
            gscontrol=None,
            debug=True,
            mask=mask
    )

print('FINSIHED TEDANA, MELODIC, AROMA!')


