function BER = semi_analytical_ber( ...
    SNR_dB, ...
    Pt, ...
    INR, ...
    H_Q, ...
    theta_interference_Q, ...
    constellation, ...
    gray_labels, ...
    K)
%SEMI_ANALYTICAL_BER
% Semi-analytical Q-function union bound from the supplied code.
%
% For transmitted x_l and competing x_k:
%
%   Delta = x_l - x_k
%
% The conditional pairwise error probability is averaged over the
% instantaneous RIS channel H_Q and the uniformly distributed radar
% interference phase.
%
% H_Q and theta_interference_Q are generated in the main script.

M = numel(constellation);
bits_per_symbol = log2(M);

BER = zeros(size(SNR_dB));


%% BER versus SNR

for snr_index = 1:numel(SNR_dB)

    SNR_linear = ...
        10^(SNR_dB(snr_index) / 10);

    N0 = Pt / SNR_linear;

    BER_sum = 0;


    %% Pairwise error probabilities

    for transmitted_index = 1:M

        x_l = constellation(transmitted_index);

        for competing_index = 1:M

            if competing_index == transmitted_index
                continue;
            end

            x_k = constellation(competing_index);


            %% Pairwise symbol difference

            Delta = x_l - x_k;
            Delta_magnitude = abs(Delta);


            %% Nominal Euclidean-distance term

            distance_term = ...
                sqrt(Pt / (2 * N0)) ...
                .* K ...
                .* Delta_magnitude;


            %% Channel-mismatch projection

            mismatch_term = ...
                sqrt(2 * Pt / N0) ...
                .* real( ...
                    conj(Delta) ...
                    .* (H_Q - K) ...
                    .* x_l) ...
                ./ Delta_magnitude;


            %% Radar-interference projection

            interference_term = ...
                sqrt(2 * INR / N0) ...
                .* cos(theta_interference_Q);


            %% Complete Q-function argument

            Q_argument = ...
                distance_term ...
                + mismatch_term ...
                + interference_term;


            %% Q(x) = 0.5*erfc(x/sqrt(2))

            Q_values = ...
                0.5 ...
                .* erfc( ...
                    Q_argument ./ sqrt(2));


            %% Average pairwise error probability

            pairwise_error_probability = ...
                mean(Q_values);


            %% Gray-coded BER contribution

            hamming_distance = ...
                sum( ...
                gray_labels(transmitted_index, :) ...
                ~= gray_labels(competing_index, :));

            BER_sum = ...
                BER_sum ...
                + hamming_distance ...
                * pairwise_error_probability;

        end

    end


    %% BER union bound

    BER(snr_index) = ...
        min( ...
        1, ...
        BER_sum / (M * bits_per_symbol));


    fprintf( ...
        'SNR = %6.1f dB | Semi-analytical BER = %.6e\n', ...
        SNR_dB(snr_index), ...
        BER(snr_index));

end

end
