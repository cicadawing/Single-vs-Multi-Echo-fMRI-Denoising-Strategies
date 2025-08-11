import sys
sys.path.append('/home/tconstab1/kg98_scratch/Toby/python_venv/lib/python3.9/site-packages/ptitprince/')
import PtitPrince as pt
import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from scipy.io import loadmat
import glob


KRR_Outdir='/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step3.BehaviourPrediction'
os.chdir(KRR_Outdir)

Pipelines=[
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
    "ME:MP+OC+MEICA+ICAFIX+24P+8P+RIPTiDe"
]

KRR_Vars = ['WASI-II Composite', 'WASI-II VC-T Score', 'WASI-II MR-T Score', 'BFI-II Extraversion', 'BFI-II Neuroticism', 
            'BFI-II Agreeableness', 'BFI-II Openness', 'BFI-II Conscientiousness']
KRR_Results_CrossValCorr = pd.DataFrame()
KRR_Results_COD = pd.DataFrame()

for Pipeline in Pipelines:
    for Censoring in ['Censoring Applied', 'No Censoring Applied']:
        if Censoring == 'Censoring Applied':
            print(f"Processing {Pipeline}+SR")
            os.chdir(os.path.join(f"{Pipeline}+SR"))
        else:
            print(f"Processing {Pipeline} - no SR")
            os.chdir(Pipeline)
        for i in range(1,31):
            print(f"Processing Repeated Fold, {i}")
            os.chdir(str(i))
            KRR_matfile = glob.glob('final_result*.mat')
            KRR_matfile = loadmat(KRR_matfile[0])
            optimal_acc = pd.DataFrame(KRR_matfile['optimal_acc'])
            optimal_acc.columns = KRR_Vars
            optimal_acc['Pipeline'] = Pipeline
            optimal_acc['Censoring Status'] = Censoring
            optimal_acc['KFold'] = range(1,11)
            optimal_acc['KFold Repeat'] = i
            optimal_acc_long = pd.melt(optimal_acc, id_vars=['Pipeline', 'Censoring Status', 'KFold Repeat', 'KFold'], 
                                   value_vars=KRR_Vars, var_name='Target', value_name="Value")
            KRR_Results_CrossValCorr = pd.concat([KRR_Results_CrossValCorr, optimal_acc_long], ignore_index=True)
            
            COD = (KRR_matfile['optimal_stats']['predictive_COD'])
            COD = pd.DataFrame(COD[0][0])*100 #unpack the nested array
            COD.columns = KRR_Vars
            COD['Pipeline'] = Pipeline
            COD['Censoring Status'] = Censoring
            COD['KFold'] = range(1,11)
            COD['KFold Repeat'] = i
            COD_long = pd.melt(COD, id_vars=['Pipeline', 'Censoring Status', 'KFold Repeat', 'KFold'], 
                                   value_vars=KRR_Vars, var_name='Target', value_name="Value")
            KRR_Results_COD = pd.concat([KRR_Results_COD, COD_long], ignore_index=True)
            os.chdir('..')
        os.chdir(KRR_Outdir)

KRR_Results_CrossValCorr['Pipeline'] = pd.Categorical(KRR_Results_CrossValCorr['Pipeline'], categories=Pipelines, ordered=True)
KRR_Results_COD['Pipeline'] = pd.Categorical(KRR_Results_COD['Pipeline'], categories=Pipelines, ordered=True)
KRR_Results_CrossValCorr.to_csv(f"Cross-Validated Accuracies (Correlation).csv")
KRR_Results_COD.to_csv(f"Predictive COD.csv")

#Average across repeats
KRR_Results_CrossValCorr_averaged = KRR_Results_CrossValCorr.groupby(['Pipeline', 'Censoring Status', 'Target', 'KFold'], as_index=False)['Value'].mean()
KRR_Results_COD_averaged = KRR_Results_COD.groupby(['Pipeline', 'Censoring Status', 'Target', 'KFold'], as_index=False)['Value'].mean()

KRR_Results_CrossValCorr_averaged.to_csv(f"Cross-Validated Accuracies (Correlation) Averaged.csv")
KRR_Results_COD_averaged.to_csv(f"Predictive COD Averaged.csv")

def plot_krr_results(data, title, filename):
    dx = "Pipeline"
    dy = "Value"
    f, ax = plt.subplots(figsize=(8.27, 11.69))
    sns.boxplot(x=dy, y=dx, data=data, palette='viridis', hue='Censoring Status', ax=ax, dodge=True, whis=1.5, showfliers=False)
    plt.grid(axis='y', color='gray', linestyle='--', linewidth=0.7)
    ax.axvline(x=0, color='red', linestyle='--', linewidth=1.5)
    ax.set_xlim(-0.1, 0.15)
    plt.xlabel('Cross-Validated Accuracies (Correlation)')
    plt.xticks(rotation=45)
    plt.title(title)
    plt.savefig(filename, bbox_inches='tight')
    plt.close(f)

# Plot Personality - drop WASI cols and average across BFI
KRR_Results_Personality = KRR_Results_CrossValCorr_averaged[KRR_Results_CrossValCorr_averaged['Target'].str.contains('BFI', na=False)]
KRR_Results_Personality = KRR_Results_Personality.groupby(['Pipeline', 'Censoring Status', 'KFold'], as_index=False)['Value'].mean()
plot_krr_results(KRR_Results_Personality, "Prediction of Personality", f'PredictionPersonalityONLY_KRR_Results_CrossValCorr_averaged.png')

# Plot Cognition - drop BFI cols (and composite) and average across BFI
KRR_Results_Cognition = KRR_Results_CrossValCorr_averaged[
    ~KRR_Results_CrossValCorr_averaged['Target'].str.contains('BFI', na=False) &
    ~KRR_Results_CrossValCorr_averaged['Target'].str.contains('Composite', na=False)
]
KRR_Results_Cognition = KRR_Results_Cognition.groupby(['Pipeline', 'Censoring Status', 'KFold'], as_index=False)['Value'].mean()
plot_krr_results(KRR_Results_Cognition, "Prediction of Cognition", f'PredictionCognitionONLY_KRR_Results_CrossValCorr_averaged.png')

# Plot both - drop composite and average
KRR_Results_Both = KRR_Results_CrossValCorr_averaged[~KRR_Results_CrossValCorr_averaged['Target'].str.contains('Composite', na=False)]
KRR_Results_Both = KRR_Results_Both.groupby(['Pipeline', 'Censoring Status', 'KFold'], as_index=False)['Value'].mean()
plot_krr_results(KRR_Results_Both, "Prediction of Personality and Cognition", f'PredictionPersonalityCognition_KRR_Results_CrossValCorr_averaged.png')

#And just for Matrix Reasoning
KRR_Results_MR = KRR_Results_CrossValCorr_averaged[KRR_Results_CrossValCorr_averaged['Target'].str.contains('WASI-II MR-T Score', na=False)]
KRR_Results_MR = KRR_Results_MR.groupby(['Pipeline', 'Censoring Status', 'KFold'], as_index=False)['Value'].mean()
plot_krr_results(KRR_Results_MR, "Prediction of WASI-II MR-T Score", f'PredictionMatrixR_KRR_Results_CrossValCorr_averaged.png')

