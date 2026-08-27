clc;
clear;

%% Plot parameters

N = 12;
SNR_dB = 10;

results_folder = 'ber_vs_rho_results_mat_files';

SNR_name = strrep(sprintf('%g', SNR_dB), '.', 'p');

%% Result filenames

file_align_I0 = fullfile(results_folder, sprintf('imcsiRHO_risalign_I0_SNR%s_N%d.mat', SNR_name, N));

file_align_I7 = fullfile(results_folder, sprintf('imcsiRHO_risalign_I7_SNR%s_N%d.mat', SNR_name, N));

file_rand_I0 = fullfile(results_folder, sprintf('imcsiRHO_risrand_I0_SNR%s_N%d.mat', SNR_name, N));

file_rand_I7 = fullfile(results_folder, sprintf('imcsiRHO_risrand_I7_SNR%s_N%d.mat', SNR_name, N));

%% Check that all files exist

files = {
    file_align_I0
    file_align_I7
    file_rand_I0
    file_rand_I7
};

for idx_file = 1:numel(files)

    if ~isfile(files{idx_file})
        error('Result file not found:\n%s', files{idx_file});
    end

end

%% Load results

align_I0 = load(file_align_I0);

align_I7 = load(file_align_I7);

rand_I0 = load(file_rand_I0);

rand_I7 = load(file_rand_I7);

%% Check rho vectors

rho_vector = align_I0.rho_vector;

if ~isequal(rho_vector, align_I7.rho_vector)
    error('The rho vectors in align_I0 and align_I7 are different.');
end

if ~isequal(rho_vector, rand_I0.rho_vector)
    error('The rho vectors in align_I0 and rand_I0 are different.');
end

if ~isequal(rho_vector, rand_I7.rho_vector)
    error('The rho vectors in align_I0 and rand_I7 are different.');
end

%% Check required result variables

required_variables = {
    'BER_simulation'
    'BER_semi_UB'
    'BER_NNUB_simulation'
};

data_sets = {
    align_I0
    align_I7
    rand_I0
    rand_I7
};

data_names = {
    'align I = 0 W'
    'align I = 7 dBW'
    'random I = 0 W'
    'random I = 7 dBW'
};

for idx_data = 1:numel(data_sets)

    for idx_variable = 1:numel(required_variables)

        current_variable = required_variables{idx_variable};

        if ~isfield(data_sets{idx_data}, current_variable)
            error('Variable %s is missing from the %s result file.', current_variable, data_names{idx_data});
        end

    end

end

%% Prepare BER values for logarithmic plotting

align_I0.BER_simulation(align_I0.BER_simulation <= 0) = NaN;
align_I7.BER_simulation(align_I7.BER_simulation <= 0) = NaN;
rand_I0.BER_simulation(rand_I0.BER_simulation <= 0) = NaN;
rand_I7.BER_simulation(rand_I7.BER_simulation <= 0) = NaN;

align_I0.BER_semi_UB(align_I0.BER_semi_UB <= 0) = NaN;
align_I7.BER_semi_UB(align_I7.BER_semi_UB <= 0) = NaN;
rand_I0.BER_semi_UB(rand_I0.BER_semi_UB <= 0) = NaN;
rand_I7.BER_semi_UB(rand_I7.BER_semi_UB <= 0) = NaN;

align_I0.BER_NNUB_simulation(align_I0.BER_NNUB_simulation <= 0) = NaN;
align_I7.BER_NNUB_simulation(align_I7.BER_NNUB_simulation <= 0) = NaN;
rand_I0.BER_NNUB_simulation(rand_I0.BER_NNUB_simulation <= 0) = NaN;
rand_I7.BER_NNUB_simulation(rand_I7.BER_NNUB_simulation <= 0) = NaN;

%% Create figure

figure('Color', 'w', 'Position', [200, 120, 720, 540]);

hold on;
grid on;
box on;

%% NNUB simulation curves: dashed black

h_nnub = semilogy(rho_vector, align_I0.BER_NNUB_simulation, 'k--', 'LineWidth', 1.5);

semilogy(rho_vector, align_I7.BER_NNUB_simulation, 'k--', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(rho_vector, rand_I0.BER_NNUB_simulation, 'k--', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(rho_vector, rand_I7.BER_NNUB_simulation, 'k--', 'LineWidth', 1.5, 'HandleVisibility', 'off');

%% Semi-analytical full UB curves: solid blue

h_semi = semilogy(rho_vector, align_I0.BER_semi_UB, 'b-', 'LineWidth', 1.6);

semilogy(rho_vector, align_I7.BER_semi_UB, 'b-', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(rho_vector, rand_I0.BER_semi_UB, 'b-', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(rho_vector, rand_I7.BER_semi_UB, 'b-', 'LineWidth', 1.6, 'HandleVisibility', 'off');

%% Hard-decision simulations for I = 0 W: red circles

h_sim_I0 = semilogy(rho_vector, align_I0.BER_simulation, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(rho_vector, rand_I0.BER_simulation, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Hard-decision simulations for I = 7 dBW: red diamonds

h_sim_I7 = semilogy(rho_vector, align_I7.BER_simulation, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(rho_vector, rand_I7.BER_simulation, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Axis formatting

xlabel('Correlation coefficient, \rho', 'Interpreter', 'tex');

ylabel('BER');

set(gca, 'YScale', 'log', 'FontName', 'Times New Roman', 'FontSize', 12, 'LineWidth', 1, 'TickDir', 'in', 'XMinorGrid', 'on', 'YMinorGrid', 'on');

xlim([min(rho_vector), max(rho_vector)]);

ylim([1e-6, 1]);

xticks(rho_vector);

%% Legend

legend([h_nnub, h_semi, h_sim_I0, h_sim_I7], {'NNUB simulation', 'Semi-analytical full UB', 'Simulation, I = 0 W', 'Simulation, I = 7 dBW'}, 'Location', 'southwest', 'FontName', 'Times New Roman', 'FontSize', 10, 'Box', 'on');

%% Labels identifying the two RIS configurations

text(0.68, 2.5e-2, 'Random-phase RIS', 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', 'Color', [0.3, 0.3, 0.3]);

text(0.73, 2.5e-5, 'Phase-compensated RIS', 'FontName', 'Times New Roman', 'FontSize', 11, 'FontWeight', 'bold', 'Color', [0.3, 0.3, 0.3]);

%% Figure title

title(sprintf('SNR = %.0f dB, N = %d', SNR_dB, N), 'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'normal');

hold off;