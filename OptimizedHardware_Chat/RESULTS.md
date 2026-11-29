# Low-word absorb enable experiment

The candidate saved 12 routed LUTs and one occupied slice relative to a fresh iteration 7 build. During an accepted absorb, the candidate writes the low 32 state bits directly from `absorb_padded` only for word 0. The upper rate word still uses the original next-state expression, including the cross-word padding bit at position 39.

## Routed core results

Vivado 2026.1 build 6511674, Linux, `xc7a12tcsg325-3`, 10.0 ns clock-only out-of-context constraint, top `crypto_core_2pass_opt`. Both builds used rebuilt hierarchy and the repository's synthesis, optimization, placement, physical optimization, and routing commands.

| Core | LUTs | Occupied slices | FFs | F7 muxes | WNS (ns) | WHS (ns) | Maximum structural FF-to-FF levels |
|---|---:|---:|---:|---:|---:|---:|---:|
| Iteration 7 | 1,237 | 390 | 942 | 8 | 3.045 | 0.096 | 8 |
| Low-word enable | 1,225 | 389 | 942 | 9 | 3.085 | 0.096 | 8 |

Both designs use 20 control sets and 15 CARRY4 primitives, with zero F8 muxes, inferred latches, LUT memories, DSPs, and block RAMs. The depth walk starts at all 942 FFs and includes data, enable, and set/reset dependencies. The maximum also agrees with each routed timing-path distribution. The archived iteration 7 result from Vivado 2025.1 was 1,250 LUTs and 394 slices. The measured edit delta comes from the two 2026.1 runs above.

## Behavior

Both cores passed all 11 golden traces. Across 1,848,718 sampled cycles each, both emitted identical values for every output, including invalid payloads and reset cycles. The golden checker separately checked valid payloads and handshakes across 1,848,707 non-reset cycles per core. The runs included 41 rejected authentication handshakes per core across repeated trace modes. All four ordinary official/extended vector simulations passed. The original VHDL testbench's watchdog ended four forged-tag extended runs (indices 1, 3, 6, 10). Both cores matched the rejection and the rest of each recorded prefix through timeout. This is simulation coverage.

## Reproduce

From this directory, with GHDL, Verilator, and Vivado on PATH, run the following. The reference snapshot, shared round, binding, and vector set are linked to the original repository. The `opt` target selects the local candidate.

```sh
(cd verif && ./make_golden_traces.sh > golden.log 2>&1 && ./compare.sh > compare.log 2>&1)
cd vivado
vivado -mode batch -source build.tcl -log it7.log -journal it7.jou -tclargs it7_with_shared_outputs core 10.0
vivado -mode batch -source build.tcl -log candidate.log -journal candidate.jou -tclargs opt core 10.0
vivado -mode batch -source check_depth.tcl -log depth.log -journal depth.jou -tclargs results/it7_with_shared_outputs_core results/opt_core
```

The simulator runs used Ubuntu's GHDL 1.0.0 mcode and Verilator 4.038. The copied replay harness can emit all sampled output words for binary comparison in addition to its existing golden checks. See [paired routed summaries](vivado/results/summary.csv), [candidate reports](vivado/results/opt_core/), and [trace comparisons](verif/compare.log).
