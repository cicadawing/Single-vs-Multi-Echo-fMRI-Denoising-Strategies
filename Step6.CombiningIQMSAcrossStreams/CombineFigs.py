import sys
sys.path.append('/home/tconstab1/kg98_scratch2/oldscratch/Toby/python_venv/lib/python3.9/site-packages/ptitprince/')
import PtitPrince as pt
import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

#Display FCI first

SE_FCI= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices/group_FCI.csv', low_memory=False)
ME_FCI= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices/group_FCI.csv', low_memory=False)

Merged_FCI = pd.concat([SE_FCI, ME_FCI], axis=0)  #stack rows
Merged_FCI_long = pd.melt(Merged_FCI, id_vars=['subject', 'Pipeline', 'Censoring Status'], 
                         var_name='Window', value_name='FC')
print(Merged_FCI_long)
Merged_FCI_long['Window'] = Merged_FCI_long['Window'].str.extract('(\d+)').astype(int)

    
Merged_FCI_long['Major Preprocessing Stream'] = Merged_FCI_long['Pipeline'].apply(
    lambda x: 'Single Echo Stream' if 'SE:' in x else
              ('Multi Echo OC + MEICA Stream' if 'ME:' in x and 'MEICA' in x else
              ('Multi Echo OC Stream' if 'ME:' in x else
              ''))
)

Merged_FCI_long['Additional ICA Denoising'] = Merged_FCI_long['Pipeline'].apply(
    lambda x: 'ICAAROMA' if 'AROMA' in x else
              ('ICAFIX' if 'FIX' in x else
              'No Additional ICA')
)

Merged_FCI_long['Additional Regressors'] = Merged_FCI_long['Pipeline'].apply(
    lambda x: '+24P+8P+GMSR' if '+24P+8P+GMSR' in x else
              ('+24P+8P+RIPTiDe' if '+24P+8P+RIPTiDe' in x else
              ('+24P+8P' if '+24P+8P' in x else
              ('+24P+RIPTiDe'if '+24P+RIPTiDe' in x else
              ('+24P' if '+24P' in x else 'Solid'))
)))

Merged_FCI_long_new = Merged_FCI_long

Merged_FCI_long_new['Pipeline'] = Merged_FCI_long_new['Additional ICA Denoising'] + " | " + Merged_FCI_long_new['Additional Regressors']
unique_pipelines = Merged_FCI_long['Pipeline'].unique()
line_styles = [(2, 2), (4, 2), (6, 2), (1, 1)] * (len(unique_pipelines) // 4 + 1) 
markers_list = ['o', 's', 'D', 'v', '^', '<', '>', 'p', '*', 'X'] * (len(unique_pipelines) // 10 + 1)

style_dict = {pipeline: dash for pipeline, dash in zip(unique_pipelines, line_styles)}
marker_dict = {pipeline: marker for pipeline, marker in zip(unique_pipelines, markers_list)}

for censor_status in ('No Censoring Applied', 'Censoring Applied'):
    Merged_FCI_long_filtered = Merged_FCI_long[Merged_FCI_long['Censoring Status'] != censor_status]

    g = sns.relplot(
        data=Merged_FCI_long_filtered, 
        x='Window', 
        y='FC', 
        hue='Pipeline',  
        style='Pipeline', 
        markers=marker_dict, 
        dashes=style_dict,
        col='Major Preprocessing Stream', 
        palette='viridis',  
        height=6, 
        aspect=0.8,
        kind='line'
    )

    plt.xticks(
        ticks=range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1),
        rotation=45
    )
    plt.xlabel('Window')
    plt.ylabel('Brain-wide FC')

    for ax in g.axes.flat:
        ax.set_ylabel('Brain-wide Average FC')
        ax.set_xticks(range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1))
        ax.set_xticklabels(range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1), rotation=45)
        ax.set_ylim(0.00, 0.50)

    plt.savefig(f'Groupwise_FCI_{censor_status}_NEW.png', bbox_inches='tight')
    plt.close()


for censor_status in ('No Censoring Applied', 'Censoring Applied'):
    Merged_FCI_long_filtered= pd.DataFrame(Merged_FCI_long[Merged_FCI_long['Censoring Status'] != censor_status])
    g = sns.relplot(data=Merged_FCI_long_filtered, 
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
    plt.xticks(ticks=range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1), rotation=45)
    plt.xlabel('Window')
    plt.ylabel('Brain-wide FC')
    for ax in g.axes.flat:
      ax.set_ylabel('Brain-wide Average FC')
      ax.set_xticks(range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1))
      ax.set_xticklabels(range(Merged_FCI_long_filtered['Window'].min(), Merged_FCI_long_filtered['Window'].max() + 1), rotation=45)
      ax.set_ylim(0.00, 0.50)
    plt.savefig(f'Groupwise_FCI {censor_status}.png', bbox_inches='tight')
    plt.close()


#Then move onto other metrics
SE_group_IQMs = pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices/group_metrics.csv')
ME_group_IQMs = pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices/group_metrics.csv')

print('SE IQMS')
print(SE_group_IQMs)
print(SE_group_IQMs.shape)
print('ME IQMS')
print(ME_group_IQMs)
print(ME_group_IQMs.shape)

Merged_IQMData = pd.concat([SE_group_IQMs, ME_group_IQMs], axis=0)  #stack rows
print('MERGED')
print(Merged_IQMData)
print(Merged_IQMData.shape)

pipeline_fig_order=[
    'SE:MP+24P',
    'SE:MP+24P+8P',
    'SE:MP+24P+8P+GMSR',
    'SE:MP+24P+RIPTiDe',
    'SE:MP+24P+8P+RIPTiDe',
    'SE:MP+ICAAROMA+24P',
    'SE:MP+ICAAROMA+24P+8P',
    'SE:MP+ICAAROMA+24P+8P+GMSR',
    'SE:MP+ICAAROMA+24P+RIPTiDe',
    'SE:MP+ICAAROMA+24P+8P+RIPTiDe',
    'SE:MP+ICAFIX+24P',
    'SE:MP+ICAFIX+24P+8P',
    'SE:MP+ICAFIX+24P+8P+GMSR',
    'SE:MP+ICAFIX+24P+RIPTiDe',
    'SE:MP+ICAFIX+24P+8P+RIPTiDe',
    "ME:MP+OC+24P",
    "ME:MP+OC+24P+8P",
    "ME:MP+OC+24P+8P+GMSR",
    "ME:MP+OC+24P+RIPTiDe",
    "ME:MP+OC+24P+8P+RIPTiDe",
    "ME:MP+OC+ICAAROMA+24P",
    "ME:MP+OC+ICAAROMA+24P+8P",
    "ME:MP+OC+ICAAROMA+24P+8P+GMSR",
    "ME:MP+OC+ICAAROMA+24P+RIPTiDe",
    "ME:MP+OC+ICAAROMA+24P+8P+RIPTiDe",
    "ME:MP+OC+ICAFIX+24P",
    "ME:MP+OC+ICAFIX+24P+8P",
    "ME:MP+OC+ICAFIX+24P+8P+GMSR",
    "ME:MP+OC+ICAFIX+24P+RIPTiDe",
    "ME:MP+OC+ICAFIX+24P+8P+RIPTiDe",
    "ME:MP+OC+MEICA+24P",
    "ME:MP+OC+MEICA+24P+8P",
    "ME:MP+OC+MEICA+24P+8P+GMSR",
    "ME:MP+OC+MEICA+24P+RIPTiDe",
    "ME:MP+OC+MEICA+24P+8P+RIPTiDe",
    "ME:MP+OC+MEICA+ICAAROMA+24P",
    "ME:MP+OC+MEICA+ICAAROMA+24P+8P",
    "ME:MP+OC+MEICA+ICAAROMA+24P+8P+GMSR",
    "ME:MP+OC+MEICA+ICAAROMA+24P+RIPTiDe",
    "ME:MP+OC+MEICA+ICAAROMA+24P+8P+RIPTiDe",
    "ME:MP+OC+MEICA+ICAFIX+24P",
    "ME:MP+OC+MEICA+ICAFIX+24P+8P",
    "ME:MP+OC+MEICA+ICAFIX+24P+8P+GMSR",
    "ME:MP+OC+MEICA+ICAFIX+24P+RIPTiDe",
    "ME:MP+OC+MEICA+ICAFIX+24P+8P+RIPTiDe",
]
#Now plot for available metrics
#Get rid of bVE1 and bAbsAvgFC etc - just name VE1 etc. The b was initially an indicator that the metric was derived from the wholebrain
Merged_IQMData.rename(columns={'bVE1': 'VE1', 'bAbsAvgFC': 'Absolute Average FC'}, inplace=True)
Merged_IQMData['Pipeline'] = pd.Categorical(Merged_IQMData['Pipeline'], categories=pipeline_fig_order, ordered=True)
Merged_IQMData_Sorted = Merged_IQMData.sort_values('Pipeline')

metrics = ['DVARS', 'TSNR', 'FCI', 'FCFW', 'VE1', 'Absolute Average FC']
for metric in metrics:
    dx = "Pipeline"
    dy = metric
    ort = "h"
    pal = "viridis"
    sigma = 0.2
    f, ax = plt.subplots(figsize=(8.27, 11.69))
    ax = pt.RainCloud(x=dx, y=dy, data=Merged_IQMData_Sorted, palette=pal, bw=sigma,
                      width_viol=0.5, ax=ax, orient=ort, hue='Censoring Status', alpha=0.5, dodge=True, box_showfliers=False)
    if metric == 'FCI':
        ax.axvline(x=0, color='red', linestyle='--', linewidth=1.5)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    plt.xticks(rotation=45)
    plt.title(f"{metric} Across Pipelines")
    plt.savefig(f'AllPipelines_{metric}_comparison.png', bbox_inches='tight')
    plt.close(f)
    
# Do the same for QCFC
SE_QCFC= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices/QCFC_Results.csv', low_memory=False)
ME_QCFC= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices/QCFC_Results.csv', low_memory=False)
print('SE QCFC')
print(SE_QCFC)
print(SE_QCFC.shape)
print('ME QCFC')
print(ME_QCFC)
print(ME_QCFC.shape)

Merged_QCFC = pd.concat([SE_QCFC, ME_QCFC], axis=0)  #stack rows
print('MERGED')
print(Merged_QCFC)
print(Merged_QCFC.shape)
Merged_QCFC['Pipeline'] = pd.Categorical(Merged_QCFC['Pipeline'], categories=pipeline_fig_order, ordered=True)
Merged_QCFC_Sorted = Merged_QCFC.sort_values('Pipeline')
print(Merged_QCFC_Sorted)
dx = "Pipeline"
dy = 'Correlation with Head Motion'
ort = "h"
pal = "viridis"
sigma = 0.2
f, ax = plt.subplots(figsize=(8.27, 11.69))
ax = pt.RainCloud(x=dx, y=dy, data=Merged_QCFC_Sorted, palette=pal, bw=sigma,
                      width_viol=0.55, ax=ax, orient=ort, hue='Censoring Status', alpha=0.5, dodge=True, box_showfliers=False)
plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
ax.axvline(x=0, color='red', linestyle='--', linewidth=1.5)
plt.xticks(rotation=45)
plt.title(f"QC-FC")
plt.savefig(f'QCFC.png', bbox_inches='tight')
plt.close(f)

#Now plot % significant QCFC
QCFC_Summaries = Merged_QCFC_Sorted.groupby(['Pipeline', 'Censoring Status']).apply(
    lambda group: pd.Series({
        'Uncorrected': (group['Significance (Uncorrected p)'].value_counts(normalize=True).get('*', 0) * 100),
        'Corrected': (group['Significance (Corrected p)'].value_counts(normalize=True).get('*', 0) * 100)
    })
).reset_index()

QCFC_Summaries = QCFC_Summaries.melt(
    id_vars=['Pipeline', 'Censoring Status'], 
    value_vars=['Uncorrected', 'Corrected'], 
    var_name='p-value', 
    value_name='Percentage'
)

plt.figure(figsize=(10, 10))
g = sns.catplot(
    data=QCFC_Summaries, 
    x='Percentage', 
    y='Pipeline', 
    hue='Censoring Status', 
    col='p-value', 
    kind='bar', 
    height=6, 
    aspect=1, 
)
for ax in g.axes.flat:
    ax.tick_params(axis='y', labelsize=8)

g.set_axis_labels("% Significant QC-FC Spearman Correlations", "Pipeline")
g.set(xticks=range(0, 101, 10))

# Save the plot as an image
g.savefig('QCFC%PSignif_Facet.png', bbox_inches='tight')




# AND the same for QCFC-Dist
SE_QCFCDist= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/SingleEcho/CODE_STEPS/Step2.Generate_Indices/QC_FC_Dist_Corrs.csv', low_memory=False)
ME_QCFCDist= pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step2.Generate_Indices/QC_FC_Dist_Corrs.csv', low_memory=False)
print('SE QCFC DIST')
print(SE_QCFCDist)
print(SE_QCFCDist.shape)
print('ME QCFC DIST')
print(ME_QCFCDist)
print(ME_QCFCDist.shape)
Merged_QCFCDist = pd.concat([SE_QCFCDist, ME_QCFCDist], axis=0)  #stack rows
print('MERGED')
print(Merged_QCFCDist)
print(Merged_QCFCDist.shape)
Merged_QCFCDist['Pipeline'] = pd.Categorical(Merged_QCFCDist['Pipeline'], categories=pipeline_fig_order, ordered=True)
Merged_QCFCDist_sorted = Merged_QCFCDist.sort_values('Pipeline')


plt.figure(figsize=(8.27, 11.69))
sns.scatterplot(data=Merged_QCFCDist_sorted, 
                 x='QC-FC Distance Correlation', 
                 y='Pipeline',
                 hue='Censoring Status', 
                 style='Censoring Status', 
                 s=100, 
                 palette='deep')
plt.xticks(rotation=45)
plt.xlim(-.25, .5)  
plt.grid(axis='x', color='gray', linestyle='--', linewidth=0.7)  
plt.axvline(x=0, color='red', linestyle='--', linewidth=1.5)
plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
plt.title('QC-FC Distance Correlations')
plt.xlabel("QC-FC Distance Correlation (Spearman's rho)")
plt.legend(title='Censoring Status')
plt.savefig(f'QCFCDist_comparison.png', bbox_inches='tight')
plt.close()

metrics = ['DVARS', 'VE1']
for metric in metrics:
    dx = "Pipeline"
    dy = metric
    ort = "h"
    pal = "viridis"
    sigma = 0.2
    f, ax = plt.subplots(figsize=(8.27, 11.69))
    ax = pt.RainCloud(x=dx, y=dy, data=Merged_IQMData_Sorted, palette=pal, bw=sigma,
                      width_viol=0.5, ax=ax, orient=ort, hue='Censoring Status', alpha=0.5, dodge=True, box_showfliers=False)
    if metric == 'FCI':
        ax.axvline(x=0, color='red', linestyle='--', linewidth=1.5)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    plt.xticks(rotation=45)
    plt.title(f"{metric} Across Pipelines")
    plt.savefig(f'AllPipelines_{metric}_comparison.png', bbox_inches='tight')
    plt.close(f)

#Now a df ranking these things
#DVARS, VE1, absolute mean QCFC and QCFC dist mean should be closest to 0 - as should the uncorrected/corrected QC FC edges
Merged_IQMData_Sorted_Grouped = (
    Merged_IQMData_Sorted.groupby(['Pipeline', 'Censoring Status'])
    .agg({'VE1': 'mean', 'TSNR': 'mean', 'DVARS': 'mean'})
    .abs()
    .reset_index()
)

Merged_IQMData_Sorted_Grouped.to_csv(f"Mean TSNR VE1 DVARs.csv")

ranking_order = {
    'VE1': True,   #lower better
    'DVARS': True, #lower better
    'TSNR': False  #higher better
}

for metric, ascending in ranking_order.items():
    Merged_IQMData_Sorted_Grouped[f'Ranked {metric}'] = Merged_IQMData_Sorted_Grouped[metric].rank(ascending=ascending, method='min')
    min_val = Merged_IQMData_Sorted_Grouped[metric].min()
    max_val = Merged_IQMData_Sorted_Grouped[metric].max()
    if ascending:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric}'] = (max_val - Merged_IQMData_Sorted_Grouped[metric]) / (max_val - min_val)
    else:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric}'] = (Merged_IQMData_Sorted_Grouped[metric] - min_val) / (max_val - min_val)

Merged_IQMData_Sorted_Grouped.to_csv(f"Mean TSNR VE1 DVARs.csv")


#Now do for QC FC
QCFC_Summaries = Merged_QCFC_Sorted.groupby(['Pipeline', 'Censoring Status']).apply(
    lambda group: pd.Series({
        'QCFC_Uncorrected': (group['Significance (Uncorrected p)'].value_counts(normalize=True).get('*', 0) * 100),
        'QCFC_Corrected': (group['Significance (Corrected p)'].value_counts(normalize=True).get('*', 0) * 100)
    })
).reset_index()

QCFC_Summaries.to_csv(f"Mean QCFC.csv")

Merged_IQMData_Sorted_Grouped = Merged_IQMData_Sorted_Grouped.merge(
    QCFC_Summaries, on=['Pipeline', 'Censoring Status'], how='left'
)

ranking_order = {
    'QCFC_Uncorrected': True,  #lower better
    'QCFC_Corrected': True     #lower better
}

for metric, ascending in ranking_order.items():
    Merged_IQMData_Sorted_Grouped[f'Rank {metric}'] = Merged_IQMData_Sorted_Grouped[metric].rank(ascending=ascending, method='min')
    
    min_val = Merged_IQMData_Sorted_Grouped[metric].min()
    max_val = Merged_IQMData_Sorted_Grouped[metric].max()

    if ascending:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric}'] = (max_val - Merged_IQMData_Sorted_Grouped[metric]) / (max_val - min_val)
    else:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric}'] = (Merged_IQMData_Sorted_Grouped[metric] - min_val) / (max_val - min_val)

Merged_IQMData_Sorted_Grouped.to_csv("Mean_QCFC_Ranked.csv", index=False)

# Assign Ranked FCI (Binarised)
Merged_IQMData_Sorted_Grouped['Rank FCI (Binarised)'] = np.where(
    Merged_IQMData_Sorted_Grouped['Pipeline'].str.contains('RIPTiDe|GMSR', case=False, na=False),
    1, 
    2
)

Merged_IQMData_Sorted_Grouped['Percentage Decrement FCI (Binarised)'] = np.where(
    Merged_IQMData_Sorted_Grouped['Pipeline'].str.contains('RIPTiDe|GMSR', case=False, na=False),
    1, 
    0
)

#Now for Merged_QCFCDist (Correlations) and  Merged_QCFC_Sorted
Merged_QCFCDist_Grouped = (
    Merged_QCFCDist.groupby(['Pipeline', 'Censoring Status'])
    .agg({'QC-FC Distance Correlation': 'mean'})
    .abs()
    .reset_index()
)

Merged_IQMData_Sorted_Grouped = Merged_IQMData_Sorted_Grouped.merge(
    Merged_QCFCDist_Grouped, on=['Pipeline', 'Censoring Status'], how='left'
)

Merged_IQMData_Sorted_Grouped['Rank QC-FC Distance Correlation'] = (
    Merged_IQMData_Sorted_Grouped['QC-FC Distance Correlation'].rank(ascending=True, method='min')
)

min_val = Merged_IQMData_Sorted_Grouped['QC-FC Distance Correlation'].min()
max_val = Merged_IQMData_Sorted_Grouped['QC-FC Distance Correlation'].max()

Merged_IQMData_Sorted_Grouped[f'Percentage Decrement QC-FC Distance Correlation'] = (max_val - Merged_IQMData_Sorted_Grouped['QC-FC Distance Correlation']) / (max_val - min_val)

Merged_IQMData_Sorted_Grouped.to_csv("Mean_QCFC_Dist_Ranked.csv", index=False)

Merged_IQMData_Sorted_Grouped = Merged_IQMData_Sorted_Grouped.loc[
    :, Merged_IQMData_Sorted_Grouped.columns.str.contains('Pipe|Censor|Rank|Percent', case=False, na=False)
]

Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Rank'] = Merged_IQMData_Sorted_Grouped.loc[
    :, Merged_IQMData_Sorted_Grouped.columns.str.contains('Rank')
].mean(axis=1)

Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Rank - Not Considering FCI'] = Merged_IQMData_Sorted_Grouped.loc[
    :, Merged_IQMData_Sorted_Grouped.columns[
        Merged_IQMData_Sorted_Grouped.columns.str.contains('Rank') &
        ~Merged_IQMData_Sorted_Grouped.columns.str.contains('FCI')
    ]
].mean(axis=1)


Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Percent Decrement'] = Merged_IQMData_Sorted_Grouped.loc[
    :, Merged_IQMData_Sorted_Grouped.columns.str.contains('Percent')
].mean(axis=1)

Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Percent Decrement - Not Considering FCI'] = Merged_IQMData_Sorted_Grouped.loc[
    :, Merged_IQMData_Sorted_Grouped.columns[
        Merged_IQMData_Sorted_Grouped.columns.str.contains('Percent') &
        ~Merged_IQMData_Sorted_Grouped.columns.str.contains('FCI')
    ]
].mean(axis=1)


#Now incorporate behavioural prediction data
KRR_Results_CrossValCorr_averaged = pd.read_csv('/home/tconstab1/kg98_scratch2/oldscratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step3.BehaviourPrediction/Cross-Validated Accuracies (Correlation).csv')

KRR_Results_CrossValCorr_averaged_grouped_WASI = (
    KRR_Results_CrossValCorr_averaged[KRR_Results_CrossValCorr_averaged['Target'].str.contains('MR-T|VC-T', na=False)]
    .groupby(['Pipeline', 'Censoring Status'])
    .agg(Mean_WASI_Value=('Value', 'mean'))
    .abs()
    .reset_index()
)

KRR_Results_CrossValCorr_averaged_grouped_BFI = (
    KRR_Results_CrossValCorr_averaged[KRR_Results_CrossValCorr_averaged['Target'].str.contains('BFI', na=False)]
    .groupby(['Pipeline', 'Censoring Status'])
    .agg(Mean_BFI_Value=('Value', 'mean'))
    .abs()
    .reset_index()
)


Merged_IQMData_Sorted_Grouped = Merged_IQMData_Sorted_Grouped.merge(
    KRR_Results_CrossValCorr_averaged_grouped_WASI, on=['Pipeline', 'Censoring Status'], how='left'
).merge(
    KRR_Results_CrossValCorr_averaged_grouped_BFI, on=['Pipeline', 'Censoring Status'], how='left'
)

ranking_order = {
    'Mean_BFI_Value': False,  #higher better
    'Mean_WASI_Value': False  #higher better
}

for metric, ascending in ranking_order.items():
    Merged_IQMData_Sorted_Grouped[f'Rank {metric.replace("Mean_", "")} Prediction'] = (
        Merged_IQMData_Sorted_Grouped[metric].rank(ascending=ascending, method='min')
    )
    
    min_val = Merged_IQMData_Sorted_Grouped[metric].min()
    max_val = Merged_IQMData_Sorted_Grouped[metric].max()

    if ascending:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric} Prediction'] = (max_val - Merged_IQMData_Sorted_Grouped[metric]) / (max_val - min_val)
    else:
        Merged_IQMData_Sorted_Grouped[f'Percentage Decrement {metric} Prediction'] = (Merged_IQMData_Sorted_Grouped[metric] - min_val) / (max_val - min_val)

Merged_IQMData_Sorted_Grouped.to_csv("Mean_WASI_BFI_Ranked.csv", index=False)
    
Merged_IQMData_Sorted_Grouped['Overall Prediction Rank'] = Merged_IQMData_Sorted_Grouped.loc[:, Merged_IQMData_Sorted_Grouped.columns.str.contains('Rank.*Prediction', case=False, na=False)].mean(axis=1)

Merged_IQMData_Sorted_Grouped['Overall Prediction Percentage Decrement'] = Merged_IQMData_Sorted_Grouped.loc[:, Merged_IQMData_Sorted_Grouped.columns.str.contains('Percentage.*Prediction', case=False, na=False)].mean(axis=1)

Merged_IQMData_Sorted_Grouped = Merged_IQMData_Sorted_Grouped.loc[:, Merged_IQMData_Sorted_Grouped.columns.str.contains('Overall|Pipe|Censor|Rank|Percent', case=False, na=False)]

Merged_IQMData_Sorted_Grouped['Overall Rank'] = (Merged_IQMData_Sorted_Grouped['Overall Prediction Rank'] + Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Rank'])/2

Merged_IQMData_Sorted_Grouped['Overall Percentage Decrement'] = (Merged_IQMData_Sorted_Grouped['Overall Prediction Percentage Decrement'] + Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Percent Decrement'])/2

Merged_IQMData_Sorted_Grouped['Overall Rank - Not Considering FCI'] = (Merged_IQMData_Sorted_Grouped['Overall Prediction Rank'] + Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Rank - Not Considering FCI'])/2

Merged_IQMData_Sorted_Grouped['Overall Percentage Decrement - Not Considering FCI'] = (Merged_IQMData_Sorted_Grouped['Overall Prediction Percentage Decrement'] + Merged_IQMData_Sorted_Grouped['Overall Denoising Efficacy Percent Decrement - Not Considering FCI'])/2

Merged_IQMData_Sorted_Grouped.to_csv(f"Overall Pipeline Scores.csv")

