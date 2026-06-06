% extract_from_xlsx.m
% Extract sheet "工作表1" of 四種物質背景_light222_pH6_HOCl_20260313.xlsx
% into 6 per-compound .mat files for the HOCl experiment.
%
% Source: ../../四種物質背景_light222_pH6_HOCl_20260313.xlsx, sheet "工作表1"
% Output: ../data/<compound>.mat
%
% Block layout (per compound) in 工作表1:
%   row label_row     : compound name in col 1
%   row label_row + 2 : header row
%   rows label_row + 3 .. label_row + 11  : 9 data rows
%
% Column layout (1-indexed):
%   1  Time (min)
%   2  Energy (J) — FarUVC222 dose
%   3,4   C/C0, Range/2 — Cl/N = 2  (pH 6)
%   5,6   C/C0, Range/2 — Cl/N = 2.5 (pH 6)
%   7,8   C/C0, Range/2 — Cl/N = 3   (pH 6)
%   9,10  C/C0, Range/2 — UVC222 + HOCl (pH 7.5)
%   11    Energy (J) — UVC254 (HOCl run, different dose rate)
%   12,13 C/C0, Range/2 — UVC254 + HOCl (pH 7.5)
%
% Extracts conditions 3 (Cl/N=3), 4 (UVC222+HOCl), 5 (UVC254+HOCl).

this_file   = mfilename('fullpath');
scripts_dir = fileparts(this_file);
exp_dir     = fileparts(scripts_dir);          % .../HOCl
root_dir    = fileparts(exp_dir);              % .../Yang
data_dir    = fullfile(exp_dir, 'data');
if ~exist(data_dir, 'dir'); mkdir(data_dir); end

xlsx_name  = '四種物質背景_light222_pH6_HOCl_20260313.xlsx';
xlsx_path  = fullfile(root_dir, xlsx_name);
sheet_name = '工作表1';

fprintf('Reading %s [%s] ...\n', xlsx_name, sheet_name);
raw = readcell(xlsx_path, 'Sheet', sheet_name);

compounds = { ...
    'Atenolol',  1,  'Atenolol.mat'; ...
    'CBZ',       14, 'CBZ.mat';      ...
    'BA',        27, 'BA.mat';       ...
    'NB',        40, 'NB.mat';       ...
    '1,4-D',     53, '1,4-D.mat';    ...
    'DEET',      66, 'DEET.mat'      };

% [col_CC0, col_range, label, lamp, pH, energy_axis_field]
conds = { ...
    7,  8,  'Cl_2/N = 3, pH 6',      'FarUVC222', 6,   'energy_FarUVC_J'; ...
    9,  10, 'HOCl, pH 7.5 (UVC222)', 'FarUVC222', 7.5, 'energy_FarUVC_J'; ...
    12, 13, 'HOCl, pH 7.5 (UVC254)', 'UVC254',    7.5, 'energy_UVC254_J'  };

today_str = string(datetime('today','Format','yyyy-MM-dd'));

for k = 1:size(compounds,1)
    cname   = compounds{k,1};
    r_label = compounds{k,2};
    fname   = compounds{k,3};

    rows = (r_label + 3) : (r_label + 11);   % 9 data rows

    time_min        = cell2num(raw(rows, 1));
    energy_FarUVC_J = cell2num(raw(rows, 2));
    energy_UVC254_J = cell2num(raw(rows, 11));

    condS = struct('label',{},'lamp',{},'pH',{},'energy_axis',{}, ...
                   'CoverC0',{},'range',{});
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
    fprintf('  wrote %s (%s, %d conditions, %d time points)\n', ...
            fname, cname, numel(S.conditions), numel(S.time_min));
end

fprintf('\nDone. 6 files written to %s\n', data_dir);


% ========================================================================
function v = cell2num(c)
    v = nan(numel(c), 1);
    for i = 1:numel(c)
        x = c{i};
        if isnumeric(x) && isscalar(x)
            v(i) = x;
        elseif islogical(x) && isscalar(x)
            v(i) = double(x);
        end
    end
end
