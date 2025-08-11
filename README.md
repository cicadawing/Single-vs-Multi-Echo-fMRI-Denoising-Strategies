We compared 60 multi-echo (ME) and 30 single-echo (SE) rsfMRI preprocessing pipelines in 358 healthy adults. Pipelines included ICA-AROMA, FIX, ME-ICA, and ME-optimum combination, with or without additional nuisance regression (Friston 24P, CSF/WM, global mean signal regression [GMSR], or RAPIDTIDE). ME generally outperformed SE in denoising efficacy, but no single pipeline maximized both denoising and behaviour prediction. ME + AROMA + RIPTiDe offered a good compromise for both ME and SE.

Methods (Summary)
Goal: Compare ME vs SE denoising efficacy & impact on brain–behaviour prediction.
ICA approaches: AROMA, FIX, ME-ICA, ME-optimum combination.
ICA combinations: Not sequential; instead, ran MELODIC once, applied all ICA classifications to the same mixing matrix, and denoised with fsl_regfilt.

Additional regressors:
+24P = Friston 24 motion parameters
+2P = CSF & WM mean signals (with expansion)
+GMSR = Global mean signal regression + expansions
RIPTiDe =  GMSR alternative

Quality control: Participants removed if failing behavioural attention checks, fMRIPrep, or excessive motion.

This work builds on the dedication and discoveries of the scientists annd software developers who came before us. 
