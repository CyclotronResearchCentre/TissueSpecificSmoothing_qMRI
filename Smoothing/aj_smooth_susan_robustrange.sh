
#!/bin/bash

# --- Configuration ---
CSV="/home/antoi/smoothing/Data/BIDS_AgingData/derivatives/AJ-TSPOON/SUSAN_bt_robustrange_PD.csv"
FWHM=3.0

export FSLOUTPUTTYPE=NIFTI_GZ

# --- Compute dt from FWHM ---
dt=$(python3 -c "import numpy as np; print($FWHM/np.sqrt(8*np.log(2)))")

echo "Spatial parameter dt = $dt mm"

# --- Read CSV and run SUSAN ---
python3 - "$CSV" <<'PY' | while IFS=$'\t' read -r nii_path bt; do

import pandas as pd
import sys

df = pd.read_csv(sys.argv[1])

for _, row in df.iterrows():
    print(f"{row['nii_path']}\t{row['bt']}")

PY

    # Check input file
    if [[ ! -f "$nii_path" ]]; then
        echo "File not found: $nii_path"
        continue
    fi

    # Output filename
    out_nii="$(dirname "$nii_path")/susan_robustrange_$(basename "${nii_path%.nii.gz}" .nii).nii.gz"

    echo "--------------------------------------------------"
    echo "Input:  $nii_path"
    echo "BT:     $bt"
    echo "DT:     $dt"
    echo "Output: $out_nii"
    echo "--------------------------------------------------"

    # Run SUSAN
    susan "$nii_path" "$bt" "$dt" 3 0 0 "$out_nii"

done
