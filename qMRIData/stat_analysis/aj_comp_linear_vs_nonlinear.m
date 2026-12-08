%% TEST
% Charger les résultats SPM
load('E:\Master_Thesis\Data\BIDS_AgingData\derivatives\AJ-TSPOON_GLM_rft1_age_linear\PDmap_WM\SPM.mat');

% Exécuter le contraste
xCon = spm_contrasts(SPM, 1); % Remplacez 1 par l'index de votre contraste

% Calculer les p-values locales avec non-stationnarité => nope
[P, ~, ~, ~] = spm_T2P('T', xCon.Z, xCon.df, xCon.VM, xCon.xVol.M, 'nonst');

% nope 
con = xCon.xCon(1);  % Structure du 1er contraste
[P, ~, ~, ~] = spm_T2P(con, 'nonst');  % ✅ spm_T2P gère automatiquement T/F

% Sauvegarder les p-values locales
V = SPM.xVol.V;
V.fname = 'local_p_values.nii';
spm_write_vol(V, P);

% Visualiser les p-values locales
spm_orthviews('local_p_values.nii', [0.05 0.95]);

% Extraire les informations des clusters
clusters = spm_clusters(SPM.Z);
disp('P-values locales FWE pour chaque cluster :');
disp(clusters.FWEp);

% =============================================
%% Configuration du F-test entre GLM linéaire et non linéaire

% % Répertoires
% output_dir = 'E:\Master_Thesis\Data\BIDS_AgingData\derivatives\qMRI_results\Ftest_linear_vs_nonlinear';
% glm_nonlinear_dir = 'E:\Master_Thesis\Data\BIDS_AgingData\derivatives\AJ-TWS_GLM_rft1_age_nonlinear\MTsat_GM';
% 
% % Créer le répertoire de sortie s'il n'existe pas
% if ~exist(output_dir, 'dir')
%     mkdir(output_dir);
% end
% 
% % Initialiser le batch
% matlabbatch = {};
% 
% % Étape 1 : Spécifier le GLM non linéaire (qui inclut age et age²)
% matlabbatch{1}.spm.stats.factorial_design.dir = {output_dir};
% matlabbatch{1}.spm.stats.factorial_design.des.mreg.scans = {
%     fullfile(glm_nonlinear_dir, 'SPM.mat')
% };
% 
% % Étape 2 : Estimer le modèle
% matlabbatch{2}.spm.stats.fmri_est.spmmat(1) = cfg_dep('Factorial design specification: SPM.mat File', ...
%     substruct('.', 'val', '{}', {1}, '.', 'val', '{}', {1}, '.', 'val', '{}', {1}), ...
%     substruct('.', 'spmmat'));
% 
% matlabbatch{2}.spm.stats.fmri_est.write_residuals = 0;
% matlabbatch{2}.spm.stats.fmri_est.method.Classical = 1;
% 
% % Étape 3 : Définir le contraste F pour tester l'effet de age²
% % On suppose que les colonnes du design matrix sont :
% % [Intercept, Centered Age, Centered Squared Age, Sex, TIV, Scanner]
% matlabbatch{3}.spm.stats.con.spmmat(1) = cfg_dep('Model estimation: SPM.mat File', ...
%     substruct('.', 'val', '{}', {2}, '.', 'val', '{}', {1}, '.', 'val', '{}', {1}), ...
%     substruct('.', 'spmmat'));
% 
% matlabbatch{3}.spm.stats.con.consess{1}.fcon.name = 'F-test : age non-linéaire (age²) vs linéaire';
% matlabbatch{3}.spm.stats.con.consess{1}.fcon.weights = [
%     0 1 0 0 0 0  % Terme linéaire (Centered Age)
%     0 0 1 0 0 0  % Terme non linéaire (Centered Squared Age)
% ];
% matlabbatch{3}.spm.stats.con.consess{1}.fcon.sessrep = 'none';
% matlabbatch{3}.spm.stats.con.delete = 0;
% 
% % Exécuter le batch
% spm_jobman('run', matlabbatch);
% 
% % Afficher un message de confirmation
% disp('F-test terminé. Les résultats sont sauvegardés dans :');
% disp(output_dir);
% disp('Ouvrez le fichier spmF_XXXX.nii pour visualiser les résultats.');
% =============================================
