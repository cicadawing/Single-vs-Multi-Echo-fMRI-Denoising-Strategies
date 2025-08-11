 function run_KRR_repeats(PipelineName,FCMatrix)
    %% Pipeline name in format like SE:MP+24P
    %% TargetBehaviour is a csv containing subjects with the Big5 + WASI-II Composite
    %% FCMatrix is the FCMatrix for the pipeline whereby subjects are cols and ROIs are rows
    %% Covariates contain e.g. Sex, FD
    %% These files need to be read in and processed correctly i.e. in such a way that subjects are ordered correctly between one another
    %% Please see Github Documentation here:
    %% https://github.com/ThomasYeoLab/CBIG/tree/master/utilities/matlab/predictive_models/KernelRidgeRegression

    PipelineName = PipelineName;
    base_dir = '/scratch/kg98/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step3.BehaviourPrediction'; % '/home/tconstab1/kg98_scratch/Toby/WHOLEMBBP/workspace/PipelineComparisons/Multiecho/CODE_STEPS/Step3.BehaviourPrediction'; changed by Pri on 25/2 so everyone can run this script
    cd(base_dir);
    mkdir(PipelineName);
    cd(PipelineName);
    addpath(genpath('/scratch/kg98/Toby/utils/CBIG-master')); % '/home/tconstab1/kg98_scratch/Toby/utils/CBIG-master' - changed by Pri 25/2 so everyone can run script 

    %% Load and process the FC matrix
    FCMatrix_origcsv = readtable(FCMatrix, 'ReadVariableNames', true, 'HeaderLines', 1);
    SubjectList = strrep(FCMatrix_origcsv.Properties.VariableNames, '_', '-');
    SubjectList = SubjectList(~contains(SubjectList, 'subject'));
    numericVars = varfun(@isnumeric, FCMatrix_origcsv, 'OutputFormat', 'uniform'); % Sometimes, variable names have been saved as the first col
    feature_mat = table2array(FCMatrix_origcsv(:, numericVars)); 
    save('CBIG_predictor.mat', 'feature_mat');

    %% Load target behaviour, covariates, and FD
    TargetBehaviour_origcsv = readtable([base_dir, '/KRR_Targets.csv']);
    Covariates_origcsv = readtable([base_dir, '/KRR_Covars.csv']);
    FD_origcsv = unique(readtable([base_dir, '/KRR_FD.csv']), 'rows', 'stable');

    %% Filter and order data based on SubjectList
    isSubject = @(table, subj) table(ismember(table{:, 1}, subj), :);
    filteredTargetBehaviour = isSubject(TargetBehaviour_origcsv, SubjectList);
    filteredCovariates = isSubject(Covariates_origcsv, SubjectList);
    filteredFD = isSubject(FD_origcsv, SubjectList);

    [~, orderIdx] = ismember(filteredTargetBehaviour{:, 1}, SubjectList);
    filteredTargetBehaviour = filteredTargetBehaviour(orderIdx(orderIdx > 0), :);
    filteredCovariates = filteredCovariates(orderIdx(orderIdx > 0), :);
    filteredFD = filteredFD(orderIdx(orderIdx > 0), :);

    mergedCovs = outerjoin(filteredCovariates, filteredFD, 'Keys', 'subject', 'MergeKeys', true);

    %% Extract y cols
    y = table2array(filteredTargetBehaviour(:, 2:9));
    save('CBIG_y.mat', 'y');

    covariates = table2array(mergedCovs(:, {'framewise_disp_mean', 'Age', 'Sex'}));
    save('CBIG_covs.mat', 'covariates');
    
    for i = 1:30
    	%% Set up cross validation matrix
    	outstem = sprintf('%d_%s', i, PipelineName);
    	writecell(transpose(SubjectList), './modified_sublist.txt');
    	subject_list = 'modified_sublist.txt';
    	family_csv = 'none';
    	subject_header = '';
    	family_header = '';
    	num_folds = 10;
    	delimiter = ',';
    	seed = i;
    	outdir = sprintf('./%d', i);
    	sub_fold = CBIG_cross_validation_data_split( subject_list, family_csv, subject_header, family_header, num_folds, seed, outdir, delimiter );

    	%%   Run KRR
    	%%   CBIG_KRR_workflow_LITE( '', 1, sub_fold_file, y_file, ...
   	%%   covariate_file, feature_file, num_inner_folds, outdir, outstem, 'with_bias',...
    	%%   0, 'lambda_set_file', 'xxx/xxx/lambda_set_file.mat')

    	CBIG_KRR_workflow_LITE( '', 1, sprintf('./%d/no_relative_10_fold_sub_list.mat',i), 'CBIG_y.mat', ...
    	'CBIG_covs.mat', 'CBIG_predictor.mat', 10, outdir, outstem, 'with_bias',...
    	1, 'lambda_set_file', '/scratch/kg98/Toby/utils/CBIG-master/stable_projects/preprocessing/Li2019_GSR/KernelRidgeRegression/lambda_set.mat') %'/home/tconstab1/kg98_scratch/Toby/utils/CBIG-master/stable_projects/preprocessing/Li2019_GSR/KernelRidgeRegression/lambda_set.mat' - changed by Pri 25/2 so everyone can run script 
    end
end

