function [constellation, bit_map, bits_per_symbol, d_min, NNUB_BER_factor, tx_bits, x_sym] = generate_qpsk_data(num_symbols)

constellation = exp(1i * (pi/4 + (0:3) * pi/2));    % Gray-coded QPSK
bit_map = [0 0; 0 1; 1 1; 1 0];                    % Gray bit mapping
M = numel(constellation);                           % Modulation order
bits_per_symbol = log2(M);                          % Bits per symbol
d_min = 2 * sin(pi / M);                            % Minimum distance
num_nearest_neighbors = 2;                          % Number of nearest neighbors
NNUB_BER_factor = num_nearest_neighbors / bits_per_symbol;

tx_index = randi(M, num_symbols, 1);                % Random symbol indices
tx_bits = bit_map(tx_index, :);                     % Transmitted bits
x_sym = reshape(constellation(tx_index), 1, []);    % Transmitted symbols

end