import os
import statistics
from scipy.signal import butter, filtfilt
import subprocess
import argparse
import pandas as pd
import numpy as np
import scipy.stats as stats
from scipy.stats import spearmanr
import nibabel as nib
from nilearn.image import binarize_img
import matplotlib.pyplot as plt
from nilearn.input_data import NiftiMasker
from nilearn import datasets, image
from nilearn.maskers import NiftiLabelsMasker
from nilearn.plotting import plot_carpet
from nilearn import plotting
from nilearn.masking import apply_mask
from nilearn import plotting
from sklearn.decomposition import PCA
from scipy import signal
from scipy.stats import entropy
from nipype.algorithms.confounds import TSNR, ComputeDVARS
from nilearn.image import load_img, resample_to_img, new_img_like
from nilearn.connectome import ConnectivityMeasure
import nilearn
import nilearn
from nilearn import datasets, image
from nilearn import datasets, plotting
import pandas as pd
import numpy as np
from scipy.spatial import distance
import argparse

parser = argparse.ArgumentParser(description="Euclidean Dists for Tian + Schaefer")
parser.add_argument("--tian_schae_atlas_nimg", type=str, help="Tian + Schaaefer Atlas merge location (nifti)")
parser.add_argument("--tian_schae_atlas_labels", type=str, help="Tian + Schaaefer Atlas merge location (labels)")
args = parser.parse_args()

tian_schae_atlas_nimg = args.tian_schae_atlas_nimg
tian_schae_atlas_labels = args.tian_schae_atlas_labels

tian_schae_atlas_nimg = load_img(tian_schae_atlas_nimg)
with open(tian_schae_atlas_labels, 'r') as file:
    tian_schae_atlas_labels_lines = file.read().splitlines()
labels = tian_schae_atlas_labels_lines[::2]
values = [line.split() for line in tian_schae_atlas_labels_lines[1::2]]
tian_schae_atlas_labels_df = pd.DataFrame(values, columns=['ID', 'Value1', 'Value2', 'Value3', 'Alpha'])
tian_schae_atlas_labels_df['Label'] = labels

tian_schae_atlas_labels_df.loc[-1] = [0, np.nan, np.nan, np.nan, np.nan, 'Background']
tian_schae_atlas_labels_df.index = tian_schae_atlas_labels_df.index + 1
tian_schae_atlas_labels_df = tian_schae_atlas_labels_df.sort_index()

# Extract coordinates from the Schaefer map
labels = np.array(labels)
coords = plotting.find_parcellation_cut_coords(tian_schae_atlas_nimg, return_label_names=False)

# Create a DataFrame to store the coordinates and labels
roi_data = pd.DataFrame({
    'X': coords[:, 0],
    'Y': coords[:, 1],
    'Z': coords[:, 2],
    'ROI Name': labels,
})

print(roi_data)
roi_data.to_csv('coords_schae_tian.csv')

#The coords calc'd above are the same on the git!
#https://github.com/ThomasYeoLab/CBIG/blob/master/stable_projects/brain_parcellation/Schaefer2018_LocalGlobal/Parcellations/MNI/Centroid_coordinates/Schaefer2018_400Parcels_7Networks_order_FSLMNI152_1mm.Centroid_RAS.csv
#https://github.com/ThomasYeoLab/CBIG/blob/master/stable_projects/brain_parcellation/Schaefer2018_LocalGlobal/Parcellations/MNI/Centroid_coordinates/Schaefer2018_400Parcels_7Networks_order_FSLMNI152_1mm.Centroid_RAS.csv

# Compute Euclidean distances
euclidean_distances = distance.squareform(distance.pdist(coords))

# Create a DataFrame to store the distances
euclidean_distances_df = pd.DataFrame(
    euclidean_distances, 
    columns=roi_data['ROI Name'], 
    index=roi_data['ROI Name']
)

print(euclidean_distances_df)

# Extract the upper triangle of the distance matrix
upper_triangle = np.triu(euclidean_distances_df)

# Flatten the upper triangle matrix
flattened_euc_dist_matrix = pd.Series(
    upper_triangle.flatten(),
    index=[f"{i}_x_{j}" for i in euclidean_distances_df.index for j in euclidean_distances_df.columns]
).to_frame().T

# Remove zero values (diagonal and lower triangle)
flattened_euc_dist_matrix = flattened_euc_dist_matrix.loc[:, (flattened_euc_dist_matrix != 0).any()]


# Display results
print("#########################################################")
print("ROI DATA")
print(roi_data)
print("#########################################################")
print("Euclidean distances (first 5 columns)")
print(euclidean_distances_df.iloc[:, :5])
print("#########################################################")
print("Flattened Euclidean distance matrix (first 5 columns)")
print(flattened_euc_dist_matrix.iloc[:, :5])
print("Flattened Euclidean distance matrix saved as 'flattened_euclidean_dist_matrix.csv'")

flattened_euc_dist_matrix.to_csv('flattened_euclidean_dist_matrix_schae400_tian2.csv')
