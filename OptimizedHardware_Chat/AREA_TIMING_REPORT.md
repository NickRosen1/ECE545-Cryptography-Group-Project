# ISAP-A-128A FPGA area and timing report

**Iteration 13 is the smallest routed core measured in this workspace.** It uses **1,185 LUTs, 383 occupied slices, and 942 FFs**. It meets the 100 MHz constraint with **+3.093 ns setup slack and +0.096 ns hold slack**. Relative to iteration 7 rebuilt in the same Vivado version, the two retained changes saved **52 LUTs (4.2%) and 7 slices (1.8%)**. Maximum structural register-to-register depth was eight logic levels in both builds. [Iteration 7 results](vivado/results/it7_with_shared_outputs_core/summary.txt) · [Iteration 13 results](vivado/followup/results/it13_packed_sbox_core/summary.txt) · [Iteration 13 depth](vivado/followup/results/it13_packed_sbox_core/structural_depth.txt)

## Routed area and timing

All rows use Vivado 2026.1 build 6511674, Artix-7 part `xc7a12tcsg325-3`, and the `crypto_core_2pass_opt` core top with a 10 ns out-of-context clock. The flow uses rebuilt hierarchy, synthesis, optimization, placement, physical optimization, and routing. WNS and WHS are worst setup and hold slack. [Build script](vivado/followup/build.tcl)

| Core | LUTs | Occupied slices | FFs | WNS (ns) | WHS (ns) | Max. FF-to-FF levels |
|---|---:|---:|---:|---:|---:|---:|
| Iteration 7 rebuild | 1,237 | 390 | 942 | +3.045 | +0.096 | 8 |
| Low-word absorb enable (`opt`) | 1,225 | 389 | 942 | +3.085 | +0.096 | 8 |
| Iteration 10, second absorb word enable | 1,295 | 417 | 942 | +2.962 | +0.094 | 8 |
| Iteration 11, explicit key and nonce word enables | 1,279 | 403 | 942 | +2.813 | +0.096 | 8 |
| Iteration 12, parallel upper-state mux | 1,288 | 410 | 942 | +2.760 | +0.096 | 8 |
| **Iteration 13, packed Ascon S-box** | **1,185** | **383** | **942** | **+3.093** | **+0.096** | **8** |

Iterations 10–13 each start from the 1,225-LUT low-word core. Iterations 10–12 passed the behavioral checks and increased both routed area measures. Their sources and reports remain available for comparison. Iteration 13 has 257 logic LUTs using both outputs, compared with 222 in its parent. It uses eight F7 muxes, 15 CARRY4 primitives, and 20 control sets, with zero F8 muxes, LUT memory, block RAM, or DSPs. [Initial comparison CSV](vivado/results/summary.csv) · [Follow-up CSV](vivado/followup/results/summary.csv) · [Iteration 13 routed utilization](vivado/followup/results/it13_packed_sbox_core/utilization_routed.rpt)

### Earlier project results

The archived Vivado 2025.1 core comparison goes from **1,488 to 1,250 LUTs** and **456 to 394 occupied slices** between the straight SystemVerilog port and iteration 7. The main savings came from selecting the BDI/FIFO operand before a shared pad-and-absorb datapath (iteration 3), collecting 320-bit state writes into regional muxes (iteration 5), and sharing the keystream output XOR (iteration 7). Static Y also helped the final combination. Its effect depended on the parent design. The archived wrapper measurements were 1,653 → 1,400 LUTs and 513 → 457 slices. Use the named iteration 7 core report for the 2025.1 figures and the local rebuild above for the measured delta to iteration 13. [Optimization history](../OptimizedHardware/ITERATIONS.md) · [Archived iteration 7 core](../OptimizedHardware/vivado/results/it7_with_shared_outputs_core/summary.txt) · [Archived final wrapper](../OptimizedHardware/vivado/results/opt_wrapper/summary.txt)

## Retained RTL changes

1. **Enable writes only for the low absorb word.** Iteration 7 selected a 64-bit absorb candidate containing old-state feedback for the untouched word. The low-word edit loads `absorb_padded` into `isap_state_s[31:0]` only for `sel_absorb && word_idx_s == 0`. The upper absorb word still uses the original candidate, which handles the special bit-39 padding toggle. The edit saved **12 routed LUTs and one slice**. [Controller RTL](rtl/crypto_core_2pass_opt.sv) · [Low-word experiment](RESULTS.md)
2. **Pack the Ascon substitution functions into dual-output LUTs.** Each of the 64 bit columns computes five functions of the same five input bits. Iteration 13 puts four functions into two AMD `LUT6_2` primitives and infers the fifth function from a table. Round-constant injection still precedes substitution, and the original rotates and diffusion XORs run in the same combinational round. This edit saved **40 routed LUTs and six slices** on top of the low-word change. It requires a compatible FPGA primitive and its simulation model. [Packed round RTL](iterations/it13_packed_sbox/asconp.sv) · [Follow-up experiments](FOLLOWUP_RESULTS.md)

## Functional verification

Iteration 13 passed all **11 original-VHDL golden traces** and matched every sampled iteration 7 output over **1,848,718 cycles**, including invalid-cycle payloads, stalls, and reset. The runs recorded 41 rejected authentication handshakes across repeated trace modes. Four forged-tag traces reached the original VHDL testbench’s watchdog. Both cores matched on those traces through the recorded endpoint. Vivado Simulator also passed **512 round comparisons**, exercising every S-box input in every column at every 4-bit round-counter value. [Core replay log](verif/packed_sbox.log) · [Vivado Simulator log](verif/round_sim/xsim.log)

## AI handoff for future tests

- **Start from both iteration 13 sources.** Copy the controller with symlinks dereferenced and copy its sibling `asconp.sv` into a new named snapshot under `OptimizedHardware_Chat/iterations/`. The current controller in iteration 13 links to `rtl/crypto_core_2pass_opt.sv`. The follow-up Vivado script automatically picks the snapshot-local round. Keep existing snapshots and archived reports intact and use a unique name per experiment. [Iteration 13 snapshot](iterations/it13_packed_sbox/) · [Source selection](vivado/followup/build.tcl)
- **Preserve cycle behavior.** Compare every output, including idle payloads, with iteration 7. Preserve the interface, latency, long-message throughput of 2.75 cycles/byte, stall handling, and authentication rejection behavior. When touching the round, rerun the full-round comparison in addition to core replay. If the golden traces or iteration 7 replay executable are missing, generate and build them before running the follow-up checker. [Replay setup](RESULTS.md#reproduce) · [Round testbench](verif/tb_packed_round.sv)
- **Measure with the same implementation settings.** Compare against iteration 13 using Vivado 2026.1 and the same part, clock, and top. Record routed LUTs and occupied slices separately, along with FFs, other resources, WNS, WHS, and structural depth. Apply the project’s depth limit of eight levels relative to the current parent and check setup and hold at 100 MHz. The out-of-context build constrains the core clock. A wrapper experiment needs its own paired builds and results. [Depth check](vivado/followup/check_depth.tcl) · [Timing summary](vivado/followup/results/it13_packed_sbox_core/timing_summary.rpt)
- **Next unmeasured candidates.** Try using a statically reordered Y source indexed by the registered count to remove the next-count calculation from the `ybit_q` path. Check the first and final consumed bits in both re-keying modes. The worst iteration 13 setup path ends at `ybit_q_reg/D`. Another isolated option is to share the FIFO occupancy increment and decrement hardware while preserving event predicates and 16-bit wraparound. The routed reports give whole-core utilization, so judge each change with a separate paired build. [Iteration 13 critical paths](vivado/followup/results/it13_packed_sbox_core/critical_paths.rpt) · [Controller RTL](rtl/crypto_core_2pass_opt.sv)

### Reproduce or inspect

Run from `OptimizedHardware_Chat/` with the Vivado environment loaded and Verilator on PATH. The checker uses `XILINX_VIVADO` to find AMD's simulation model. Set `variant` to a new snapshot name for subsequent experiments. The commands below reproduce the measured iteration 13 build and write reports to its existing results directory.

```sh
variant=it13_packed_sbox
(cd verif && bash compare_followup.sh "$variant")
cd vivado/followup
vivado -mode batch -source build.tcl -tclargs "$variant" core 10.0
vivado -mode batch -source check_depth.tcl -tclargs "results/${variant}_core"
```

For GUI inspection, open the iteration 13 `routed.dcp` in Vivado 2026.1 and run `report_utilization -name it13_area` and `report_timing_summary -name it13_timing` in the Tcl Console. Compare against `vivado/results/opt_core/routed.dcp` for the packed-round delta, or `vivado/results/it7_with_shared_outputs_core/routed.dcp` for the combined delta. [Iteration 13 checkpoint](vivado/followup/results/it13_packed_sbox_core/routed.dcp)
