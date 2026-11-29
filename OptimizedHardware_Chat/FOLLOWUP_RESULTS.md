# Further area experiments

Use `iterations/it13_packed_sbox` for the smallest measured Artix-7 core. Its controller links to the earlier low-word absorb candidate. Build it with the round in the same snapshot. Using the original shared round instead reproduces the parent.

| Core | Routed LUTs | Occupied slices | FFs | WNS (ns) | WHS (ns) | Maximum structural FF-to-FF levels |
|---|---:|---:|---:|---:|---:|---:|
| Iteration 7, local rebuild | 1,237 | 390 | 942 | 3.045 | 0.096 | 8 |
| Low-word absorb enable (parent of all four) | 1,225 | 389 | 942 | 3.085 | 0.096 | 8 |
| 10, explicit second absorb word enable and bit-39 padding | 1,295 | 417 | 942 | 2.962 | 0.094 | 8 |
| 11, fixed 32-bit key/nonce writes with per-word enables | 1,279 | 403 | 942 | 2.813 | 0.096 | 8 |
| 12, parallel gates for permutation/nonce/restore of upper 128 bits | 1,288 | 410 | 942 | 2.760 | 0.096 | 8 |
| 13, packed round substitution | **1,185** | **383** | 942 | 3.093 | 0.096 | 8 |

All measurements are core only, Vivado 2026.1 build 6511674, `crypto_core_2pass_opt` on `xc7a12tcsg325-3` with a 10 ns clock. The builds used the same out-of-context synthesis, optimization, placement, physical optimization, and routing flow. [Paired parent results](vivado/results/summary.csv) and [follow-up results](vivado/followup/results/summary.csv).

Each of the 64 bit columns in the Ascon round computes five substitution functions of the same five input bits. Iteration 13 uses two AMD LUT6_2 primitives per column. Each primitive evaluates two functions of the same inputs with I5 tied high. The fifth output uses an inferred table. Round-constant injection precedes substitution, and the original fixed rotates and diffusion XORs follow it on the same cycle. Dual-output LUT usage rose from 222 to 257 across the whole core. F7 usage fell from nine to eight. Both builds used zero block RAM, LUT RAM, or DSPs. The explicit primitive ties this version to FPGA tools with compatible LUT6_2 support.

Each candidate matched all 11 VHDL traces. Its sampled outputs, including invalid payloads, matched iteration 7 at all 1,848,718 cycles. The stimulus covers stalls and authentication failures, including the four original watchdog-ended forged-tag prefixes described in [the parent experiment](RESULTS.md). Vivado Simulator also passed 512 comparisons of the original and packed rounds covering every substitution input in each column for every 4-bit round-counter value. [First three replays](verif/followup.log), [packed replay](verif/packed_sbox.log), [independent round comparison](verif/round_sim/xsim.log), [routed depth](vivado/followup/results/it13_packed_sbox_core/structural_depth.txt).

## Reproduce the recommended core

With Vivado's environment loaded, Verilator on PATH, and the existing golden traces and iteration 7 replay binary from the parent experiment, run from this directory.

```sh
(cd verif && bash compare_followup.sh it13_packed_sbox)
cd vivado/followup
vivado -mode batch -source build.tcl -tclargs it13_packed_sbox core 10.0
vivado -mode batch -source check_depth.tcl -tclargs results/it13_packed_sbox_core
```
