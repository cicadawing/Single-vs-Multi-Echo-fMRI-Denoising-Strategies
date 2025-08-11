import argparse
import sys
import matplotlib.pyplot as plt
import os
import numpy as np
import pandas as pd
import nibabel as nib
from scipy.stats import pearsonr, spearmanr
from statsmodels.stats.multitest import multipletests
from scipy import stats
import itertools
from scipy.spatial import distance
import glob
import nilearn.plotting as plotting
from nilearn import datasets
from nilearn.image import load_img, resample_to_img, new_img_like
from nilearn import datasets, image
from scipy.spatial.distance import pdist, squareform
import sys
sys.path.append('/home/tconstab1/kg98_scratch/Toby/python_venv/lib/python3.9/site-packages/ptitprince/')
import PtitPrince as pt
import seaborn as sns


parser = argparse.ArgumentParser(description="QCFC across pipelines")
parser.add_argument("--fmriprepdirec", type=str, help="Path to fmriprep direc to extract the previously made filtered fd file")
parser.add_argument("--step2direc",  type=str, help="Step 2 path")
parser.add_argument("--directory_regressions_list", type=str, help="List of 2P or GSMR parent directory paths")
parser.add_argument("--PipelineNames", type=str, help="List of pipeline names in the same order as directory paths")
parser.add_argument("--OutputPath", type=str, help="Path to pipeline comparison output")
parser.add_argument("--subject_list", type=str, help="A list of subjects with successfully preprocessed data")
args = parser.parse_args()

step2direc = args.step2direc
directory_regressions_list = args.directory_regressions_list.split(',')
PipelineNames = args.PipelineNames.split(',')
OutputPath = args.OutputPath
subject_list = args.subject_list
fmriprepdirec = args.fmriprepdirec

print('directory_regressions_list')
print(directory_regressions_list)
print('PipelineNames')
print(PipelineNames)

subject_list = np.genfromtxt(fname=subject_list)
subject_list = subject_list.astype(int)


group_fd = pd.DataFrame(columns=['subject', 'framewise_disp_mean'])
group_metrics = pd.DataFrame(columns=['subject', 'TSNR', 'DVARS', 'Pipeline', 'Censoring Status', 'FD'])
group_fc = pd.DataFrame()
group_FCI = pd.DataFrame()
os.chdir(step2direc)

if not os.path.isfile("group_metrics.csv"):
    for PipelineName, directory_regressions in zip(PipelineNames, directory_regressions_list):
        print(f"Processing {PipelineName} in {directory_regressions}")
        os.chdir(directory_regressions)

        for subject in subject_list:
            os.chdir(f"sub-{subject}/sub-{subject}_pipeline_efficacy_directory")
            subject = f"sub-{subject}"
            print(f"Processing {subject} for the pipeline: {PipelineName}")

            # Read framewise displacement data
            try:
                fd = pd.read_csv(f"{fmriprepdirec}/{subject}/func/filtered_fd.csv")
                fd_mean = fd.mean().item()
                group_fd = pd.concat([group_fd, pd.DataFrame({'subject': [subject], 'framewise_disp_mean': [fd_mean]})], ignore_index=True)
                print(f"fd_mean: {fd_mean}")
            except Exception as e:
                print(f"Error reading FD data for {subject}: {e}")
                continue
                

            # Process IQMs for both conditions
            for file_ext, pipeline_ext in zip(['censored', 'nocensoring'], ['Censoring Applied', 'No Censoring Applied']):
                try:
                    subject_fci = pd.read_csv(f"{subject}_avg_fc_per_window_{file_ext}.csv")
                    subject_fci.set_index(subject_fci.columns[0], inplace=True)
                    subject_fci = subject_fci.T
                    print(subject_fci)
                    group_FCI = pd.concat([group_FCI, pd.DataFrame({
                        'subject': [subject],
                         **{f'Window{i}': subject_fci[f'Window{i}'].values[0] for i in range(1, 21)},
                        'Pipeline': PipelineName,
                        'Censoring Status': pipeline_ext
                    })], ignore_index=True)                    
                    
                    IQMs = pd.read_csv(f"{subject}_fmri_processing_results_{file_ext}.csv")
                    group_metrics = pd.concat([group_metrics, pd.DataFrame({
                        'subject': [subject],
                        'FCI': IQMs['fc_inflation_spearman_rho'],
                        'FCFW': IQMs['fc_firstwindow'],
                        'bAbsAvgFC': IQMs['abs_avg_fc_whole_fc'],
                        'cAbsAvgFC': IQMs['abs_avg_fc_cortex'],
                        'sAbsAvgFC': IQMs['abs_avg_fc_subcortex'],
                        'bVE1': IQMs['ve1_whole'],
                        'cVE1': IQMs['ve1_cortex'],
                        'sVE1': IQMs['ve1_subcortex'],
                        'TSNR': IQMs['tsnr'],
                        'DVARS': IQMs['dvars'],
                        'Pipeline': PipelineName,
                        'Censoring Status': pipeline_ext,
                        'FD':fd_mean
                    })], ignore_index=True)
                    
                    # Load and process connectivity matrix
                    connectivity_matrix = pd.read_csv(f'schaef400_tian_FC_mat_{file_ext}.csv', index_col=0)
                    flattened_matrix = connectivity_matrix.values[np.triu_indices_from(connectivity_matrix, k=1)]
                    flattened_matrix = pd.Series(flattened_matrix)
                    flattened_matrix.index = [f"{connectivity_matrix.index[i]}_x_{connectivity_matrix.columns[j]}" 
                                               for i, j in zip(*np.triu_indices_from(connectivity_matrix, k=1))]

                    flattened_matrix = flattened_matrix.to_frame().T
                    flattened_matrix = flattened_matrix.loc[:, (flattened_matrix != 0).any()]
                    flattened_matrix.insert(0, 'subject', subject)
                    flattened_matrix.insert(0, 'Pipeline', PipelineName)
                    flattened_matrix.insert(0, 'Censoring Status', pipeline_ext)
                    flattened_matrix.insert(0, 'FD', fd_mean)
                    group_fc = pd.concat([group_fc, flattened_matrix], ignore_index=True)
                    print(IQMs)
                except Exception as e:
                    print(f"Error processing IQMs or connectivity matrix for {subject}: {e}")
            os.chdir(directory_regressions)
            
        #Save the group_fc for the pipeline
        subset_group_fc_censored = group_fc[(group_fc['Pipeline'] == PipelineName) & (group_fc['Censoring Status'] == 'Censoring Applied')]
        subset_group_fc_censored = subset_group_fc_censored.drop(columns=['FD', 'Censoring Status', 'Pipeline'])
        subset_group_fc_censored.T.to_csv(f"{directory_regressions}/{PipelineName}_censored_group_fc.csv", index=True)
        
        subset_group_fc_NOT_censored = group_fc[(group_fc['Pipeline'] == PipelineName) & (group_fc['Censoring Status'] == 'No Censoring Applied')]
        subset_group_fc_NOT_censored = subset_group_fc_NOT_censored.drop(columns=['FD', 'Censoring Status', 'Pipeline'])
        subset_group_fc_NOT_censored.T.to_csv(f"{directory_regressions}/{PipelineName}_NOT_censored_group_fc.csv", index=True)


    # Save results
    group_fc.to_csv(f"{step2direc}/group_fc.csv", index=False)
    group_metrics.to_csv(f"{step2direc}/group_metrics.csv", index=False)
    group_fd.to_csv(f"{step2direc}/group_fd.csv", index=False)
    group_FCI.to_csv(f"{step2direc}/group_FCI.csv", index=False)
else:
    group_fc = pd.read_csv("group_fc.csv", low_memory=False)
    group_metrics = pd.read_csv("group_metrics.csv")
    group_fd = pd.read_csv("group_fd.csv")
    group_FCI = pd.read_csv("group_FCI.csv")
    
os.chdir(step2direc)
if not os.path.exists('FC Inflation Per Pipeline'):
    os.makedirs('FC Inflation Per Pipeline')

group_FCI_long = pd.melt(group_FCI, id_vars=['subject', 'Pipeline', 'Censoring Status'], 
                         var_name='Window', value_name='FC')
group_FCI_long['Window'] = group_FCI_long['Window'].str.extract('(\d+)').astype(int)

    
group_FCI_long['Major Preprocessing Stream'] = group_FCI_long['Pipeline'].apply(
    lambda x: 'Single Echo Stream' if 'SE:' in x else
              ('Multi Echo with MEICA Stream' if 'ME:' in x and 'MEICA' in x else
              ('Multi Echo Stream' if 'ME:' in x else
              ''))
)

group_FCI_long['Major Preprocessing Stream'] = (
    '\n' + group_FCI_long['Major Preprocessing Stream'] + ' with ' + group_FCI_long['Censoring Status']
)

group_FCI_long['Additional ICA Denoising'] = group_FCI_long['Pipeline'].apply(
    lambda x: 'ICAAROMA' if 'AROMA' in x else
              ('ICAFIX' if 'FIX' in x else
              'No Additional ICA')
)

group_FCI_long['Additional Regressors'] = group_FCI_long['Pipeline'].apply(
    lambda x: '+24P+2P+GMSR' if '+24P+2P+GMSR' in x else
              ('+24P+2P+RIPTiDe' if '+24P+2P+RIPTiDe' in x else
              ('+24P+2P' if '+24P+2P' in x else
              ('+24P+RIPTiDe'if '+24P+RIPTiDe' in x else
              ('+24P' if '+24P' in x else 'Solid'))
)))


g = sns.relplot(data=group_FCI_long, 
                x='Window', 
                y='FC', 
                hue='Additional ICA Denoising', 
                col='Major Preprocessing Stream', 
                style='Additional Regressors',
                markers=True,
                palette='viridis',
                height=6, 
                aspect=.8,
                kind='line')

plt.xticks(ticks=range(group_FCI_long['Window'].min(), group_FCI_long['Window'].max() + 1), rotation=45)
plt.xlabel('Window')
plt.ylabel('Brain-wide FC')
for ax in g.axes.flat:
    ax.set_ylabel('Brain-wide Average FC')
    ax.set_xticks(range(group_FCI_long['Window'].min(), group_FCI_long['Window'].max() + 1))
    ax.set_xticklabels(range(group_FCI_long['Window'].min(), group_FCI_long['Window'].max() + 1), rotation=45)
    ax.set_ylim(0.00, 0.50)
plt.savefig(f'{step2direc}/Groupwise_FCI.png', bbox_inches='tight')
plt.close()

group_fd = group_fd.drop_duplicates(subset=['subject'], keep='last')
print(group_fd)
print(group_fd.shape)
print(group_fd.columns)

group_fc = group_fc.set_index(['Pipeline', 'Censoring Status', 'subject'])

print(group_fc)
print(group_fc.shape)
print(group_fc.columns)

os.chdir(step2direc)
if not os.path.isfile("QCFC_Results.csv"):

    qc_fc_cor = []

    for Pipeline in group_fc.index.get_level_values('Pipeline').unique():
        for Censoring_Status in group_fc.index.get_level_values('Censoring Status').unique():
            subset_fc = group_fc.xs((Pipeline, Censoring_Status), level=('Pipeline', 'Censoring Status'))
            subset_fc = subset_fc.dropna()
            fc_cols = subset_fc.columns[subset_fc.columns != 'FD']

            for fc in fc_cols:
                data_fc = subset_fc[fc]
                data_disp_mean = subset_fc['FD']
                correlation, p_value = spearmanr(data_fc, data_disp_mean)
                qc_fc_cor.append((Pipeline, Censoring_Status, fc, correlation, p_value))

    qc_fc_cor_df = pd.DataFrame(qc_fc_cor, columns=['Pipeline', 'Censoring Status', 'FC', 'Correlation with Head Motion', 'P-Value'])
    qc_fc_cor_df['Significance (Uncorrected p)'] = qc_fc_cor_df['P-Value'].apply(lambda x: '*' if x < 0.05 else 'ns')

    def apply_bh_correction(group):
        group['Corrected-P-Value'] = multipletests(group['P-Value'], method='fdr_bh')[1]
        return group

    qc_fc_cor_df = qc_fc_cor_df.groupby(['Pipeline', 'Censoring Status']).apply(apply_bh_correction).reset_index(drop=True)
    qc_fc_cor_df['Significance (Corrected p)'] = qc_fc_cor_df['Corrected-P-Value'].apply(lambda x: '*' if x < 0.05 else 'ns')

    # Display results
    print(qc_fc_cor_df)

    # Save results to CSV
    qc_fc_cor_df.to_csv(f'{step2direc}/QCFC_Results.csv', index=True)
    
else:
    qc_fc_cor_df = pd.read_csv("QCFC_Results.csv", low_memory=False)
    print(qc_fc_cor_df)

#Plot QC FC Corr (y) Hists for Each Pipe
dx = "Pipeline"
dy = 'Correlation with Head Motion'
ort = "v"
pal = "Set2"
sigma = 0.2
f, ax = plt.subplots(figsize=(10, 6))
ax = pt.RainCloud(x=dx, y=dy, data=qc_fc_cor_df, palette=pal, bw=sigma,
                      width_viol=0.55, ax=ax, orient=ort, hue='Censoring Status', alpha=0.5, dodge=True)
plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
plt.xticks(rotation=90)
plt.title(f"QC-FC")
plt.savefig(f'{step2direc}/QCFC.png', bbox_inches='tight')
plt.close(f)

qc_fc_overall = qc_fc_cor_df.groupby(['Pipeline', 'Censoring Status']).agg(
    Mean=('Correlation with Head Motion', 'mean'),
    Standard_Deviation=('Correlation with Head Motion', 'std')
).reset_index()

plt.figure(figsize=(12, 6))

sns.scatterplot(data=qc_fc_overall, 
                 x='Pipeline', 
                 y='Mean', 
                 hue='Censoring Status', 
                 style='Censoring Status', 
                 s=100, 
                 palette='deep')

for index, row in qc_fc_overall.iterrows():
    plt.errorbar(x=row['Pipeline'], 
                 y=row['Mean'], 
                 yerr=row['Standard_Deviation'], 
                 fmt='none', 
                 c='black', 
                 capsize=5, 
                 linestyle='--')

plt.xticks(rotation=90)
plt.ylim(-.25, .25)
plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
plt.title('QC-FC Correlations')
plt.ylabel("QC-FC Correlation (Spearman's rho)")
plt.legend(title='Censoring Status')
plt.savefig(f'{step2direc}/QCFC_comparison.png', bbox_inches='tight')
plt.close()

print("#########################################################")
print("Finishing QC-FC")
print("#########################################################")
print("Starting QC-FC Distance")

# Load and process flattened distance matrix for schaefer + tian
os.chdir(step2direc)
flattened_euc_dist_matrix = pd.read_csv("flattened_euclidean_dist_matrix_schae400_tian2.csv").T
flattened_euc_dist_matrix = flattened_euc_dist_matrix.rename(columns={flattened_euc_dist_matrix.columns[0]: 'Distance'})

# Map distances from euc dist to all qc-fc corrs. First, convert to long
qc_fc_cor_df_long = qc_fc_cor_df[['Pipeline', 'Censoring Status', 'FC', 'Correlation with Head Motion']]

qc_fc_cor_df_long['Distance'] = qc_fc_cor_df_long['FC'].map(
    lambda x: flattened_euc_dist_matrix.loc[x, 'Distance'] if x in flattened_euc_dist_matrix.index else None
)

def calculate_spearman(group):
    correlation, p_value = spearmanr(group['Correlation with Head Motion'], group['Distance'])
    return pd.Series({'QC-FC Distance Correlation': correlation, 'Distance P-Value': p_value})

QC_FC_Dist_Corrs = qc_fc_cor_df_long.groupby(['Pipeline', 'Censoring Status']).apply(calculate_spearman).reset_index()
print(QC_FC_Dist_Corrs)
QC_FC_Dist_Corrs.to_csv(f'{step2direc}/QC_FC_Dist_Corrs.csv', index=True)

plt.figure(figsize=(12, 6))
sns.scatterplot(data=QC_FC_Dist_Corrs, 
                 x='Pipeline', 
                 y='QC-FC Distance Correlation', 
                 hue='Censoring Status', 
                 style='Censoring Status', 
                 s=100, 
                 palette='deep')
plt.xticks(rotation=90)
plt.ylim(-.25, .5)
plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
plt.title('QC-FC Distance Correlations')
plt.ylabel("QC-FC Distance Correlation (Spearman's rho)")
plt.legend(title='Censoring Status')
plt.savefig(f'{step2direc}/QCFCDist_comparison.png', bbox_inches='tight')
plt.close(f)

print(group_metrics)
print(group_metrics.shape)
print(group_metrics.columns)

metrics = ['DVARS', 'TSNR', 'FCI', 'FCFW']
for metric in metrics:
    dx = "Pipeline"
    dy = metric
    ort = "v"
    pal = "Set2"
    sigma = 0.2
    f, ax = plt.subplots(figsize=(10, 6))
    ax = pt.RainCloud(x=dx, y=dy, data=group_metrics, palette=pal, bw=sigma,
                      width_viol=0.5, ax=ax, orient=ort, hue='Censoring Status', alpha=0.5, dodge=True)
    if metric == 'TSNR':
        ax.set_ylim(0, 1000)
    elif metric == 'DVARS':
        ax.set_ylim(0.0, 0.35)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    plt.xticks(rotation=90)
    plt.title(f"{metric} Across Pipelines")
    plt.savefig(f'{step2direc}/{metric}_comparison.png', bbox_inches='tight')
    plt.close(f)

#Now do for VE and FC Avg - (note - initially split by types)
#We will have to melt first
metrics_to_melt = ['bAbsAvgFC', 'cAbsAvgFC', 'sAbsAvgFC', 'bVE1', 'cVE1', 'sVE1', 'TSNR', 'DVARS']
long_format = pd.melt(group_metrics, id_vars=['subject', 'Pipeline', 'Censoring Status'], 
                      value_vars=metrics_to_melt, var_name='Metric', value_name='Value')
long_format['Coverage'] = long_format['Metric'].str[0]  # Get the prefix (b, c, s)
long_format['Metric'] = long_format['Metric'].str[1:]  # Remove the prefix (AbsAvgFC or VE1)
long_format = long_format[['subject', 'Pipeline', 'Censoring Status', 'Coverage', 'Metric', 'Value']]
long_format['Coverage and Censoring Status'] = long_format['Coverage'] + ': ' + long_format['Censoring Status']

long_format = pd.DataFrame(long_format)

for metric in ['VE1', 'AbsAvgFC']:
    longformat_subset=long_format
    longformat_subset = longformat_subset[longformat_subset['Metric'] == metric]
    print(longformat_subset.columns)
    dx = "Pipeline"
    dy = 'Value'
    ort = "v"
    pal = "Set2"
    sigma = 0.2
    f, ax = plt.subplots(figsize=(10, 6))
    ax = pt.RainCloud(x=dx, y=dy, hue='Coverage and Censoring Status', data=longformat_subset,
                      palette=pal, bw=sigma, width_viol=0.5, ax=ax, orient=ort,
                      alpha=0.5, dodge=True)
    plt.xticks(rotation=90)
    if metric == 'VE1':
        ax.set_ylim(0, 80)
    elif metric == 'AbsAvgFC':
        ax.set_ylim(0.0, 0.80)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    plt.title(f"{metric} Across Pipelines")
    plt.savefig(f'{step2direc}/{metric}_comparison.png', bbox_inches='tight')
    plt.close(f)
    
    #Then do for wholebrain ONLY per Alex's suggestions
    longformat_subset = longformat_subset[longformat_subset['Coverage'] == 'b']
    dx = "Pipeline"
    dy = 'Value'
    ort = "v"
    pal = "Set2"
    sigma = 0.2
    f, ax = plt.subplots(figsize=(10, 6))
    ax = pt.RainCloud(x=dx, y=dy, hue='Censoring Status', data=longformat_subset,
                      palette=pal, bw=sigma, width_viol=0.5, ax=ax, orient=ort,
                      alpha=0.5, dodge=True)
    plt.xticks(rotation=90)
    if metric == 'VE1':
        ax.set_ylim(0, 80)
    elif metric == 'AbsAvgFC':
        ax.set_ylim(0.0, 0.80)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    plt.title(f"{metric} Across Pipelines")
    plt.savefig(f'{step2direc}/Wholebrain_{metric}_comparison.png', bbox_inches='tight')
    plt.close(f)

