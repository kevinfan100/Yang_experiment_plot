% plot_CoverC0_vs_Time.m
%
% Same locked visual style as the vs-Energy plots in ClN_ratios/pH_values
% (see memory plot_template_ClN_ratios_CoverC0_vs_Energy.md), adapted for
% the dark-control experiment:
% — x-axis is Time (min) (no UV → no energy)
% — 3 conditions per compound (Cl/N = 2, 2.5, 3), no H2O2 reference
% — Atenolol's Cl/N=2 is all NaN (plot will show nothing for that series)

this_file   = mfilename('fullpath');
scripts_dir = fileparts(this_file);
exp_dir     = fileparts(scripts_dir);
data_dir    = fullfile(exp_dir, 'data');
fig_dir     = fullfile(exp_dir, 'figures');
if ~exist(fig_dir, 'dir'); mkdir(fig_dir); end

mat_files = { ...
    'Atenolol.mat', ...
    'CBZ.mat',      ...
    'BA.mat',       ...
    'NB.mat',       ...
    '1,4-D.mat',    ...
    'DEET.mat'      };

% ---- locked style knobs (same as vs-Energy) ----
font_name    = 'Times New Roman';
fs_label     = 26;
fs_tick      = 22;
fs_legend    = 18;
fs_annot     = 34;
marker_size  = 18;
line_lw      = 4;
err_lw       = 2.0;
err_cap      = 8;
axes_lw      = 3;

col_ClN2  = [0.27 0.45 0.77];
col_ClN25 = [0.93 0.49 0.19];
col_ClN3  = [0.17 0.60 0.27];

markers = {'s','^','d'};
colors  = {col_ClN2, col_ClN25, col_ClN3};

% 3 self-describing legend labels (user choice: option A)
leg_labels = { ...
    'w/o light, Cl_2/N_{molar} = 2',   ...
    'w/o light, Cl_2/N_{molar} = 2.5', ...
    'w/o light, Cl_2/N_{molar} = 3'    };

for k = 1:numel(mat_files)
    d = load(fullfile(data_dir, mat_files{k}));
    S = d.S;
    [~, basename, ~] = fileparts(mat_files{k});

    % ---- per-compound overrides -----------------------------------------
    %  xlim_max       : x-axis upper limit (min). Default 15 for this exp.
    %  ylim_top       : y-axis upper limit (default 1; raised for compounds
    %                   whose C/C0 exceeds 1 such as 1,4-D)
    %  legend_loc     : where the legend sits
    %  legend_skip_idx: condition indices to omit from the legend (e.g.
    %                   Atenolol's Cl/N=2 has no data)
    xlim_max        = 15;
    ylim_top        = 1.0;
    legend_loc      = 'northeast';
    legend_skip_idx = [];
    switch basename
        case 'CBZ'
            xlim_max = 10;
        case '1,4-D'
            ylim_top   = 1.2;
            legend_loc = 'southwest';
        case 'DEET'
            legend_loc = 'southwest';
        case 'Atenolol'
            legend_skip_idx = 1;   % Cl/N=2 series is all NaN
    end

    fig = figure('Color','white','Position',[100 80 1100 720], 'Visible','off');
    ax  = axes('Parent', fig); hold(ax,'on');

    h = gobjects(1,3);
    for i = 1:3
        c = S.conditions(i);
        x = S.time_min;
        y = c.CoverC0;
        e = c.range;

        h(i) = plot(ax, x, y, ...
            'LineStyle','--','LineWidth', line_lw, ...
            'Color', colors{i}, ...
            'Marker', markers{i},'MarkerSize', marker_size, ...
            'MarkerEdgeColor', colors{i},'MarkerFaceColor','none', ...
            'Clipping','off');

        errorbar(ax, x, y, e, ...
            'LineStyle','none','Marker','none', ...
            'Color', colors{i}, ...
            'LineWidth', err_lw,'CapSize', err_cap, ...
            'HandleVisibility','off','Clipping','off');
    end

    xlabel(ax,'Time (min)', ...
        'FontName',font_name,'FontSize',fs_label,'FontWeight','bold');
    ylabel(ax,'C/C_0', ...
        'FontName',font_name,'FontSize',fs_label,'FontWeight','bold');

    % Fixed x range per user choice (15 min default, 10 for CBZ)
    xlim(ax, [0, xlim_max]);
    ylim(ax, [0, ylim_top]);
    set(ax,'YTick', 0 : 0.2 : ylim_top);

    set(ax,'FontName',font_name,'FontSize',fs_tick,'FontWeight','bold', ...
           'LineWidth',axes_lw,'TickDir','out','TickLength',[0.018 0.02]);

    set(ax,'Box','off'); drawnow;
    xl = xlim(ax); yl = ylim(ax);
    line(ax,[xl(1) xl(2)],[yl(2) yl(2)],'Color','k','LineWidth',axes_lw, ...
         'Clipping','off','HandleVisibility','off');
    line(ax,[xl(2) xl(2)],[yl(1) yl(2)],'Color','k','LineWidth',axes_lw, ...
         'Clipping','off','HandleVisibility','off');

    % Filter out any condition indices the user doesn't want in the legend
    keep = setdiff(1:3, legend_skip_idx);
    legend(ax, h(keep), leg_labels(keep), 'Location', legend_loc, ...
        'FontName',font_name,'FontSize',fs_legend,'Interpreter','tex');
    legend(ax,'boxoff');

    text(ax, 0.98, 0.15, S.name, ...
        'Units','normalized', ...
        'FontName',font_name,'FontSize',fs_annot, ...
        'HorizontalAlignment','right','Interpreter','tex');

    hold(ax,'off'); drawnow;

    out_path = fullfile(fig_dir, [basename, '.png']);
    exportgraphics(fig, out_path, 'Resolution', 300);
    fprintf('  wrote %s\n', out_path);

    close(fig);
end

fprintf('\nDone. %d figures saved to %s\n', numel(mat_files), fig_dir);
