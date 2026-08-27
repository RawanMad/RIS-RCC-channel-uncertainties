clc;
clear;
rng(1, 'twister');

Pt = 1;                                      % Transmit power
SNR_dB = -30:5:20;                           % SNR range
SNR_linear = 10.^(SNR_dB / 10);
sigma_n2_vector = Pt ./ SNR_linear;          % Noise variance

I_dBW = 7;                                   % Radar interference power
I = 10^(I_dBW / 10);

N = 15;                                      % Number of RIS elements
rho = .8;                                   % CSI correlation coefficient
kappa_correction = 0.7;                      % Variance correction factor
num_symbols = 5e6;                           % Number of samples
num_chebyshev_nodes = 20;                    % GCQ nodes
calculate_whittaker = true;

PL_tx_ris = 1;                               % BS-RIS path loss
PL_ris_rx = 1;                               % RIS-CU path loss
PL_product = PL_tx_ris * PL_ris_rx;

[constellation, bit_map, bits_per_symbol, d_min, NNUB_BER_factor, tx_bits, x_sym] =...
    generate_qpsk_data(num_symbols); % QPSK data

[B_samples, H_desired, H_actual, sigma_residual2] = ...
    generate_imperfect_csi_channels(N, num_symbols, rho, PL_tx_ris, PL_ris_rx); % Channel samples

mean_B_theory = N * pi * sqrt(PL_product) / 4;                    % Mean channel gain
var_B_theory = N * PL_product * (1 - pi^2 / 16);                 % Channel variance
alpha_gamma = mean_B_theory^2 / var_B_theory - 1;                % Gamma alpha
beta_gamma = var_B_theory / mean_B_theory;                       % Gamma beta

theta_I = -pi + 2*pi * rand(1, num_symbols);                     % Radar phase
unit_noise = (randn(1, num_symbols) + 1i * randn(1, num_symbols)) / sqrt(2); % Unit noise

num_snr = numel(SNR_dB);
BER_simulation = zeros(1, num_snr);                              % Simulation
BER_semi_UB = zeros(1, num_snr);                                 % Semi-analytical
BER_full_UB = nan(1, num_snr);                                   % Analytical full UB
BER_NNUB = nan(1, num_snr);                                      % Analytical NNUB

for idx_snr = 1:num_snr

    fprintf('%d/%d\n', idx_snr, num_snr);

    sigma_n2 = sigma_n2_vector(idx_snr);                          % Current noise variance

    BER_simulation(idx_snr) = simulation_ber(sigma_n2, Pt, I, x_sym, tx_bits,...
        H_actual, H_desired, theta_I, unit_noise, constellation, bit_map, ...
        bits_per_symbol);

    BER_semi_UB(idx_snr) = semi_analytical_full_ub(sigma_n2, Pt, I, rho, B_samples,...
        sigma_residual2, constellation, bit_map, bits_per_symbol);

    [~, ~, BER_NNUB(idx_snr), ~, ~, BER_full_UB(idx_snr)] = analytical_gamma_bounds(sigma_n2, Pt,...
        I, N, rho, kappa_correction, PL_product, alpha_gamma, beta_gamma, d_min, NNUB_BER_factor, ...
        constellation, bit_map, bits_per_symbol, calculate_whittaker, num_chebyshev_nodes);

end

if I == 0
    interference_name = 'I0';
else
    interference_name = sprintf('I%g', I_dBW);
end

if abs(rho - 1) < 1e-12
    rho_name = '1';
elseif abs(rho - 0.9) < 1e-12
    rho_name = '09';
elseif abs(rho - 0.8) < 1e-12
    rho_name = '08';
else
    rho_name = strrep(sprintf('%.2f', rho), '.', '');
end

results_folder = 'Results_mat_files';                         % Results folder

if ~exist(results_folder, 'dir')
    mkdir(results_folder);
end

results_name = sprintf('imcsiSNR_%s_N%d_rho%s.mat', interference_name, N, rho_name);
results_file = fullfile(results_folder, results_name);

save(results_file, 'SNR_dB', 'BER_simulation', 'BER_semi_UB', 'BER_full_UB', 'BER_NNUB', 'Pt', 'I', 'I_dBW', 'N', 'rho', 'kappa_correction', 'alpha_gamma', 'beta_gamma', 'num_symbols', 'num_chebyshev_nodes');

figure('Color', 'w');
hold on;
grid on;
box on;

h_sim = semilogy(SNR_dB, BER_simulation, 'ro', 'LineStyle', 'none', 'LineWidth', 1.5, 'MarkerSize', 7); % Simulation
h_semi = semilogy(SNR_dB, BER_semi_UB, 'b-', 'LineWidth', 1.8);                                        % Semi-analytical
h_full = semilogy(SNR_dB, BER_full_UB, 'k--', 'LineWidth', 1.7);                                      % Full UB
h_nnub = semilogy(SNR_dB, BER_NNUB, 'm-.', 'LineWidth', 1.7);                                         % NNUB

xlabel('SNR (dB)');
ylabel('Bit error rate');

legend([h_sim h_semi h_full h_nnub], {'Simulation', 'Semi-Analytical', 'Full UB', 'NNUB'}, 'Location', 'southwest');

set(gca, 'YScale', 'log', 'FontSize', 11, 'LineWidth', 1);
xlim([min(SNR_dB) max(SNR_dB)]);
ylim([1e-6 1]);