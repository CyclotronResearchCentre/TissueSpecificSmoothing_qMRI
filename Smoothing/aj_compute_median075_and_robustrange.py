
#!/usr/bin/env python3
"""
qMRI Dataset: Aging Data from M.F. Callaghan

SUSAN brightness threshold (bt) calculation:
bt = 0.10 * (P98 - P2)

- No additional mask is applied.
- Only strictly positive, finite intensities are considered.
- One Excel and one CSV output are generated per modality.
"""

import os
import re
import glob
import numpy as np
import nibabel as nib
import pandas as pd

# --- Input dataset paths ---
indir_bids_qMRI = "/home/antoi/smoothing/Data/BIDS_AgingData"
infol_qMRI = "AJ-TSPOON"

root_dir = os.path.join(indir_bids_qMRI, "derivatives", infol_qMRI)

# --- Subject folders ---
sub_dirs = sorted([
    d for d in os.listdir(root_dir)
    if d.startswith("sub-")
    and os.path.isdir(os.path.join(root_dir, d))
])

nsub = len(sub_dirs)

# --- Modalities and output names ---
modalities = {
    "MTsat": "MTsat",
    "PDmap": "PD",
    "R1map": "R1",
    "R2starmap": "R2star"
}

# --- Results stored separately for each modality ---
results = {modality: [] for modality in modalities}

# --- Process subjects ---
for i, subj in enumerate(sub_dirs):

    subj_path = os.path.join(root_dir, subj, "anat")

    print(f"\nProcessing subject {i+1}/{nsub}: {subj}")

    # Search all NIfTI files once per subject
    all_files = glob.glob(
        os.path.join(subj_path, "**", "*.nii"),
        recursive=True
    )

    for modality, output_name in modalities.items():

        # Exclude gs_ files and match Mask_*MODALITY.nii
        regexp = re.compile(
            rf"^(?!.*gs_).*Mask_.*{re.escape(modality)}.*\.nii$"
        )

        file_list = sorted([
            f for f in all_files
            if regexp.search(os.path.basename(f))
        ])

        for nii_path in file_list:

            print(f"  {output_name}: {nii_path}")

            # --- Load NIfTI ---
            img = nib.load(nii_path).get_fdata()
            img_vec = img.flatten()

            # --- Count voxel categories ---
            n_pos = np.sum(img_vec > 0)
            n_zero = np.sum(img_vec == 0)
            n_neg = np.sum(img_vec < 0)
            n_nan_inf = np.sum(~np.isfinite(img_vec))

            # --- Select positive, finite intensities only ---
            valid_vals = img_vec[
                np.isfinite(img_vec) & (img_vec > 0)
            ]

            if valid_vals.size > 0:

                # --- Robust intensity range ---
                p2 = np.percentile(valid_vals, 2)
                p98 = np.percentile(valid_vals, 98)

                # --- SUSAN brightness threshold ---
                bt = 0.10 * (p98 - p2)

                median_val = np.median(valid_vals)

            else:
                p2 = np.nan
                p98 = np.nan
                bt = np.nan
                median_val = np.nan

            # --- Store results ---
            results[modality].append({
                "subject": subj,
                "nii_path": nii_path,
                "P2": p2,
                "P98": p98,
                "robust_range": p98 - p2 if valid_vals.size > 0 else np.nan,
                "bt": bt,
                "median": median_val,
                "bt_median075": 0.75 * median_val,
                "n_positive": int(n_pos),
                "n_zero": int(n_zero),
                "n_negative": int(n_neg),
                "n_nan_inf": int(n_nan_inf),
                "n_valid": int(valid_vals.size)
            })

            print(
                f"    P2={p2:.4f} | P98={p98:.4f} | "
                f"bt={bt:.4f}"
            )

# --- Export one Excel and CSV per modality ---
for modality, output_name in modalities.items():

    T = pd.DataFrame(results[modality])

    excel_path = os.path.join(
        root_dir, f"SUSAN_bt_{output_name}.xlsx"
    )

    csv_path = os.path.join(
        root_dir, f"SUSAN_bt_{output_name}.csv"
    )

    T.to_excel(excel_path, index=False)
    T.to_csv(csv_path, index=False)

    print(f"\nExported {output_name}:")
    print(f"  {excel_path}")
    print(f"  {csv_path}")
    print(f"  Number of maps: {len(T)}")

print("\nAll modalities processed successfully.")
