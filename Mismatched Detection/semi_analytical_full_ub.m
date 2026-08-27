function [BER_full_UB, BER_NNUB_simulation] = semi_analytical_full_ub(sigma_n2, Pt, I, rho, B_samples, sigma_residual2_samples, constellation, bit_map, bits_per_symbol)
%SEMI_ANALYTICAL_FULL_UB
% Calculates:
%   1) Instantaneous-Q full all-pairs BER union bound
%   2) Instantaneous-Q nearest-neighbor BER union bound
%
% Both quantities are evaluated for one rho/SNR point.

Q = @(x) 0.5 * erfc(x / sqrt(2));

M = numel(constellation);

%% Residual-plus-noise variance

sigma_w2 = Pt .* sigma_residual2_samples + sigma_n2;

%% Determine the minimum constellation distance

distance_table = inf(M, M);

for transmitted_index = 1:M
    for competing_index = 1:M
        if competing_index ~= transmitted_index
            distance_table(transmitted_index, competing_index) = abs(constellation(transmitted_index) - constellation(competing_index));
        end
    end
end

d_min = min(distance_table(:));

%% Initialize union-bound sums

full_union_sum = 0;
nearest_neighbor_union_sum = 0;

%% All transmitted/competing symbol pairs

for transmitted_index = 1:M

    for competing_index = 1:M

        if competing_index == transmitted_index
            continue;
        end

        %% Pairwise symbol distance

        d_jk = abs(constellation(transmitted_index) - constellation(competing_index));

        %% Hamming distance between the two symbol labels

        e_jk = nnz(bit_map(transmitted_index, :) ~= bit_map(competing_index, :));

        %% Instantaneous Q-function arguments

        desired_argument = sqrt(Pt / 2) .* rho^2 .* B_samples .* d_jk ./ sqrt(sigma_w2);

        interference_argument = sqrt(2 * I) ./ sqrt(sigma_w2);

        %% Average pairwise error probability over interference phase

        phase_integrand = @(theta) arrayfun(@(phase) mean(Q(desired_argument - interference_argument .* cos(phase))), theta);

        pairwise_error = integral(phase_integrand, -pi, pi, 'ArrayValued', true, 'RelTol', 1e-6, 'AbsTol', 1e-11) / (2*pi);

        %% Full all-pairs union-bound contribution

        full_union_sum = full_union_sum + e_jk .* pairwise_error;

        %% Nearest-neighbor union-bound contribution

        distance_tolerance = 1e-12 * max(1, d_min);

        if abs(d_jk - d_min) <= distance_tolerance
            nearest_neighbor_union_sum = nearest_neighbor_union_sum + e_jk .* pairwise_error;
        end

    end

end

%% Convert the pairwise sums to BER bounds

BER_full_UB = min(full_union_sum / (M * bits_per_symbol), 1);

BER_NNUB_simulation = min(nearest_neighbor_union_sum / (M * bits_per_symbol), 1);

end