function [H_desired, H_actual, sigma_residual2] = build_imperfect_csi_channel(h1_hat, h2_hat, e1, e2, v, rho, N, PL_tx_ris, PL_ris_rx)

eta = 1 - rho^2;                                    % CSI error factor
PL_product = PL_tx_ris * PL_ris_rx;

B_complex = sum(h1_hat .* v .* h2_hat, 1);          % Estimated RIS channel
H_desired = rho^2 .* B_complex;                     % Desired channel

termA = rho * sqrt(eta) .* sum(h1_hat .* e2 .* v, 1); % First CSI-error term
termB = rho * sqrt(eta) .* sum(h2_hat .* e1 .* v, 1); % Second CSI-error term
termC = eta .* sum(e1 .* e2 .* v, 1);                  % Product CSI-error term

H_residual = termA + termB + termC;                 % Residual channel
H_actual = H_desired + H_residual;                  % Actual channel

sigma_residual2 = rho^2 * eta .* (PL_ris_rx .* sum(abs(h1_hat).^2, 1) + PL_tx_ris .* sum(abs(h2_hat).^2, 1)) + eta^2 * N * PL_product; % Conditional variance

end