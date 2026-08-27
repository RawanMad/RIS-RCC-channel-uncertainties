clc;
clear;

%% Plot parameters

SNR_dB = 10;

rho_imperfect = 0.9;

results_folder = 'ber_vs_I_results_mat_files';

SNR_name = strrep(sprintf('%g', SNR_dB), '.', 'p');

%% Result filenames

file_N15_perfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N15_rho10.mat', SNR_name));

file_N15_imperfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N15_rho09.mat', SNR_name));

file_N12_perfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N12_rho10.mat', SNR_name));

file_N12_imperfect = fullfile(results_folder, sprintf('ber_vs_I_risalign_SNR%s_N12_rho09.mat', SNR_name));

%% Check that all files exist

files = {
    file_N15_perfect
    file_N15_imperfect
    file_N12_perfect
    file_N12_imperfect
};

for idx_file = 1:numel(files)

    if ~isfile(files{idx_file})
        error('Result file not found:\n%s', files{idx_file});
    end

end

%% Load saved results

N15_perfect = load(file_N15_perfect);

N15_imperfect = load(file_N15_imperfect);

N12_perfect = load(file_N12_perfect);

N12_imperfect = load(file_N12_imperfect);

%% Check required variables

required_variables = {
    'I_dBW_vector'
    'BER_simulation'
    'BER_semi_UB'
    'BER_NNUB_simulation'
};

data_sets = {
    N15_perfect
    N15_imperfect
    N12_perfect
    N12_imperfect
};

data_names = {
    'N = 15, perfect CSI'
    'N = 15, imperfect CSI'
    'N = 12, perfect CSI'
    'N = 12, imperfect CSI'
};

for idx_data = 1:numel(data_sets)

    for idx_variable = 1:numel(required_variables)

        current_variable = required_variables{idx_variable};

        if ~isfield(data_sets{idx_data}, current_variable)
            error('Variable %s is missing from the %s file.', current_variable, data_names{idx_data});
        end

    end

end

%% Check interference-power vectors

I_dBW_vector = N15_perfect.I_dBW_vector;

if ~isequal(I_dBW_vector, N15_imperfect.I_dBW_vector)
    error('The interference vectors for N = 15 are different.');
end

if ~isequal(I_dBW_vector, N12_perfect.I_dBW_vector)
    error('The interference vectors for N = 15 and N = 12 are different.');
end

if ~isequal(I_dBW_vector, N12_imperfect.I_dBW_vector)
    error('The interference vectors in the result files are different.');
end

%% Extract hard-decision simulation results

sim_N15_perfect = N15_perfect.BER_simulation;

sim_N15_imperfect = N15_imperfect.BER_simulation;

sim_N12_perfect = N12_perfect.BER_simulation;

sim_N12_imperfect = N12_imperfect.BER_simulation;

%% Extract semi-analytical full-UB results

semi_N15_perfect = N15_perfect.BER_semi_UB;

semi_N15_imperfect = N15_imperfect.BER_semi_UB;

semi_N12_perfect = N12_perfect.BER_semi_UB;

semi_N12_imperfect = N12_imperfect.BER_semi_UB;

%% Extract NNUB simulation results

nnub_N15_perfect = N15_perfect.BER_NNUB_simulation;

nnub_N15_imperfect = N15_imperfect.BER_NNUB_simulation;

nnub_N12_perfect = N12_perfect.BER_NNUB_simulation;

nnub_N12_imperfect = N12_imperfect.BER_NNUB_simulation;

%% Remove nonpositive values before logarithmic plotting

sim_N15_perfect(sim_N15_perfect <= 0) = NaN;

sim_N15_imperfect(sim_N15_imperfect <= 0) = NaN;

sim_N12_perfect(sim_N12_perfect <= 0) = NaN;

sim_N12_imperfect(sim_N12_imperfect <= 0) = NaN;

semi_N15_perfect(semi_N15_perfect <= 0) = NaN;

semi_N15_imperfect(semi_N15_imperfect <= 0) = NaN;

semi_N12_perfect(semi_N12_perfect <= 0) = NaN;

semi_N12_imperfect(semi_N12_imperfect <= 0) = NaN;

nnub_N15_perfect(nnub_N15_perfect <= 0) = NaN;

nnub_N15_imperfect(nnub_N15_imperfect <= 0) = NaN;

nnub_N12_perfect(nnub_N12_perfect <= 0) = NaN;

nnub_N12_imperfect(nnub_N12_imperfect <= 0) = NaN;

%% Create figure

figure('Color', 'w', 'Position', [200, 120, 760, 540]);

hold on;
grid on;
box on;

%% NNUB simulation curves: dashed black

h_nnub = semilogy(I_dBW_vector, nnub_N15_perfect, 'b-', 'LineWidth', 1.5);

semilogy(I_dBW_vector, nnub_N15_imperfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, nnub_N12_perfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, nnub_N12_imperfect, 'b-', 'LineWidth', 1.5, 'HandleVisibility', 'off');

%% Semi-analytical full-UB curves: solid bluek--

h_semi = semilogy(I_dBW_vector, semi_N15_perfect, 'k--', 'LineWidth', 1.6);

semilogy(I_dBW_vector, semi_N15_imperfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, semi_N12_perfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

semilogy(I_dBW_vector, semi_N12_imperfect, 'k--', 'LineWidth', 1.6, 'HandleVisibility', 'off');

%% Hard-decision simulations for N = 15: red circles

h_sim_N15 = semilogy(I_dBW_vector, sim_N15_perfect, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(I_dBW_vector, sim_N15_imperfect, 'ro', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Hard-decision simulations for N = 12: red diamonds

h_sim_N12 = semilogy(I_dBW_vector, sim_N12_perfect, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none');

semilogy(I_dBW_vector, sim_N12_imperfect, 'rd', 'LineStyle', 'none', 'LineWidth', 1.4, 'MarkerSize', 6, 'MarkerFaceColor', 'none', 'HandleVisibility', 'off');

%% Axis formatting

xlabel('Radar Interference Power, I (dBW)');

ylabel('BER');

set(gca, 'YScale', 'log', 'FontName', 'Times New Roman', 'FontSize', 12, 'LineWidth', 1, 'TickDir', 'in', 'XMinorGrid', 'on', 'YMinorGrid', 'on');

xlim([min(I_dBW_vector), max(I_dBW_vector)]);

ylim([1e-6, 1]);

xticks(I_dBW_vector);

%% Legend

legend([h_nnub, h_semi, h_sim_N15, h_sim_N12], {'NNUB simulation', 'Semi-analytical full UB', 'Simulation, N = 15', 'Simulation, N = 12'}, 'Location', 'southeast', 'FontName', 'Times New Roman', 'FontSize', 10, 'Box', 'on');

%% CSI labels

text(0, 5e-2, 'Imperfect CSI, \rho = 0.9', 'FontName', 'Times New Roman', 'FontSize', 11, 'Color', [0.2, 0.2, 0.2]);

text(1, 3.5e-4, 'Perfect CSI', 'FontName', 'Times New Roman', 'FontSize', 11, 'Color', [0.2, 0.2, 0.2]);

%% Optional title

title(sprintf('Phase-compensated RIS, SNR = %.0f dB', SNR_dB), 'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'normal');

hold off;