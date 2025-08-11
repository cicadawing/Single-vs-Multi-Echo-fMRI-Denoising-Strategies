import os
import statistics
from scipy.signal import butter, filtfilt
import subprocess
import argparse
import pandas as pd
import numpy as np
from nilearn.datasets import load_mni152_brain_mask
from nilearn.maskers import NiftiSpheresMasker
from nilearn.maskers import NiftiMasker
import scipy.stats as stats
from scipy.stats import spearmanr
import nibabel as nib
from nilearn.image import binarize_img
import matplotlib.pyplot as plt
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
from scipy.signal import detrend
import nilearn
from sklearn.linear_model import LinearRegression


# Parse command line arguments
parser = argparse.ArgumentParser(description="Efficacy Indices for Denoising Pipelines. Ensure all files are in the same space")
parser.add_argument("--outdir", type=str, help="Path to your +2P or +2P+GMSR SUBJECT directory - e.g. ../+2P/sub-10. Data will be stored here")
parser.add_argument("--fmri_file", type=str, help="fMRI nifti file name of your +2P or +2P+GMSR file")
parser.add_argument("--subject", type=str, help="Subject name e.g. sub-10")
parser.add_argument("--PipelineName", type=str, help="Name of the pipeline for output")
parser.add_argument("--gm_probseg_loc", type=str, help="Path to gm probseg")
parser.add_argument("--wm_probseg_loc", type=str, help="Path to wm probseg")
parser.add_argument("--csf_probseg_loc", type=str, help="Path to csf probseg")
parser.add_argument("--wholebrain_mask", type=str, help="Path to wholebrain mask")
parser.add_argument("--tr", type=float, help="TR value")
parser.add_argument("--tian_schae_atlas_nimg", type=str, help="Tian + Schaaefer Atlas merge location (nifti)")
parser.add_argument("--tian_schae_atlas_labels", type=str, help="Tian + Schaaefer Atlas merge location (labels)")
args = parser.parse_args()

PipelineName = args.PipelineName
subject = args.subject
outdir = args.outdir
wholebrain_mask_loc=args.wholebrain_mask
fmri_file = args.fmri_file
gm_probseg_loc = args.gm_probseg_loc
wm_probseg_loc = args.wm_probseg_loc
csf_probseg_loc = args.csf_probseg_loc
tr = args.tr
fmri_img_file = args.fmri_file
tian_schae_atlas_nimg = args.tian_schae_atlas_nimg
tian_schae_atlas_labels = args.tian_schae_atlas_labels

print("FILES BEING USED:")
print("fmri file:", fmri_file)
print("wholebrain_mask_loc file:", wholebrain_mask_loc)
print("gm_probseg_loc file:", gm_probseg_loc)
print("wm_probseg_loc file:", wm_probseg_loc)
print("csf_probseg_loc file:", csf_probseg_loc)

os.chdir(outdir)
print("###########################################################################")
print(f"PROCESSING FOR {subject} for {PipelineName}")

print("###########################################################################")
print(f"LOADING FILES")

#LOAD THE RELEVANT DATA
#fmri image

#make directory to store subjectwise indices
efficacy_directory=f"{subject}_pipeline_efficacy_directory"
os.makedirs(efficacy_directory, exist_ok=True)
os.chdir(efficacy_directory)

gm_probseg_mask_img = load_img(gm_probseg_loc)
wm_probseg_mask_img = load_img(wm_probseg_loc)
csf_probseg_mask_img = load_img(csf_probseg_loc)
wholebrain_mask = load_img(wholebrain_mask_loc)

#Loop over censored and non censored
streams = [
    {
        'Variant': '_censored',
        'file_ext_norapid': '_censored.nii.gz',
        'file_ext_rapid': '_censored_desc-lfofilterCleaned_bold.nii.gz'
    },
    {
        'Variant': '_nocensoring',
        'file_ext_rapid': '_desc-lfofilterCleaned_bold.nii.gz',
        'file_ext_norapid': '.nii.gz'
    }
]


for stream in streams:
    print('RUNNING STREAM:')
    print(stream['Variant'])
    if 'RAPIDTIDE' in fmri_img_file:
    	fmri_img_filename = fmri_img_file + stream['file_ext_rapid']
    else:
    	fmri_img_filename = fmri_img_file + stream['file_ext_norapid']
    print(fmri_img_filename)
    fmri_img = load_img(fmri_img_filename)
    #Check affines
    print('fmri image affine + shape:')
    print(fmri_img.affine)
    print(fmri_img.shape)

    print('gm probseg image affine:')
    print(gm_probseg_mask_img.affine)

    print('brain mask affine:')
    print(wholebrain_mask.affine)

    #https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8626533/ we need to remove phys freqs to calculate tsnr and dvars
    #https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6765416/
    #https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5372803/

    #First, apply low and high filtering. AND, ensure we only look at the within mask. Rapidtide docs support the inclusion of additional filtering as long as its after to not influence search for lfos
    fmri_img_masked_niimg = nilearn.image.clean_img(fmri_img, runs=None, detrend=False, standardize=False, confounds=None, low_pass=.08, high_pass=.008, t_r=tr, ensure_finite=True, mask_img=wholebrain_mask)

    fmri_img_masked_niimg_data= fmri_img_masked_niimg.get_fdata()
    vol_shape = fmri_img_masked_niimg_data.shape[:-1]
    n_voxels = np.prod(vol_shape)
    fmri_img_masked_timeseries_voxels_time = pd.DataFrame(fmri_img_masked_niimg_data.reshape(n_voxels, fmri_img_masked_niimg_data.shape[-1]))

    #Now, convert to 2D matrix https://bic-berkeley.github.io/psych-214-fall-2016/reshape_and_4d.html
    #The above reshaping will create a 2D mat with voxels as cols and time points as rows. So we need to transpose the matrix to figure voxelwise tsnr

    print('Voxels by time mat')
    print(fmri_img_masked_timeseries_voxels_time)

    #Calculate TSNR
    #Compute the voxelwise TSNR (mean across time divided by standard deviation across time for each voxel)
    #https://lukas-snoek.com/NI-edu/fMRI-introduction/week_7/nilearn.html

    data_mean=np.nanmean(fmri_img_masked_timeseries_voxels_time, axis=1) #rowwise means
    data_sd=np.nanstd(fmri_img_masked_timeseries_voxels_time, axis=1) #rowwise std 

    # Identify voxels with zero variance - and get rid of them
    zero_variance_mask = data_sd == 0

    # Apply mask to filter out zero-variance voxels
    data_mean_voxels_with_var = data_mean[~zero_variance_mask]
    data_std_voxels_with_var = data_sd[~zero_variance_mask]

    grand_mean=np.nanmean(data_mean_voxels_with_var)
    grand_sd=np.nanstd(data_std_voxels_with_var)

    print('Grand mean; grand std')
    print(grand_mean)
    print(grand_sd)

    tsnr=grand_mean/grand_sd

    #Big shout out to Kane for the below
    #Slight change though - removal of voxels with no variance
    #Calculate the DVARS
    #Scale data as in Afyouni & Nichols 2018.

    #Remove zero variance voxels
    non_zero_sd_mask = data_sd > 0
    fmri_img_masked_timeseries_voxels_time_withvar = fmri_img_masked_timeseries_voxels_time[non_zero_sd_mask]
    print('Voxels by time mat - only voxels with non-zero standard deviation')
    print(fmri_img_masked_timeseries_voxels_time_withvar)

    # Mean center each row
    norm_func_2D = fmri_img_masked_timeseries_voxels_time_withvar.sub(fmri_img_masked_timeseries_voxels_time_withvar.mean(axis=1), axis=0)


    absolute_median=np.median(fmri_img_masked_timeseries_voxels_time_withvar)
    norm_func_2D=(norm_func_2D/absolute_median)
    norm_func_2D=norm_func_2D*100

    # Calculate differences (derivative)
    di = np.diff(norm_func_2D, axis=1)

    # Pad first derivative with 0
    di = np.hstack([np.zeros((di.shape[0], 1)), di])

    # Calculate DVARS: Root Mean Square across voxels
    dvars = np.mean(np.sqrt(np.mean(di**2, axis=1)))


    print('Grand dvars; grand tsnr')
    print(dvars)
    print(tsnr)

    print("###########################################################################")
    print(f"Finished tsnr and dvars calcs; beginning FC comps")

    # Make an empty list to multiply each frame by gm prob mask
    # First, there is a very, very slight difference in affines for gm and fmri img. Let's push the gm probseg into fmri
    gm_probseg_mask_img = nilearn.image.resample_img(gm_probseg_mask_img, target_affine=fmri_img_masked_niimg.affine, target_shape=fmri_img_masked_niimg.shape[:3])

    gm_masked_fmri_frames = []
    gm_masked_fmri_base = "gm_masked_fmri_probabilistic_filtered"
    gm_masked_fmri_filename = f"{gm_masked_fmri_base}{stream['Variant']}.nii.gz"

    if not os.path.isfile(gm_masked_fmri_filename):
      # Loop through each time frame of the 4D fMRI image
      for frame in range(fmri_img_masked_niimg.shape[-1]):
        # Extract a single time frame
        fmri_frame = image.index_img(fmri_img_masked_niimg, frame)
        # Multiply the single time frame by the 3D gray matter image
        masked_frame = image.math_img("img1 * img2", img1=fmri_frame, img2=gm_probseg_mask_img)
        # Append the masked 3D frame to the list
        gm_masked_fmri_frames.append(masked_frame)
      # Concatenate the masked frames to create a new 4D image
      gm_masked_fmri_image = image.concat_imgs(gm_masked_fmri_frames)
      gm_masked_fmri_image.to_filename(gm_masked_fmri_filename)
    else:
      gm_masked_fmri_image = load_img(gm_masked_fmri_filename)

    #Load the Schaefer400 atlas
    schaefer = datasets.fetch_atlas_schaefer_2018(n_rois=400, yeo_networks=7)
    print('Schaefer labels')
    print(schaefer.labels)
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

    print('Schaefer + Tian labels')
    print(tian_schae_atlas_labels_df)

    masker = NiftiLabelsMasker(
        labels_img=tian_schae_atlas_nimg,
        labels=tian_schae_atlas_labels_df['Label'],
        mask_img = wholebrain_mask,
        standardize=False,
        verbose=5,
        t_r=0.91,
        resampling_target='data' #resample to data - mni152
    )

    #Fit the transform
    time_series_schae_tian = masker.fit_transform(gm_masked_fmri_image)

    print("Time Series")
    print(time_series_schae_tian)
    print(time_series_schae_tian.shape)

    # Create a new image from the parcellated time series
    parcellated_img = masker.inverse_transform(time_series_schae_tian)

    # Save the parcellated image as a NIfTI file
    parcellated_img.to_filename(f"{subject}_schaefer400_tians2parcellated{stream['Variant']}.nii.gz")
    schae_tian_atlas = load_img(f"{subject}_schaefer400_tians2parcellated{stream['Variant']}.nii.gz")
    

    correlation_measure = ConnectivityMeasure(
        kind="correlation",
        standardize=False, #we standardise below with fisher r to z
    )
    

    correlation_matrix = correlation_measure.fit_transform([time_series_schae_tian])[0]

    print("COR MAT")
    print(correlation_matrix)

    #Fisher r to z transform to standardise
    correlation_matrix_fisher_r_z = np.arctanh(correlation_matrix)
    np.fill_diagonal(correlation_matrix_fisher_r_z, 0)
    
    #^ The above is the time resolved corr matrix. We are also interested in FC inflation.
    # time_series_schae_tian is a 2D matrix, of shape (number of time points x number of regions)
    
    num_windows = 20
    num_time_points = time_series_schae_tian.shape[0]
    window_size = num_time_points // num_windows  # floor division - size of the window given 20 windows

    brainwide_avg_fcs = []
    for i in range(num_windows):
        start_index = i * window_size  # Indexing starts at 0, so for the first window, start_index is 0, for the second window, it is 10... etc
        end_index = start_index + window_size  # For the first window, it will be 10, for the second window, 20... etc
        print(f'Conducting FC average between frames {start_index} and {end_index}')
    
        # Slice the current window & calculate FC
        current_window = time_series_schae_tian[start_index:end_index, :]  # subset rows between the start and end indices
        subsetted_cor_matrix = correlation_measure.fit_transform([current_window])[0]
        subsetted_cor_matrix_r_to_z = np.arctanh(subsetted_cor_matrix)
        subsetted_upper_triangle = subsetted_cor_matrix_r_to_z[np.triu_indices_from(subsetted_cor_matrix_r_to_z, k=1)]
    
        # Compute the average of the upper triangle
        window_fc_avg = np.nanmean(subsetted_upper_triangle)
        print(f'FC Avg in current window: {window_fc_avg}')
        brainwide_avg_fcs.append(window_fc_avg)
    
    first_fc = brainwide_avg_fcs[0] 
    time_points = list(range(num_windows))
    fc_inflation_spearman_rho, fc_inflation_spearman_p = spearmanr(time_points, brainwide_avg_fcs)

    plt.figure(figsize=(10, 6))
    plt.plot(time_points, brainwide_avg_fcs, marker='o', linestyle='-', color='b', label='Avg FC')
    x_labels = [f'Window{i+1}' for i in range(num_windows)]
    plt.xticks(ticks=time_points, labels=x_labels, rotation=45)  
    plt.xlabel('Time Window')
    plt.ylabel('Average FC (arctanh transformed)')
    plt.title(f'Brainwide Average FC Over Time Windows\nSpearman Correlation: {fc_inflation_spearman_rho:.2f}, p-value: {fc_inflation_spearman_p:.2g}')
    plt.grid(True)
    plt.legend()
    filename = f"{PipelineName}_{subject}_FCinflation{stream['Variant']}.png"
    plt.savefig(filename, format='png', dpi=800)
    plt.close()



    brainwide_avg_fcs = pd.DataFrame(brainwide_avg_fcs, columns=['FC_Avg'])
    brainwide_avg_fcs_df = brainwide_avg_fcs
    brainwide_avg_fcs_df.index = [f'Window{i+1}' for i in range(len(brainwide_avg_fcs_df))]
    brainwide_avg_fcs_df.to_csv(f"{subject}_avg_fc_per_window{stream['Variant']}.csv", index=True)

    print(f"FC INFLATION RESULTS: rho: {fc_inflation_spearman_rho}, first value: {first_fc}")
        
    print("###########################################################################")
    print(f"Finished computing FC mat for {subject}; saving in {outdir} as schaef400_FC_mat{stream['Variant']}.csv")
    labels=tian_schae_atlas_labels_df['Label']
    correlation_matrix_fisher_r_z_df=pd.DataFrame(correlation_matrix_fisher_r_z, index=labels[1:], columns=labels[1:])
    correlation_matrix_fisher_r_z_df.to_csv(f"schaef400_tian_FC_mat{stream['Variant']}.csv")

    print("COR MAT r to z")
    print(correlation_matrix_fisher_r_z_df)

    print("COR MAT r to z matrix")
    correlation_matrix_fisher_r_z_matrix = correlation_matrix_fisher_r_z_df.values

    labels = np.array(labels[1:])

    original_font_size = plt.rcParams['font.size']
    plt.rcParams['font.size'] = 2
    plotting.plot_matrix(
        correlation_matrix_fisher_r_z_matrix,
        figure=(10, 8),
        labels=labels,
        vmax=0.8,
        vmin=-0.8,
        title="FC Matrix",
        reorder=False
    )
    filename = f"{PipelineName}_{subject}_connectome{stream['Variant']}.png"
    plt.savefig(filename, format='png', dpi=800)
    plt.close() 

    plt.rcParams['font.size'] = original_font_size

    avg_fc_results = {}
    ve1_results = {}
    pca = PCA()

    time_series_schae_tian = pd.DataFrame(time_series_schae_tian)
    time_series_schae_tian.columns = labels

    print(time_series_schae_tian)
    # Iterate over wholebrain/subcortex/cortex
    for condition in ["whole", "subcortex", "cortex"]:
        if condition == "whole":
            fc_matrix = correlation_matrix_fisher_r_z_df.values
            print('Whole FC')
            print(correlation_matrix_fisher_r_z_df)
            subset_timeseries = time_series_schae_tian.values
            print('Whole-brain timeseries')
            print(subset_timeseries)
        elif condition == "subcortex":
            subcortex_labels = [label for label in correlation_matrix_fisher_r_z_df.columns if '7Network' not in label]
            fc_matrix = correlation_matrix_fisher_r_z_df.loc[subcortex_labels, subcortex_labels].values
            print('Troubleshoot - print time_series_schae_tian')
            print(time_series_schae_tian)
            print('Troubleshoot - print time_series_schae_tian cols')
            print(time_series_schae_tian.columns)
            print('Troubleshoot - print labels I am subsetting with')
            print(subcortex_labels)
            subset_timeseries = time_series_schae_tian[subcortex_labels].values
            print('Subcortex fc')
            print(correlation_matrix_fisher_r_z_df.loc[subcortex_labels, subcortex_labels])
            print('Subcortex timeseries')
            print(subset_timeseries)
        elif condition == "cortex":
            cortex_labels = [label for label in correlation_matrix_fisher_r_z_df.columns if '7Network' in label]
            fc_matrix = correlation_matrix_fisher_r_z_df.loc[cortex_labels, cortex_labels].values
            subset_timeseries = time_series_schae_tian[cortex_labels].values
            print('Cortex fc')
            print(correlation_matrix_fisher_r_z_df.loc[cortex_labels, cortex_labels])
            print('Cortex timeseries')
            print(subset_timeseries)

        upper_triangle = fc_matrix[np.triu_indices_from(fc_matrix, k=1)]
        lower_triangle_mask = np.tril(np.ones(fc_matrix.shape), k=-1).astype(bool)
        upper_triangle[lower_triangle_mask[np.triu_indices_from(fc_matrix, k=1)]] = np.nan
        avg_fc = np.nanmean(abs(upper_triangle))
        avg_fc_nonabs = np.nanmean(upper_triangle)
        avg_fc_results[condition] = {'avg_fc': avg_fc, 'avg_fc_nonabs': avg_fc_nonabs}
    
        # CALC VE1 OF TIMESERIES
        # Apply PCA
        pca.fit(subset_timeseries)  # Fit PCA on the timeseries
        ve1_results[condition] = pca.explained_variance_ratio_[0] * 100  # Get the variance explained by the first component

# Collect results in a dataframe
    results = pd.DataFrame({
        'subject': [subject], 
        'tsnr': [tsnr], 
        'dvars': [dvars],
        'fc_inflation_spearman_rho': [fc_inflation_spearman_rho],
        'fc_firstwindow': [first_fc],
        've1_whole': [ve1_results['whole']], 
        've1_subcortex': [ve1_results['subcortex']], 
        've1_cortex': [ve1_results['cortex']], 
        'abs_avg_fc_whole_fc': [avg_fc_results['whole']['avg_fc']], 
        'nonabs_avg_fc_whole_fc': [avg_fc_results['whole']['avg_fc_nonabs']],
        'abs_avg_fc_subcortex': [avg_fc_results['subcortex']['avg_fc']],
        'nonabs_avg_fc_subcortex': [avg_fc_results['subcortex']['avg_fc_nonabs']],
        'abs_avg_fc_cortex': [avg_fc_results['cortex']['avg_fc']],
        'nonabs_avg_fc_cortex': [avg_fc_results['cortex']['avg_fc_nonabs']]
    })


    results.to_csv(f"{subject}_fmri_processing_results{stream['Variant']}.csv", index=False)

    gm_probseg_mask_img_bin = binarize_img(gm_probseg_mask_img, threshold = .10)

    from nilearn.plotting import plot_carpet

    display = plot_carpet(
        gm_masked_fmri_image,
        gm_probseg_mask_img_bin,
        t_r=0.91,
        standardize="zscore_sample",
        title="Patterns of Activity Over Time in GM Mask (Probability Threshold of .10)",
    )
    filename = f"{PipelineName}_{subject}_GM_Prob_CarpetPlot{stream['Variant']}.png"
    plt.savefig(filename, bbox_inches='tight')
    plt.close()

