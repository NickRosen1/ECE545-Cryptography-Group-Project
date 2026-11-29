# ISAP-A-128A hardware optimization

This folder contains follow-up FPGA area experiments for the ISAP-A-128A core. The work started from [iteration 7 in OptimizedHardware](../OptimizedHardware/ITERATIONS.md) and used Vivado and cycle-by-cycle simulation to evaluate each change.

The smallest routed design is [iteration 13](iterations/it13_packed_sbox/). It combines two changes. The first simplifies how the core updates the low word during absorption. The second packs multiple Ascon S-box outputs into dual-output FPGA lookup tables. Together they reduced LUTs and occupied slices, met the project’s clock target, and matched iteration 7 on every sampled output in the verification traces.

## Where to look

- **[Area and timing report](AREA_TIMING_REPORT.md)** explains the design changes, compares the routed results, and links to the verification evidence.
- **[RTL snapshots](iterations/)** contains the candidate designs, including experiments that increased area. The iteration 13 snapshot pairs its own round logic with the controller linked from [rtl](rtl/).
- **[Vivado](vivado/)** contains the build scripts, routed reports, and local checkpoints for GUI inspection.
- **[Verification](verif/)** contains the golden-trace replay tools, the round testbench, and the simulation logs.
- **[First experiment](RESULTS.md)** and **[follow-up experiments](FOLLOWUP_RESULTS.md)** document the individual runs.

## Continuing the work

If you’re an AI agent picking up this project, start with the [AI handoff in the area and timing report](AREA_TIMING_REPORT.md#ai-handoff-for-future-tests). It identifies which sources to copy, how to keep a new experiment isolated, which behavior checks to run, and how to compare routed results. It also lists ideas that still need testing.
