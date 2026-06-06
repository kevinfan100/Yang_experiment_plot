% plot_CoverC0_vs_Energy.m
%
% Same locked style as ClN_ratios experiment (see memory file
% plot_template_ClN_ratios_CoverC0_vs_Energy.md) — adapted for the
% "different pH" experiment (Cl/N=2 at pH 6, 7, 8.5 + UVC254+H2O2 control).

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

% ---- locked style knobs (same as ClN_ratios) ----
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
col_H2O2  = [0.93 0.69 0.13];

markers = {'s','^','d','o'};
colors  = {col_ClN2, col_ClN25, col_ClN3, col_H2O2};

% ---- legend labels (pH values at end — no alignment padding needed) ----
leg_labels = { ...
    'Far UVC_{222nm}, Cl_2/N_{molar} = 2 in pH6',   ...
    'Far UVC_{222nm}, Cl_2/N_{molar} = 2 in pH7',   ...
    'Far UVC_{222nm}, Cl_2/N_{molar} = 2 in pH8.5', ...
    'UVC_{254nm}, 3 mg/L H_2O_2' };

for k = 1:numel(mat_files)
    d = load(fullfile(data_dir, mat_files{k}));
    S = d.S;

    fig = figure('Color','white','Position',[100 80 1100 720], 'Visible','off');
    ax  = axes('Parent', fig); hold(ax,'on');

    h = gobjects(1,4);
    for i = 1:4
        c = S.conditions(i);
        x = S.(c.energy_axis);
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

    xlabel(ax,'Photon energy emitted (J)', ...
        'FontName',font_name,'FontSize',fs_label,'FontWeight','bold');
    ylabel(ax,'C/C_0', ...
        'FontName',font_name,'FontSize',fs_label,'FontWeight','bold');

    % x driven by data max with 1.35x right-padding; y fixed to [0, 1]
    data_max_x = 0;
    for i2 = 1:numel(S.conditions)
        cc = S.conditions(i2);
        xx = S.(cc.energy_axis);
        valid = ~isnan(cc.CoverC0);
        if any(valid); data_max_x = max(data_max_x, max(xx(valid))); end
    end
    xlim(ax, [0, data_max_x * 1.35]);
    ylim(ax,[0 1]);
    set(ax,'YTick',0:0.2:1);

    set(ax,'FontName',font_name,'FontSize',fs_tick,'FontWeight','bold', ...
           'LineWidth',axes_lw,'TickDir','out','TickLength',[0.018 0.02]);

    set(ax,'Box','off'); drawnow;
    xl = xlim(ax); yl = ylim(ax);
    line(ax,[xl(1) xl(2)],[yl(2) yl(2)],'Color','k','LineWidth',axes_lw, ...
         'Clipping','off','HandleVisibility','off');
    line(ax,[xl(2) xl(2)],[yl(1) yl(2)],'Color','k','LineWidth',axes_lw, ...
         'Clipping','off','HandleVisibility','off');

    legend(ax, h, leg_labels, 'Location','northeast', ...
        'FontName',font_name,'FontSize',fs_legend,'Interpreter','tex');
    legend(ax,'boxoff');

    text(ax, 0.98, 0.15, S.name, ...
        'Units','normalized', ...
        'FontName',font_name,'FontSize',fs_annot, ...
        'HorizontalAlignment','right','Interpreter','tex');

    hold(ax,'off'); drawnow;

    [~, basename, ~] = fileparts(mat_files{k});
    out_path = fullfile(fig_dir, [basename, '.png']);
    exportgraphics(fig, out_path, 'Resolution', 300);
    fprintf('  wrote %s\n', out_path);

    close(fig);
end

fprintf('\nDone. %d figures saved to %s\n', numel(mat_files), fig_dir);
