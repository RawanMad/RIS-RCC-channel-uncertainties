clc;
clear;

%% Plot parameters

N = 12;

SNR_dB = 10;

rho_imperfect = 0.9;

results_folder = 'ber_vs_I_results_mat_files';

SNR_name = strrep(sprintf('%g', SNR_dB), '.', 'p');

%% Result filenames

file_align_perfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N%d_rho10.mat', SNR_name, N));

file_align_imperfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N%d_rho09.mat', SNR_name, N));

file_rand_perfect = fullfile(results_folder, sprintf('ber_vs_I_risrand_SNR%s_N%d_rho10.mat', SNR_name, N));

file_rand_imperfect = fullfile(results_folder, sprintf('ber_vs_I_risrand_SNR%s_N%d_rho09.mat', SNR_name, N));

%% Check that all files exist

files = {
    file_align_perfect
    file_align_imperfect
    file_rand_perfect
    file_rand_imperfect
};

for idx_file = 1:numel(files)

    if ~isfile(files{idx_file})
        error('Result file not found:\n%s', files{idx_file});
    end

end

%% Load saved results

align_perfect = load(file_align_perfect);

align_imperfect = load(file_align_imperfect);

rand_perfect = load(file_rand_perfect);

rand_imperfect = load(file_rand_imperfect);

%% Check required variables

required_variables = {
    'I_dBW_vector'
    'BER_simulation'
    'BER_semi_UB'
    'BER_NNUB_simulation'
};

data_sets = {
    align_perfect
    align_imperfect
    rand_perfect
    rand_imperfect
};

data_names = {
    'phase-compensated RIS with perfect CSI'
    'phase-compensated RIS with imperfect CSI'
    'random-phase RIS with perfect CSI'
    'random-phase RIS with imperfect CSI'
};

for idx_data = 1:numel(data_sets)

    for idx_variable = 1:numel(required_variables)

        current_variable = required_variables{idx_variable};

        if ~isfield(data_sets{idx_data}, current_variable)
            error('Variable %s is missing from the %s result file.', current_variable, data_names{idx_data});
        end

    end

end

%% Check interference-power vectors

I_dBW_vector = align_perfect.I_dBW_vector;

if ~isequal(I_dBW_vector, align_imperfect.I_dBW_vector)
    error('The interference-power vectors in the aligned-RIS files are different.');
end

if ~isequal(I_dBW_vector, rand_perfect.I_dBW_vector)
    error('The interference-power vectors in the aligned- and random-RIS files are different.');
end

if ~isequal(I_dBW_vector, rand_imperfect.I_dBW_vector)
    error('The interference-power vectors in the result files are different.');
end

%% Extract hard-decision simulation results

sim_align_perfect = align_perfect.BER_simulation;

sim_align_imperfect = align_imperfect.BER_simulation;

sim_rand_perfect = rand_perfect.BER_simulation;

sim_rand_imperfect = rand_imperfect.BER_simulation;

%% Extract semi-analytical full-UB results

semi_align_perfect = align_perfect.BER_semi_UB;

semi_align_imperfect = align_imperfect.BER_semi_UB;

semi_rand_perfect = rand_perfect.BER_semi_UB;

semi_rand_imperfect = rand_imperfect.BER_semi_UB;

%% Extract NNUB simulation results

nnub_align_perfect = align_perfect.BER_NNUB_simulation;

nnub_align_imperfect = align_imperfect.BER_NNUB_simulation;

nnub_rand_perfect = rand_perfect.BER_NNUB_simulation;

nnub_rand_imperfect = rand_imperfect.BER_NNUB_simulation;

%% Replace nonpositive BER values before logarithmic plotting

sim_align_perfect(sim_align_perfect <= 0) = NaN;

sim_align_imperfect(sim_align_imperfect <= 0) = NaN;

sim_rand_perfect(sim_rand_perfect <= 0) = NaN;

sim_rand_imperfect(sim_rand_imperfect <= 0) = NaN;

semi_align_perfect(semi_align_perfect <= 0) = NaN;

semi_align_imperfect(semi_align_imperfect <= 0) = NaN;

semi_rand_perfect(semi_rand_perfect <= 0) = NaN;

semi_rand_imperfect(semi_rand_imperfect <= 0) = NaN;

nnub_align_perfect(nnub_align_perfect <= 0) = NaN;

nnub_align_imperfect(nnub_align_imperfect <= 0) = NaN;

nnub_rand_perfect(nnub_rand_perfect <= 0) = NaN;

nnub_rand_imperfect(nnub_rand_imperfect <= 0) = NaN;

%% Create figure

figure('Color', 'w', 'Position', [200, 120, 760, 540]);

hold on;
grid on;
box on;

%% NNUB simulation curves: dashed black

h_nnub = semilogy(I_dBW_vector, nnub_align_perfect, 'b-', 'LineWidth', 1.5);

semilogy(I_dBW_vector, nnub_align_imperfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, nnub_rand_perfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, nnub_rand_imperfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

%% Semi-analytical full-UB curves: solid blue

h_semi = semilogy(I_dBW_vector, semi_align_perfect, 'k--', 'LineWidth', 1.6);

semilogy(I_dBW_vector, semi_align_imperfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, semi_rand_perfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, semi_rand_imperfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

%% Hard-decision simulations for perfect CSI: red circles

h_sim_perfect = semilogy(I_dBW_vector, sim_align_perfect, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(I_dBW_vector, sim_rand_perfect, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Hard-decision simulations for imperfect CSI: red diamonds

h_sim_imperfect = semilogy(I_dBW_vector, sim_align_imperfect, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(I_dBW_vector, sim_rand_imperfect, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Axis formatting

xlabel('Radar Interference Power, I (dBW)');

ylabel('BER');

set(gca, 'YScale', 'log', 'FontName', 'Times New Roman', 'FontSize', 12, 'LineWidth', 1, 'TickDir', 'in', 'XMinorGrid', 'on', 'YMinorGrid', 'on');

xlim([min(I_dBW_vector), max(I_dBW_vector)]);

ylim([1e-6, 1]);

xticks(I_dBW_vector);

%% Legend

legend([h_nnub, h_semi, h_sim_perfect, h_sim_imperfect], {'NNUB simulation', 'Semi-analytical full UB', 'Simulation, Perfect CSI', 'Simulation, Imperfect CSI, \rho = 0.9'}, 'Location', 'southeast', 'FontName', 'Times New Roman', 'FontSize', 10, 'Box', 'on');

%% Labels identifying RIS configurations

text(-3, 2.5e-2, 'Random-phase RIS', 'FontName', 'Times New Roman', 'FontSize', 11, 'Color', [0.2, 0.2, 0.2]);

text(18, 1.3e-2, 'Phase-compensated RIS', 'FontName', 'Times New Roman', 'FontSize', 11, 'Color', [0.2, 0.2, 0.2]);

%% Optional title

title(sprintf('SNR = %.0f dB, N = %d', SNR_dB, N), 'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'normal');

hold off;