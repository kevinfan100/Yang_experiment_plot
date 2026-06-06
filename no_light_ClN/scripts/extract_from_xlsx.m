% extract_from_xlsx.m
% Extract the `工作表2` sheet (dark-control experiment) into 6 per-compound
% .mat files.
%
% Source : ../../四種物質背景_nolight_pH7_ClN2_20251201.xlsx, sheet "工作表2"
% Output : ../data/<compound>.mat
%
% Conditions per compound (all 3):
%   1. w/o light, Cl_2/N = 2   (dark chloramine)
%   2. w/o light, Cl_2/N = 2.5 (dark chloramine)
%   3. w/o light, Cl_2/N = 3   (dark chloramine)
%
% Schema difference vs ClN_ratios / pH_values:
% — No energy columns/fields (no UV photons delivered in the dark).
% — X-axis is purely time_min.
% — New structured fields per condition: Cl_N_ratio, lamp = 'none'.
%
% Sheet quirks handled:
% — First 3 compounds (Atenolol/CBZ/BA) have a blank row between the
%   compound label and the header row; last 3 (NB/1,4-d/DEET) do not.
% — Atenolol's Cl/N=2 column is present in the header but carries no data
%   (experiment not performed). Filled with NaN for schema uniformity.

this_file   = mfilename('fullpath');
scripts_dir = fileparts(this_file);
exp_dir     = fileparts(scripts_dir);
root_dir    = fileparts(exp_dir);
data_dir    = fullfile(exp_dir, 'data');
if ~exist(data_dir, 'dir'); mkdir(data_dir); end

xlsx_name  = '四種物質背景_nolight_pH7_ClN2_20251201.xlsx';
xlsx_path  = fullfile(root_dir, xlsx_name);
sheet_name = '工作表2';

fprintf('Reading %s [%s] ...\n', xlsx_name, sheet_name);
raw = readcell(xlsx_path, 'Sheet', sheet_name);

% {compound_name, label_row, header_offset (label+offset = header_row),
%  layout ('standard' or 'atenolol'), out_filename}
compounds = { ...
    'Atenolol',  1, 2, 'atenolol', 'Atenolol.mat'; ...
    'CBZ',       13, 2, 'standard', 'CBZ.mat';      ...
    'BA',        25, 2, 'standard', 'BA.mat';       ...
    'NB',        37, 1, 'standard', 'NB.mat';       ...
    '1,4-D',     48, 1, 'standard', '1,4-D.mat';    ...
    'DEET',      59, 1, 'standard', 'DEET.mat'      ...
};

N_DATA = 8;    % 8 time points per compound: 0, 1, 2, 3, 5, 7, 10, 15 min

today_str = string(datetime('today','Format','yyyy-MM-dd'));

for k = 1:size(compounds,1)
    cname      = compounds{k,1};
    r_label    = compounds{k,2};
    hdr_off    = compounds{k,3};
    layout     = compounds{k,4};
    fname      = compounds{k,5};

    r_header = r_label + hdr_off;
    r_data   = r_header + 1;
    rows     = r_data : r_data + N_DATA - 1;

    time_min = cell2num(raw(rows, 1));

    % --- per-condition CoverC0 + range pairs, depends on layout --------
    % Standard : [Time | C/C0_2  | Rg | C/C0_2.5 | Rg | C/C0_3 | Rg]
    % Atenolol : [Time | (empty) | C/C0_2.5 | Rg | C/C0_3 | Rg | (empty)]
    %            → Cl/N=2 series is NaN
    switch layout
        case 'standard'
            coverC0 = {cell2num(raw(rows,2)), cell2num(raw(rows,4)), cell2num(raw(rows,6))};
            ranges  = {cell2num(raw(rows,3)), cell2num(raw(rows,5)), cell2num(raw(rows,7))};
        case 'atenolol'
            coverC0 = {nan(N_DATA,1),         cell2num(raw(rows,3)), cell2num(raw(rows,5))};
            ranges  = {nan(N_DATA,1),         cell2num(raw(rows,4)), cell2num(raw(rows,6))};
    end

    labels  = {'w/o light, Cl_2/N_{molar} = 2', ...
               'w/o light, Cl_2/N_{molar} = 2.5', ...
               'w/o light, Cl_2/N_{molar} = 3'};
    ratios  = [2, 2.5, 3];

    condS = struct('label', {}, 'lamp', {}, 'pH', {}, 'Cl_N_ratio', {}, ...
                   'CoverC0', {}, 'range', {});
    for i = 1:3
        condS(i).label      = labels{i};
        condS(i).lamp       = 'none';
        condS(i).pH         = 7;
        condS(i).Cl_N_ratio = ratios(i);
        condS(i).CoverC0    = coverC0{i};
        condS(i).range      = ranges{i};
    end

    S = struct();
    S.name         = cname;
    S.time_min     = time_min;
    S.conditions   = condS;
    S.source_file  = xlsx_name;
    S.source_sheet = sheet_name;
    S.extracted_on = char(today_str);

    out_path = fullfile(data_dir, fname);
    save(out_path, 'S');
    fprintf('  wrote %s (compound "%s", %d conditions, %d time points%s)\n', ...
            fname, cname, numel(S.conditions), numel(S.time_min), ...
            ternary(strcmp(layout,'atenolol'), ' — Cl/N=2 all NaN', ''));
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

function out = ternary(cond, a, b)
    if cond; out = a; else; out = b; end
end
