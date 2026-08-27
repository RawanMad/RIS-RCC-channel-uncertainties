function [B_samples, H_desired, H_actual, sigma_residual2] = generate_imperfect_csi_channels(N, num_symbols, rho, PL_tx_ris, PL_ris_rx, random_ris)
%GENERATE_IMPERFECT_CSI_CHANNELS Generates imperfect-CSI RIS channels.
%
% random_ris = 0: phase-aligned RIS
% random_ris = 1: random RIS phases

if nargin < 6
    random_ris = 0;
end

%% Estimated channel components

h1_hat = sqrt(PL_tx_ris / 2) .* (randn(N, num_symbols) + 1i .* randn(N, num_symbols));

h2_hat = sqrt(PL_ris_rx / 2) .* (randn(N, num_symbols) + 1i .* randn(N, num_symbols));

%% Independent channel-estimation errors

e1 = sqrt(PL_tx_ris / 2) .* (randn(N, num_symbols) + 1i .* randn(N, num_symbols));

e2 = sqrt(PL_ris_rx / 2) .* (randn(N, num_symbols) + 1i .* randn(N, num_symbols));

%% RIS phase configuration

if random_ris == 0

    % Compensate the phases of the two estimated channel components.
    v = exp(-1i .* (angle(h1_hat) + angle(h2_hat)));

elseif random_ris == 1

    % Independent uniformly distributed RIS phases.
    v = exp(1i .* (-pi + 2*pi .* rand(N, num_symbols)));

else

    error('random_ris must be 0 for aligned RIS or 1 for random RIS.');

end

%% Desired channel

B_complex = sum(h1_hat .* v .* h2_hat, 1);

B_samples = abs(B_complex);

H_desired = rho^2 .* B_complex;

%% Residual channel

eta = 1 - rho^2;

term_A = rho .* sqrt(eta) .* sum(h1_hat .* e2 .* v, 1);

term_B = rho .* sqrt(eta) .* sum(h2_hat .* e1 .* v, 1);

term_C = eta .* sum(e1 .* e2 .* v, 1);

H_residual = term_A + term_B + term_C;

H_actual = H_desired + H_residual;

%% Instantaneous conditional residual variance

PL_product = PL_tx_ris .* PL_ris_rx;

sigma_residual2 = rho^2 .* eta .* (PL_ris_rx .* sum(abs(h1_hat).^2, 1) + PL_tx_ris .* sum(abs(h2_hat).^2, 1)) + eta^2 .* N .* PL_product;

end