clc;
clear;

N = 15;                                      % Number of RIS elements
results_folder = 'ber_vs_snr_results_mat_files';

d10  = load(fullfile(results_folder, "imcsiSNR_I0_N" + N + "_rho1.mat"));
d17  = load(fullfile(results_folder, "imcsiSNR_I7_N" + N + "_rho1.mat"));

d090 = load(fullfile(results_folder, "imcsiSNR_I0_N" + N + "_rho09.mat"));
d097 = load(fullfile(results_folder, "imcsiSNR_I7_N" + N + "_rho09.mat"));

d080 = load(fullfile(results_folder, "imcsiSNR_I0_N" + N + "_rho08.mat"));
d087 = load(fullfile(results_folder, "imcsiSNR_I7_N" + N + "_rho08.mat"));

figure('Color', 'w');
hold on;
grid on;
box on;

h_semi = semilogy(d10.SNR_dB, d10.BER_semi_UB, 'b-', 'LineWidth', 1.8);       % Semi-analytical
semilogy(d17.SNR_dB, d17.BER_semi_UB, 'b-', 'LineWidth', 1.8);

semilogy(d090.SNR_dB, d090.BER_semi_UB, 'b-', 'LineWidth', 1.8);
semilogy(d097.SNR_dB, d097.BER_semi_UB, 'b-', 'LineWidth', 1.8);

semilogy(d080.SNR_dB, d080.BER_semi_UB, 'b-', 'LineWidth', 1.8);
semilogy(d087.SNR_dB, d087.BER_semi_UB, 'b-', 'LineWidth', 1.8);

h_analytical = semilogy(d10.SNR_dB, d10.BER_full_UB, 'k--', 'LineWidth', 1.7); % Analytical
semilogy(d17.SNR_dB, d17.BER_full_UB, 'k--', 'LineWidth', 1.7);

semilogy(d090.SNR_dB, d090.BER_full_UB, 'k--', 'LineWidth', 1.7);
semilogy(d097.SNR_dB, d097.BER_full_UB, 'k--', 'LineWidth', 1.7);

semilogy(d080.SNR_dB, d080.BER_full_UB, 'k--', 'LineWidth', 1.7);
semilogy(d087.SNR_dB, d087.BER_full_UB, 'k--', 'LineWidth', 1.7);

h_I0 = semilogy(d10.SNR_dB, d10.BER_simulation, 'rd', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 6); % Simulation I=0
semilogy(d090.SNR_dB, d090.BER_simulation, 'rd', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 6);
semilogy(d080.SNR_dB, d080.BER_simulation, 'rd', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 6);

h_I7 = semilogy(d17.SNR_dB, d17.BER_simulation, 'r*', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 7); % Simulation I=7 dBW
semilogy(d097.SNR_dB, d097.BER_simulation, 'r*', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 7);
semilogy(d087.SNR_dB, d087.BER_simulation, 'r*', 'LineStyle', 'none', 'LineWidth', 1.2, 'MarkerSize', 7);

xlabel('SNR (dB)');
ylabel('BER');

legend([h_semi h_analytical h_I0 h_I7], ...
       {'Semi-Analytical', 'Analytical', 'Simulation, I = 0', 'Simulation, I = 7 dBW'}, ...
       'Location', 'southwest');

set(gca, 'YScale', 'log', 'FontSize', 11);
xlim([-30 20]);
ylim([1e-6 1]);