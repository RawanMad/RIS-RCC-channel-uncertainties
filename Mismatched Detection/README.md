# RIS imperfect-CSI BER code

The SNR loop is in `main_imperfect_csi_ber.m`.

The code still evaluates the NNUB quantities for verification, but NNUB
results are intentionally not saved and not plotted.

The saved MAT file contains only:
- `BER_simulation`
- `BER_semi_UB`
- `BER_Craig_UB`
- `BER_Whittaker_UB`

Automatic filenames follow the operating point, for example:
- `non_coh_I0_N12_rho1.mat`
- `non_coh_I7_N12_rho09.mat`
- `non_coh_I7_N12_rho08.mat`

The plot at the end of the main script shows:
- Semi-Analytical
- Analytical Craig
- Analytical Whittaker
- Simulation
