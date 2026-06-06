# Design — Extract ClN_ratios experiment data from xlsx into per-compound .mat files

**Date:** 2026-04-24
**Source file:** `四種物質背景_light_pH6_ClN2.5_20260122.xlsx`
**Source sheet:** `不同氯氮比`
**Output folder:** `ClN_ratios/data/`

## Goal

Read the `不同氯氮比` worksheet (6 compounds × 4 conditions) into 6 per-compound `.mat` files so downstream MATLAB plotting is fast, modular, and self-describing.

## Folder layout

```
Yang/
├── 四種物質背景_light_pH6_ClN2.5_20260122.xlsx
└── ClN_ratios/
    ├── data/
    │   ├── Atenolol.mat
    │   ├── CBZ.mat
    │   ├── BA.mat
    │   ├── NB.mat
    │   ├── 1,4D.mat
    │   └── DEET.mat
    ├── figures/
    └── scripts/
        └── extract_from_xlsx.m
```

## Source data structure (per compound block in the xlsx)

Each compound occupies 13 rows in the `不同氯氮比` sheet:

- label row (e.g., `Atenolol`)
- empty row
- header row
- 9 data rows (time points: 0, 0.5, 1, 2, 3, 5, 7, 10, 15 min)

Block start rows: Atenolol r1, CBZ r14, BA r27, NB r40, 1,4-d r53, DEET r66.

### 11 columns per block

| col | meaning |
|---|---|
| 1 | Time (min) — shared across all conditions |
| 2 | Energy (J) — shared by FarUVC222 conditions (Cl/N = 2, 2.5, 3) |
| 3 | Cl₂/N = 2 C/C₀ (FarUVC222, pH 6) |
| 4 | Range/2 (error half-width) |
| 5 | Cl₂/N = 2.5 C/C₀ (FarUVC222, pH 6) |
| 6 | Range/2 |
| 7 | Cl₂/N = 3 C/C₀ (FarUVC222, pH 6) |
| 8 | Range/2 |
| 9 | Energy (J) — UVC254 lamp (independent, different dose rate) |
| 10 | UVC254 + H₂O₂ C/C₀ (pH 7.5) |
| 11 | Range/2 |

## Output schema — per compound `.mat`

Each file contains one struct `S`:

```matlab
S.name               % e.g., 'Atenolol'
S.time_min           % 9x1, shared
S.energy_FarUVC_J    % 9x1, used by conditions 1..3
S.energy_UVC254_J    % 9x1 (NaN-padded), used by condition 4
S.conditions(1..4)   % struct array
  .label             % e.g., 'Cl₂/N = 2 (pH 6)'   — pH embedded per user choice
  .lamp              % 'FarUVC222' | 'UVC254'
  .pH                % 6 | 7.5
  .energy_axis       % 'energy_FarUVC_J' | 'energy_UVC254_J'  (string pointer)
  .CoverC0           % 9x1, NaN where no measurement
  .range             % 9x1, NaN where no measurement
S.source_file        % '四種物質背景_light_pH6_ClN2.5_20260122.xlsx'
S.source_sheet       % '不同氯氮比'
S.extracted_on       % '2026-04-24'
```

### Condition mapping

| i | label | lamp | pH | energy_axis |
|---|---|---|---|---|
| 1 | Cl_2/N = 2 (pH 6) | FarUVC222 | 6 | energy_FarUVC_J |
| 2 | Cl_2/N = 2.5 (pH 6) | FarUVC222 | 6 | energy_FarUVC_J |
| 3 | Cl_2/N = 3 (pH 6) | FarUVC222 | 6 | energy_FarUVC_J |
| 4 | UVC_{254} + H_2O_2 (pH 7.5) | UVC254 | 7.5 | energy_UVC254_J |

Labels use MATLAB TeX syntax (`_2`, `_{254}`) so subscripts render correctly in plot legends / titles with the default TeX interpreter.

## Design rationale (summary)

- **Struct + struct-array** beats flat variables, matrices, and tables: keeps metadata with data, enables `for i = 1:numel(S.conditions)` plotting loops.
- **`energy_axis` is a string pointer** (not a duplicated array): single source of truth; top-level axes can be corrected in one place.
- **`time_min` shared** at top level because all 4 conditions sample from the same nominal time grid; missing measurements become NaN.
- **`pH` embedded in both the numeric field and the label** (option B): numeric for filtering (`[S.conditions.pH]==6`), label for legend display.
- **Sheet 3 (ln C/C₀) is NOT extracted**: computed on demand as `log(S.conditions(i).CoverC0)` — single source of truth.
- **Sheet 1 (UV222 nm_BP2) is NOT extracted**: calculation/setup sheet, not time-series data.

## Extraction algorithm (extract_from_xlsx.m)

1. `readcell` the `不同氯氮比` sheet.
2. Define block start rows and compound names.
3. For each block, extract rows [start+3 : start+11] (9 data rows) × 11 columns.
4. Convert `missing` → `NaN`; build struct `S` per schema above.
5. `save(fullfile(output_dir, [filename, '.mat']), 'S')`.

## Verification plan

- Load each of the 6 `.mat` files, confirm:
  - `numel(S.conditions) == 4`
  - `length(S.time_min) == 9` and matches `[0; 0.5; 1; 2; 3; 5; 7; 10; 15]`
  - Row-0 C/C₀ values all equal 1 (normalization anchor)
  - Sample spot-check: Atenolol condition 1 (Cl/N=2) CoverC0[2] should be 0.2819
  - Sample spot-check: Atenolol condition 4 (H₂O₂) CoverC0[4] should be 0.0876

## Out of scope

- Plotting scripts (separate step once `.mat` files exist and are verified).
- Sheet 3 (ln C/C₀) extraction.
- Sheet 1 (calculation sheet) extraction.
- Other experiment folders (future: `different_pH/`, etc., following same schema).
