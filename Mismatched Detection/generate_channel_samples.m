function [h1_hat, h2_hat, e1, e2, v, B_samples] = generate_channel_samples(N, num_symbols, PL_tx_ris, PL_ris_rx,random_ris)

h1_hat = sqrt(PL_tx_ris / 2) .* (randn(N, num_symbols) + 1i * randn(N, num_symbols)); % Estimated BS-RIS channel
h2_hat = sqrt(PL_ris_rx / 2) .* (randn(N, num_symbols) + 1i * randn(N, num_symbols)); % Estimated RIS-CU channel

e1 = sqrt(PL_tx_ris / 2) .* (randn(N, num_symbols) + 1i * randn(N, num_symbols)); % BS-RIS estimation error
e2 = sqrt(PL_ris_rx / 2) .* (randn(N, num_symbols) + 1i * randn(N, num_symbols)); % RIS-CU estimation error
if random_ris == 1
    v = exp(1i*(-pi+2*pi*rand(N,num_symbols)));
else
v = exp(-1i * (angle(h1_hat) + angle(h2_hat)));      % RIS phase compensation
end
B_complex = sum(h1_hat .* v .* h2_hat, 1);          % Estimated aligned channel
B_samples = abs(B_complex);                          % Estimated channel magnitude

end