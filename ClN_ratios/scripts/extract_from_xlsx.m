% extract_from_xlsx.m
% Extract the `不同氯氮比` worksheet into 6 per-compound .mat files.
%
% Source : ../../四種物質背景_light_pH6_ClN2.5_20260122.xlsx, sheet "不同氯氮比"
% Output : ../data/<compound>.mat
%
% Each output .mat contains a struct S — see spec at
% docs/design/2026-04-24-xlsx-to-mat-design.md

this_file = mfilename('fullpath');
scripts_dir = fileparts(this_file);
exp_dir = fileparts(scripts_dir);              % .../ClN_ratios
root_dir = fileparts(exp_dir);                 % .../Yang
data_dir = fullfile(exp_dir, 'data');
if ~exist(data_dir, 'dir'); mkdir(data_dir); end

xlsx_name = '四種物質背景_light_pH6_ClN2.5_20260122.xlsx';
xlsx_path = fullfile(root_dir, xlsx_name);
sheet_name = '不同氯氮比';

fprintf('Reading %s [%s] ...\n', xlsx_name, sheet_name);
raw = readcell(xlsx_path, 'Sheet', sheet_name);

% ---- Block definitions -------------------------------------------------
% Each compound occupies 13 rows; data rows = label_row+3 .. label_row+11.
compounds = { ...
    'Atenolol',   1,  'Atenolol.mat'; ...
    'CBZ',        14, 'CBZ.mat';      ...
    'BA',         27, 'BA.mat';       ...
    'NB',         40, 'NB.mat';       ...
    '1,4-D',      53, '1,4-D.mat';    ...
    'DEET',       66, 'DEET.mat'      ...
};

% ---- Condition mapping (columns within each block) ---------------------
% [col_CoverC0, col_range, label,                     lamp,        pH,  energy_axis]
conds = { ...
    3,  4,  'Cl_2/N = 2 (pH 6)',      'FarUVC222', 6,   'energy_FarUVC_J'; ...
    5,  6,  'Cl_2/N = 2.5 (pH 6)',    'FarUVC222', 6,   'energy_FarUVC_J'; ...
    7,  8,  'Cl_2/N = 3 (pH 6)',      'FarUVC222', 6,   'energy_FarUVC_J'; ...
    10, 11, 'UVC_{254} + H_2O_2 (pH 7.5)', 'UVC254',   7.5, 'energy_UVC254_J'  ...
};

today_str = string(datetime('today','Format','yyyy-MM-dd'));

for k = 1:size(compounds,1)
    cname   = compounds{k,1};
    r_label = compounds{k,2};
    fname   = compounds{k,3};

    r_data = r_label + 3;       % first data row
    rows   = r_data : r_data + 8;   % 9 data rows

    % --- shared axes ---
    time_min        = cell2num(raw(rows, 1));
    energy_FarUVC_J = cell2num(raw(rows, 2));
    energy_UVC254_J = cell2num(raw(rows, 9));

    % --- per-condition struct array ---
    condS = struct('label', {}, 'lamp', {}, 'pH', {}, 'energy_axis', {}, ...
                   'CoverC0', {}, 'range', {});
    for i = 1:size(conds,1)
        condS(i).label       = conds{i,3};
        condS(i).lamp        = conds{i,4};
        condS(i).pH          = conds{i,5};
        condS(i).energy_axis = conds{i,6};
        condS(i).CoverC0     = cell2num(raw(rows, conds{i,1}));
        condS(i).range       = cell2num(raw(rows, conds{i,2}));
    end

    S = struct();
    S.name             = cname;
    S.time_min         = time_min;
    S.energy_FarUVC_J  = energy_FarUVC_J;
    S.energy_UVC254_J  = energy_UVC254_J;
    S.conditions       = condS;
    S.source_file      = xlsx_name;
    S.source_sheet     = sheet_name;
    S.extracted_on     = char(today_str);

    out_path = fullfile(data_dir, fname);
    save(out_path, 'S');
    fprintf('  wrote %s (compound "%s", %d conditions, %d time points)\n', ...
            fname, cname, numel(S.conditions), numel(S.time_min));
end

fprintf('\nDone. 6 files written to %s\n', data_dir);


% ========================================================================
function v = cell2num(c)
% Convert a cell array of numeric / missing values into a double column vector.
% Missing, empty, or non-numeric entries become NaN.
    v = nan(numel(c), 1);
    for i = 1:numel(c)
        x = c{i};
        if isnumeric(x) && isscalar(x)
            v(i) = x;
        elseif islogical(x) && isscalar(x)
            v(i) = double(x);
        end
        % anything else (missing, text, empty) stays NaN
    end
end
