import os
import subprocess
import nilearn
from nilearn import image as nimg
from sklearn.preprocessing import StandardScaler
from nilearn import plotting as nplot
from nilearn.maskers import NiftiMasker
import nibabel as nib
import argparse
import pandas as pd
import numpy as np
from numpy import shape
import scipy.stats as stats
from nilearn.image import binarize_img
import scipy.io
from scipy.stats import spearmanr

# Parse command line arguments
parser = argparse.ArgumentParser(description="Efficacy Indices for Denoising Pipelines. Ensure all files are in the same space")
parser.add_argument("--output_loc", type=str, help="Name of the pipeline for output")
parser.add_argument("--fmriprep_confounds_file", type=str, help="Path to confounds file")
parser.add_argument("--eroded_csf_average", type=str, help="Eroded CSF timseries")
parser.add_argument("--eroded_wm_average", type=str, help="Eroded WM timseries")
parser.add_argument("--eroded_gm_average", type=str, help="Eroded GM timseries")
parser.add_argument("--excess_headmot_frames", type=str, help="Path to csv for excess head motion frames")
parser.add_argument("--frist24", type=str, help="Output for Friston24 ONLY")
parser.add_argument("--input_fmri", type=str, help="input_fmri")
parser.add_argument("--two_P", type=str, help="2P")
parser.add_argument("--two_P_GMSR", type=str, help="2P_GMSR")
parser.add_argument("--subject_number", type=str, help="subject_number")
parser.add_argument("--brain_mask", type=str, help="brain_mask")


args = parser.parse_args()
output_loc = args.output_loc
confounds_file = args.fmriprep_confounds_file
eroded_gm_average = args.eroded_gm_average
eroded_wm_average = args.eroded_wm_average
eroded_csf_average = args.eroded_csf_average
frist24 = args.frist24
input_fmri = args.input_fmri
two_P = args.two_P
two_P_GMSR = args.two_P_GMSR
subject_number = args.subject_number
brain_mask = args.brain_mask
excess_headmot_frames = args.excess_headmot_frames

#Import Friston24 from confounds file
fmriprep_confounds = pd.read_csv(confounds_file, sep='\t')
Friston24_names = ["trans_x", "trans_x_derivative1", "trans_x_derivative1_power2", "trans_x_power2", "trans_y", "trans_y_derivative1", "trans_y_power2", "trans_y_derivative1_power2", "trans_z", "trans_z_derivative1", "trans_z_derivative1_power2", "trans_z_power2", "rot_x", "rot_x_derivative1", "rot_x_derivative1_power2", "rot_x_power2", "rot_y", "rot_y_derivative1", "rot_y_power2", "rot_y_derivative1_power2", "rot_z", "rot_z_derivative1", "rot_z_power2", "rot_z_derivative1_power2"]
sixmotionparam_names = ["trans_x", "trans_y", "trans_z", "rot_x", "rot_y", "rot_z"]
Friston24 = pd.DataFrame(fmriprep_confounds[Friston24_names])
Friston24.fillna(0, inplace=True)
sixmotionparams=pd.DataFrame(fmriprep_confounds[sixmotionparam_names])
sixmotionparams.fillna(0, inplace=True)

#Read the eroded file
eroded_csf_average = pd.read_csv(eroded_csf_average, sep='\t', header=None)
eroded_wm_average = pd.read_csv(eroded_wm_average, sep='\t', header=None)
eroded_gm_average = pd.read_csv(eroded_gm_average, sep='\t', header=None)

scaler = StandardScaler()
eroded_csf_average = pd.DataFrame(scaler.fit_transform(eroded_csf_average))
eroded_wm_average = pd.DataFrame(scaler.fit_transform(eroded_wm_average))
eroded_gm_average = pd.DataFrame(scaler.fit_transform(eroded_gm_average))

eroded_csf_average.columns = ['Raw']
eroded_wm_average.columns = ['Raw']
eroded_gm_average.columns = ['Raw']

#Compute first derivatives: https://neurostars.org/t/how-fmriprep-head-motion-regressors-are-calculated/23542
#We use the discrete derivative; dx[i] = x[i] - x[i-1]
#We will use the shift method
eroded_csf_average['derivative1'] = eroded_csf_average['Raw'] - eroded_csf_average['Raw'].shift(1)
eroded_wm_average['derivative1'] = eroded_wm_average['Raw'] - eroded_wm_average['Raw'].shift(1)
eroded_gm_average['derivative1'] = eroded_gm_average['Raw'] - eroded_gm_average['Raw'].shift(1)

# Fill first elements with 0
eroded_csf_average['derivative1'].fillna(0, inplace=True)
eroded_wm_average['derivative1'].fillna(0, inplace=True)
eroded_gm_average['derivative1'].fillna(0, inplace=True)

#Square the derivatives
eroded_csf_average['derivative_power'] = eroded_csf_average['derivative1']**2
eroded_wm_average['derivative_power'] = eroded_wm_average['derivative1']**2
eroded_gm_average['derivative_power'] = eroded_gm_average['derivative1']**2

#Square the raw data too per https://doi.org/10.1016/j.neuroimage.2012.08.052
eroded_csf_average['power'] = eroded_csf_average['Raw']**2
eroded_wm_average['power'] = eroded_wm_average['Raw']**2
eroded_gm_average['power'] = eroded_gm_average['Raw']**2

print('CSF Data')
print(eroded_csf_average)
print(eroded_csf_average.shape)

print('GM Data')
print(eroded_gm_average)
print(eroded_gm_average.shape)

print('WM Data')
print(eroded_wm_average)
print(eroded_wm_average.shape)

#Merge the files for +2P and +2P+GMSR streams
merged_csf_wm_confounds_no_frist = pd.merge(eroded_csf_average, eroded_wm_average, left_index=True, right_index=True, how='inner')
merged_csf_wm_gm_confounds_no_frist = pd.merge(merged_csf_wm_confounds_no_frist, eroded_gm_average, left_index=True, right_index=True, how='inner')

print('WM with CSF Data')
print(merged_csf_wm_confounds_no_frist)
print(merged_csf_wm_confounds_no_frist.shape)

print('WM with CSF AND GM Data')
print(merged_csf_wm_gm_confounds_no_frist)
print(merged_csf_wm_gm_confounds_no_frist.shape)

# Add Friston 24 cols
merged_csf_wm_confounds = pd.merge(merged_csf_wm_confounds_no_frist, Friston24, left_index=True, right_index=True, how='inner')
merged_csf_wm_gm_confounds = pd.merge(merged_csf_wm_gm_confounds_no_frist, Friston24, left_index=True, right_index=True, how='inner')

merged_csf_wm_confounds.to_csv(os.path.join(output_loc, "merged_csf_wm_confounds.txt"), sep=' ', header=False, index=False)
merged_csf_wm_gm_confounds.to_csv(os.path.join(output_loc, "merged_csf_wm_gm_confounds.txt"), sep=' ', header=False, index=False)
Friston24.to_csv(os.path.join(output_loc, "Friston24.txt"), sep=' ', header=False, index=False)
#must be tsv with headers for rapidtide
sixmotionparams.to_csv(os.path.join(output_loc, "sixmotionparams.tsv"), sep='\t', header=True, index=False)

print('Friston 24')
print(Friston24)
print(Friston24.shape)

print('Frist24 + WM with CSF Data')
print(merged_csf_wm_confounds)
print(merged_csf_wm_confounds.shape)

print('Frist24 + WM with CSF AND GM Data')
print(merged_csf_wm_gm_confounds)
print(merged_csf_wm_gm_confounds.shape)

#Add excess headmotion dummy coded file for spike regression streams
print('Also do for censoring')
excess_headmot_frames = pd.read_csv(excess_headmot_frames, header=None)
excess_fd_series = excess_headmot_frames.iloc[:, 0]
merged_csf_wm_confounds_censored = merged_csf_wm_confounds.copy()
merged_csf_wm_gm_confounds_censored = merged_csf_wm_gm_confounds.copy()
Friston24_censored = Friston24.copy()

merged_csf_wm_confounds_censored['ExcessFD']=excess_fd_series
merged_csf_wm_gm_confounds_censored['ExcessFD']=excess_fd_series
Friston24_censored['ExcessFD']=excess_fd_series

merged_csf_wm_confounds_censored.to_csv(os.path.join(output_loc, "merged_csf_wm_confounds_censored.txt"), sep=' ', header=False, index=False)
merged_csf_wm_gm_confounds_censored.to_csv(os.path.join(output_loc, "merged_csf_wm_gm_confounds_censored.txt"), sep=' ', header=False, index=False)
Friston24_censored.to_csv(os.path.join(output_loc, "Friston24_censored.txt"), sep=' ', header=False, index=False)

print('SpikeReg + Frist24')
print(Friston24_censored)
print(Friston24_censored.shape)

print('SpikeReg + Frist24 + WM with CSF Data')
print(merged_csf_wm_confounds_censored)
print(merged_csf_wm_confounds_censored.shape)

print('SpikeReg + Frist24 + WM with CSF AND GM Data')
print(merged_csf_wm_gm_confounds_censored)
print(merged_csf_wm_gm_confounds_censored.shape)


#I have tried many different methods for signal regression in nilearn - including NiftiMasker, signal.clean, and and clean_img. All output appears incredibly fuzzy and at times very streaky. For best results, use fsl

print("Shapes of the dataframes:")
print(f"Friston24 shape: {Friston24.shape}")
print(f"merged_csf_wm_confounds shape: {merged_csf_wm_confounds.shape}")
print(f"merged_csf_wm_gm_confounds shape: {merged_csf_wm_gm_confounds.shape}")
print(f"Friston24_censored shape: {Friston24_censored.shape}")
print(f"merged_csf_wm_confounds_censored shape: {merged_csf_wm_confounds_censored.shape}")
print(f"merged_csf_wm_gm_confounds_censored shape: {merged_csf_wm_gm_confounds_censored.shape}")


streams = [
    {
        'name': '2P',
        'output_loc': two_P,
        'outfile_base': 'sub-{subject_number}_csf_wm_signal_regressed',
        'confounds': merged_csf_wm_confounds,
        'confounds_censored': merged_csf_wm_confounds_censored,
        'confound_file': 'merged_csf_wm_confounds',
        'confound_file_censored': 'merged_csf_wm_confounds_censored'
    },
    {
        'name': '2P+GMSR',
        'output_loc': two_P_GMSR,
        'outfile_base': 'sub-{subject_number}_csf_wm_gm_signal_regressed',
        'confounds': merged_csf_wm_gm_confounds,
        'confounds_censored': merged_csf_wm_gm_confounds_censored,
        'confound_file': 'merged_csf_wm_gm_confounds',
        'confound_file_censored': 'merged_csf_wm_gm_confounds_censored'
    },
    {
        'name': 'Frist24',
        'output_loc': frist24,
        'outfile_base': 'sub-{subject_number}_frist24_signal_regressed',
        'confounds': Friston24,
        'confounds_censored': Friston24_censored,
        'confound_file': 'Friston24',
        'confound_file_censored': 'Friston24_censored'
    }
]

#Run the loop
for stream in streams:
    # Change to the respective output directory
    os.chdir(stream['output_loc'])

    # Define the base outfile and textfile
    outfile = stream['outfile_base'].format(subject_number=subject_number) + '.nii.gz'
    textfile = f"{output_loc}/{stream['confound_file']}.txt"
    
    # Get the number of components
    file_col_length = stream['confounds'].shape[1]
    components_list = ','.join(map(str, range(1, file_col_length + 1)))

    # Construct and run the command
    fsl_regfilt_cmd = [
        'fsl_regfilt',
        '-i', input_fmri,
        '-m', brain_mask,
        '-d', textfile,
        '-o', outfile,
        '-f', components_list
    ]

    print(f"Running fsl_regfilt for {stream['name']} stream")
    print(fsl_regfilt_cmd)
    subprocess.run(fsl_regfilt_cmd, check=True)

    # Now handle the censored version
    outfile_censored = stream['outfile_base'].format(subject_number=subject_number) + '_censored.nii.gz'
    textfile_censored = f"{output_loc}/{stream['confound_file_censored']}.txt"
    
    # Get the number of components for the censored confounds
    file_col_length_censored = stream['confounds_censored'].shape[1]
    components_list_censored = ','.join(map(str, range(1, file_col_length_censored + 1)))

    # Construct and run the command for censored confounds
    fsl_regfilt_cmd_censored = [
        'fsl_regfilt',
        '-i', input_fmri,
        '-m', brain_mask,
        '-d', textfile_censored,
        '-o', outfile_censored,
        '-f', components_list_censored
    ]

    print(f"Running fsl_regfilt for {stream['name']} stream with spike regression")
    print(fsl_regfilt_cmd_censored)
    subprocess.run(fsl_regfilt_cmd_censored, check=True)
