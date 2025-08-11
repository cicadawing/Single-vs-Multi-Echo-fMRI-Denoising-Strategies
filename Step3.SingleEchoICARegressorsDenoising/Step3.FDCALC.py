import os
import subprocess
import nibabel as nib
import argparse
import pandas as pd
import numpy as np
from numpy import shape
import scipy.stats as stats
import scipy.io
from scipy.signal import butter, filtfilt
from scipy import signal
from scipy.signal import detrend

# Parse command line arguments
parser = argparse.ArgumentParser(description="FD Filtering + Frames to censor")
parser.add_argument("--censor_doc_output", type=str, help="Where to store censor frames list")
parser.add_argument("--filtered_fd_doc_output", type=str, help="Where to store filtered fd doc")
parser.add_argument("--fd_overall_metrics", type=str, help="Where to write filtered fd merics")
parser.add_argument("--orig_confounds_tsv", type=str, help="fMRIPrep original tsv")
parser.add_argument("--remove_p", type=str, help="If the p has a LOT of head motion, I will create a txt file to remove them from analyses")

args = parser.parse_args()
censor_doc_output = args.censor_doc_output
filtered_fd_doc_output = args.filtered_fd_doc_output
orig_confounds_tsv = args.orig_confounds_tsv
remove_p = args.remove_p
fd_overall_metrics = args.fd_overall_metrics

#Load FD confounds
fmriprep_confounds = pd.DataFrame(pd.read_csv(orig_confounds_tsv, sep='\t'))
sixmotionparam_names = ["trans_x", "trans_y", "trans_z", "rot_x", "rot_y", "rot_z"]
sixmotparams=fmriprep_confounds[sixmotionparam_names]

print('Six mot params')
print(sixmotparams)
print(sixmotparams.shape)

# NOW, lets do some frequency removal (Thank you, Kane P!)
# https://www.sciencedirect.com/science/article/pii/S1053811919309917
head=50 #Default value for head size used by Power https://pubmed.ncbi.nlm.nih.gov/31344484/
mov=np.array(sixmotparams)
tr=.91
mov[:, 3:5] = head * np.pi / 180 * mov[:, 3:5]  # Convert degrees to radians for columns 4-6
stopband = np.array([0.31, 0.41]) #Frequencies for phys noise
nyq = (1 / tr)/2 # Nyquist frequency
Wn = stopband / nyq  # Cutoff frequencies
order = 10  # Same as in Power

# Construct Butterworth filter
B, A = butter(order, Wn, btype='bandstop')
mov = detrend(mov, type='linear', axis=0) #filter each col
filtered_mov = np.zeros_like(mov)  # for storing data we are about to make below
for col in range(mov.shape[1]):  # filter each col
    filtered_mov[:, col] = filtfilt(B, A, mov[:, col])  # Apply the filter
delta_mov = np.vstack([np.zeros((1, filtered_mov.shape[1])), np.diff(filtered_mov, axis=0)]) #np.vstack adds zeros at sart, np.diff calculates successive differences. axis 0 for cols, 1 for row
print('Successive diffs for FD')
print(delta_mov)
print(delta_mov.shape)
fd = np.sum(np.abs(delta_mov), axis=1)

framewise_disp = pd.DataFrame(fd)
print('Filtered FD')
print(framewise_disp)

framewise_disp.to_csv(filtered_fd_doc_output, index=False, header=False)

censoring = (framewise_disp > 0.2).astype(int)
censored_indices = np.where(censoring == 1)[0]
for i in range(1, len(censored_indices)):
    if censored_indices[i] - censored_indices[i - 1] < 5:
        censoring[censored_indices[i - 1]:censored_indices[i] + 1] = 1
censoring.to_csv(censor_doc_output, index=False, header=False)

#Also compute metrics
mean_fd=np.mean(framewise_disp)
percent_volumes_above_point2mm=percentage = np.mean(framewise_disp > 0.2) * 100
percent_volumes_above_5mm=percentage = np.mean(framewise_disp > 5) * 100
number_censor_frames = np.sum(censoring == 1)

print(number_censor_frames[0])
print(len(censoring))

if mean_fd > 0.3:
    print("Participant should be excluded due to mean FD > 0.25")
    with open(remove_p, "w") as file:
        file.write("Excluded due to mean FD > 0.25")
elif percent_volumes_above_point2mm > 20:
    print("Participant should be excluded due to >20% volumes above 0.2 mm")
    with open(remove_p, "w") as file:
        file.write("Excluded due to >20% volumes above 0.2 mm")
elif percent_volumes_above_5mm > 0:
    print("Participant should be excluded due to volumes above 5 mm")
    with open(remove_p, "w") as file:
        file.write("Excluded due to volumes above 5 mm")
elif (number_censor_frames[0] / len(censoring)) > .5:
    print("Participant should be excluded due to more than 50% volumes censored")
    with open(remove_p, "w") as file:
        file.write("Excluded due to more than 50% volumes censored")

fd_metrics = pd.DataFrame({
    'mean_fd': [mean_fd],
    'percent_volumes_above_0.2mm': [percent_volumes_above_point2mm],
    'percent_volumes_above_5mm': [percent_volumes_above_5mm],
    'number_frames_censor': [number_censor_frames[0]],
    'percent_frames_censor': [(number_censor_frames[0] / len(censoring))*100]
})


fd_metrics.to_csv(fd_overall_metrics, index=False, header=True)

