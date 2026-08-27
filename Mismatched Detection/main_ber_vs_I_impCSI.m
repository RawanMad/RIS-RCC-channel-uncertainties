clc;
clear;
rng(1, 'twister');

%% System parameters

Pt = 1;                                      % Transmit power

SNR_dB = 10;                                 % Fixed SNR
SNR_linear = 10^(SNR_dB / 10);
sigma_n2 = Pt / SNR_linear;                  % Fixed noise variance

I_dBW_vector = -10:5:30;                     % Radar interference power
I_vector = 10.^(I_dBW_vector / 10);

N = 12;                                      % Number of RIS elements

rho = 1;                                   % Fixed CSI correlation

random_ris = 1;                              % 0: aligned RIS, 1: random RIS

kappa_correction = 0.7;                      % Variance correction factor

num_symbols = 1e6;                           % Monte Carlo samples
num_chebyshev_nodes = 10;                    % GCQ nodes
calculate_whittaker = true;

PL_tx_ris = 1;                               % BS-RIS path loss
PL_ris_rx = 1;                               % RIS-CU path loss
PL_product = PL_tx_ris * PL_ris_rx;

%% Generate QPSK data

[constellation, bit_map, bits_per_symbol, d_min, NNUB_BER_factor, tx_bits, x_sym] = generate_qpsk_data(num_symbols);

%% Generate channel samples

[B_samples, H_desired, H_actual, sigma_residual2] = generate_imperfect_csi_channels(N, num_symbols, rho, PL_tx_ris, PL_ris_rx, random_ris);

%% Gamma-distribution parameters for aligned RIS

if random_ris == 0

    mean_B_theory = N * pi * sqrt(PL_product) / 4;

    var_B_theory = N * PL_product * (1 - pi^2 / 16);

    alpha_gamma = mean_B_theory^2 / var_B_theory - 1;

    beta_gamma = var_B_theory / mean_B_theory;

else

    % The aligned-RIS analytical Gamma model is not used for random RIS.
    alpha_gamma = NaN;

    beta_gamma = NaN;

end

%% Common radar phases and normalized noise samples

theta_I = -pi + 2*pi * rand(1, num_symbols);

unit_noise = (randn(1, num_symbols) + 1i * randn(1, num_symbols)) / sqrt(2);

%% Initialize BER arrays

num_interference_points = numel(I_dBW_vector);

BER_simulation = zeros(1, num_interference_points);

BER_semi_UB = zeros(1, num_interference_points);

BER_NNUB_simulation = zeros(1, num_interference_points);

BER_full_UB = nan(1, num_interference_points);

BER_NNUB = nan(1, num_interference_points);

%% Radar interference-power loop

for idx_interference = 1:num_interference_points

    I_dBW = I_dBW_vector(idx_interference);

    I = I_vector(idx_interference);

    fprintf('Interference point %d/%d: I = %.1f dBW\n', idx_interference, num_interference_points, I_dBW);

    %% Hard-decision Monte Carlo BER simulation

    BER_simulation(idx_interference) = simulation_ber(sigma_n2, Pt, I, x_sym, tx_bits, H_actual, H_desired, theta_I, unit_noise, constellation, bit_map, bits_per_symbol);

    %% Instantaneous-Q full UB and NNUB simulation

    [BER_semi_UB(idx_interference), BER_NNUB_simulation(idx_interference)] = semi_analytical_full_ub(sigma_n2, Pt, I, rho, B_samples, sigma_residual2, constellation, bit_map, bits_per_symbol);

    %% Gamma-based analytical bounds for aligned RIS only

    if random_ris == 0

        [~, ~, BER_NNUB(idx_interference), ~, ~, BER_full_UB(idx_interference)] = analytical_gamma_bounds(sigma_n2, Pt, I, N, rho, kappa_correction, PL_product, alpha_gamma, beta_gamma, d_min, NNUB_BER_factor, constellation, bit_map, bits_per_symbol, calculate_whittaker, num_chebyshev_nodes);

    end

    %% Display current results

    if random_ris == 0

        fprintf('Simulation = %.4e | Semi full UB = %.4e | Simulated NNUB = %.4e | Analytical full UB = %.4e | Analytical NNUB = %.4e\n', BER_simulation(idx_interference), BER_semi_UB(idx_interference), BER_NNUB_simulation(idx_interference), BER_full_UB(idx_interference), BER_NNUB(idx_interference));

    else

        fprintf('Simulation = %.4e | Semi full UB = %.4e | Simulated NNUB = %.4e\n', BER_simulation(idx_interference), BER_semi_UB(idx_interference), BER_NNUB_simulation(idx_interference));

    end

end

%% Construct result names

if random_ris == 0

    ris_name = 'align';

else

    ris_name = 'rand';

end

if abs(rho - 1) < 1e-12

    rho_name = '10';

elseif abs(rho - 0.9) < 1e-12

    rho_name = '09';

elseif abs(rho - 0.8) < 1e-12

    rho_name = '08';

else

    rho_name = strrep(sprintf('%.2f', rho), '.', '');

end

SNR_name = strrep(sprintf('%g', SNR_dB), '.', 'p');

%% Save results

results_folder = 'Results_mat_files';

if ~exist(results_folder, 'dir')
    mkdir(results_folder);
end

results_name = sprintf('ber_vs_I_ris%s_SNR%s_N%d_rho%s.mat', ris_name, SNR_name, N, rho_name);

results_file = fullfile(results_folder, results_name);

save(results_file, 'I_dBW_vector', 'I_vector', 'SNR_dB', 'SNR_linear', 'sigma_n2', 'BER_simulation', 'BER_semi_UB', 'BER_NNUB_simulation', 'BER_full_UB', 'BER_NNUB', 'Pt', 'N', 'rho', 'random_ris', 'kappa_correction', 'alpha_gamma', 'beta_gamma', 'num_symbols', 'num_chebyshev_nodes', 'calculate_whittaker', 'PL_tx_ris', 'PL_ris_rx');

fprintf('Results saved to: %s\n', results_file);

%% Prepare BER values for logarithmic plotting

BER_simulation_plot = BER_simulation;

BER_semi_UB_plot = BER_semi_UB;

BER_NNUB_simulation_plot = BER_NNUB_simulation;

BER_full_UB_plot = BER_full_UB;

BER_NNUB_plot = BER_NNUB;

BER_simulation_plot(BER_simulation_plot <= 0) = NaN;

BER_semi_UB_plot(BER_semi_UB_plot <= 0) = NaN;

BER_NNUB_simulation_plot(BER_NNUB_simulation_plot <= 0) = NaN;

BER_full_UB_plot(BER_full_UB_plot <= 0) = NaN;

BER_NNUB_plot(BER_NNUB_plot <= 0) = NaN;

%% Plot results

figure('Color', 'w');

hold on;
grid on;
box on;

%% Hard-decision BER simulation

h_sim = semilogy(I_dBW_vector, BER_simulation_plot, 'ro', 'LineStyle', 'none', 'LineWidth', 1.5, 'MarkerSize', 7);

%% Instantaneous-Q full all-pairs UB

h_semi = semilogy(I_dBW_vector, BER_semi_UB_plot, 'b-', 'LineWidth', 1.8);

%% Instantaneous-Q NNUB simulation

h_nnub_sim = semilogy(I_dBW_vector, BER_NNUB_simulation_plot, 'c>-', 'LineWidth', 1.7, 'MarkerSize', 6);

plot_handles = [h_sim, h_semi, h_nnub_sim];

plot_names = {
    'Simulation'
    'Semi-Analytical Full UB'
    'NNUB Simulation'
};

%% Analytical curves for aligned RIS only

if random_ris == 0

    h_full = semilogy(I_dBW_vector, BER_full_UB_plot, 'k--', 'LineWidth', 1.7);

    h_nnub = semilogy(I_dBW_vector, BER_NNUB_plot, 'm-.', 'LineWidth', 1.7);

    plot_handles = [plot_handles, h_full, h_nnub];

    plot_names = [
        plot_names
        {'Analytical Full UB'}
        {'Analytical NNUB'}
    ];

end

%% Axis formatting

xlabel('Radar Interference Power, I (dBW)');

ylabel('Bit error rate');

legend(plot_handles, plot_names, 'Location', 'northwest');

set(gca, 'YScale', 'log', 'FontSize', 11, 'LineWidth', 1);

xlim([min(I_dBW_vector), max(I_dBW_vector)]);

ylim([1e-6, 1]);

xticks(I_dBW_vector);

hold off;