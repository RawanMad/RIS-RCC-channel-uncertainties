function [hk ,rM]= Sum_Ray_channel_img(M, N, phase_error, iota_p, use_vm,RIS_random)
% M: number of channel realizations
% N: number of RIS elements
% ind: 0 = apply phase noise, 1 = ideal
% iota_p: width of uniform OR κ for von Mises
% use_vm: 0 = Uniform, 1 = von Mises

hk = Ray_channel(N);
rM = 0;

for ii = 1:M
    % Generate phase noise
    if phase_error == 1
        if use_vm == 0
            % Uniform phase noise in [-iota_p, iota_p]
            theta_i = -iota_p + (2 * iota_p) * rand(1, N);
        else
            % Von Mises distributed phase noise with concentration iota_p = κ
            for kk=1:N
            theta_i(kk)  =  vmrand(0, iota_p).';
            end
        end
    else
        theta_i = zeros(1, N);  % No phase noise
    end

    % Channel gain with phase error
    rM = rM + Ray_channel(N) .* Ray_channel(N) .* exp(1j * theta_i);
end

return

function hk = Ray_channel(N)
    hk = abs((randn(1, N) + 1i * randn(1, N)))/sqrt(2);  % Rayleigh amplitude
end

function theta = von_mises_sample(mu, kappa, n)
    % Sample from von Mises using rejection method (if no toolbox)
    theta = zeros(1, n);
    for i = 1:n
        while true
            u = rand(3, 1);
            z = cos(pi * u(1));
            f = (1 + kappa * z);
            c = kappa * (1 - z^2);
            if u(2) < c * exp(f - 1)
                theta(i) = mod(mu + acos(z) * sign(u(3) - 0.5), 2*pi) - pi;
                break;
            end
        end
    end
end
end
