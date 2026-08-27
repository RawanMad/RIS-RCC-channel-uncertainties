# RIS-QPSK BER code structure

The code is intentionally main-driven.

## Main script

`main_ber_paper.m`

The main script contains:
- all simulation parameters,
- Gray-coded QPSK constellation,
- statistical coefficient `K`,
- transmitted symbols,
- instantaneous RIS channel `H`,
- semi-analytical channel samples `H_Q`,
- radar-interference samples,
- Equation (9) channel samples `B_samples`,
- calls to the three BER functions,
- `.mat` saving,
- final BER plot.

## BER functions

### `proposed_detector_ber.m`

Uses the statistical detector

`x_hat = arg min_x |y - sqrt(Pt) K x|^2`

### `semi_analytical_ber.m`

Uses the same Q-function pairwise-error calculation and BER union-bound
accumulation as the supplied code.

### `optimal_eq9_ber.m`

Uses only the Equation (9) marginalized likelihood detector. The
expectation over `B` is evaluated by Monte Carlo averaging in the log
domain.

## Optional optimal curve

In the main script:

```matlab
run_optimal = true;
```

Set it to `false` to skip the expensive Equation (9) detector. The plot
also automatically omits the optimal curve.

## Saved files

The main script creates:

- `BER_proposed.mat`
- `BER_semi_analytical.mat`
- `BER_optimal_eq9.mat` when `run_optimal = true`

Keep your existing `Sum_Ray_channel_img.m` in the same folder.
