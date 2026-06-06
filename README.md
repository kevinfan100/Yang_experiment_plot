# Yang Experiment Plot

光降解（photo-degradation）化學實驗的資料萃取與繪圖專案。將原始 Excel 量測資料萃取成 per-compound 的 MATLAB `.mat` struct，再產生發表品質的 C/C₀ 曲線圖。

涵蓋 **4 組實驗** × **6 種化合物**：

- **化合物（compounds）**：Atenolol、CBZ（Carbamazepine）、BA、NB（Nitrobenzene）、1,4-D（1,4-Dioxane）、DEET
- **光源（lamps）**：FarUVC222、UVC254

---

## 實驗總覽

| 實驗資料夾 | 主題 | 來源 xlsx / sheet | 條件（conditions） | 繪圖腳本 |
|---|---|---|---|---|
| `ClN_ratios/` | 不同氯氮比 | `四種物質背景_light_pH6_ClN2.5_20260122.xlsx` / `不同氯氮比` | Cl₂/N = 2、2.5、3（pH 6）＋ UVC254+H₂O₂（pH 7.5） | `plot_CoverC0_vs_Energy.m` |
| `pH_values/` | 不同 pH 值 | `四種物質背景_light_pH7_ClN2_202512.xlsx` / `不同PH值` | Cl₂/N = 2 在 pH 6、7、8.5 ＋ UVC254+H₂O₂（pH 7.5） | `plot_CoverC0_vs_Energy.m` |
| `HOCl/` | HOCl 比較 | `四種物質背景_light222_pH6_HOCl_20260313.xlsx` / `工作表1` | Cl₂/N = 3（pH 6）、UVC222+HOCl、UVC254+HOCl（pH 7.5） | `plot_CoverC0_vs_Energy.m` |
| `no_light_ClN/` | 無光對照（dark control） | `四種物質背景_nolight_pH7_ClN2_20251201.xlsx` / `工作表2` | 無光，Cl₂/N = 2、2.5、3（pH 7） | `plot_CoverC0_vs_Time.m` |

> 註：`no_light_ClN` 為暗反應對照，沒有 UV 光子能量，因此橫軸為 **Time (min)**；其餘三組橫軸為 **Photon Energy (J)**。

---

## 資料夾結構

每組實驗皆採相同模板：

```
<experiment>/
├── data/       # 6 個 .mat（每化合物一個）— 由 extract 腳本產生
├── figures/    # 6 張 .png（每化合物一張）— 由 plot 腳本產生，300 dpi
└── scripts/
    ├── extract_from_xlsx.m   # 原始 xlsx → per-compound .mat
    └── plot_*.m              # .mat → figures/*.png
```

專案根目錄另有：

```
Yang_experiment_plot/
├── docs/design/2026-04-24-xlsx-to-mat-design.md   # 資料萃取與 S struct schema 設計文件
├── 四種物質背景_light222_pH6_HOCl_20260313.xlsx     # HOCl 實驗來源檔（見下方溯源說明）
└── <四組實驗資料夾>
```

---

## Pipeline 流程

```
來源 .xlsx ──(extract_from_xlsx.m)──► data/*.mat ──(plot_*.m)──► figures/*.png
```

每個 `.mat` 內含一個 struct `S`（schema 詳見 `docs/design/2026-04-24-xlsx-to-mat-design.md`）：

```matlab
S.name            % 化合物名稱，e.g. 'Atenolol'
S.time_min        % 時間點（共用）
S.energy_*_J      % 光子能量軸（光照實驗才有）
S.conditions(1..N)% struct array：.label .lamp .pH .CoverC0 .range
S.source_file     % 溯源：來源 xlsx 檔名
S.source_sheet    % 溯源：sheet 名稱
S.extracted_on    % 萃取日期
```

### 重新產生圖檔

在 MATLAB 中切換到對應實驗的 `scripts/` 資料夾後執行繪圖腳本即可（腳本以 `mfilename` 自動解析相對路徑）：

```matlab
run('ClN_ratios/scripts/plot_CoverC0_vs_Energy.m')
```

若要從原始 xlsx 重新萃取 `.mat`，則先執行對應的 `extract_from_xlsx.m`（需要該組的來源 xlsx，見下方）。

---

## 環境需求

- **MATLAB** R2020a 以上（使用 `readcell`、`datetime`、TeX interpreter）

---

## 資料溯源說明

四組實驗的來源 xlsx 中，目前**僅 `四種物質背景_light222_pH6_HOCl_20260313.xlsx`（HOCl）** 隨庫附上；其餘三個來源檔（`ClN_ratios`、`pH_values`、`no_light_ClN`）**未包含**在本庫中。

- 各組已萃取好的 `data/*.mat` 皆已就緒，**可直接重繪圖**，不需來源 xlsx。
- 僅在需要從頭重跑 `extract_from_xlsx.m` 時，才需自行備齊對應來源 xlsx。

---

## 版權

© 2026 kevinfan100. All rights reserved.（未發表研究資料，未開放授權；如需使用請先聯繫。）
