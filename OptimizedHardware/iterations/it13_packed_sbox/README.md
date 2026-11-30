# it13_packed_sbox (final design)

Copied from `OptimizedHardware_Chat/` (Codex, GPT-6.2 Astra, medium effort; see
`Prompts/nov29CodexGPT6.2AstraMedium.md` and `OptimizedHardware_Chat/AREA_TIMING_REPORT.md`)
as real files instead of symbolic links, so it builds on Windows too.

- `crypto_core_2pass_opt.sv`: it7 plus one change: during an absorb, the low
  32-bit rate word is written only when word 0 is absorbed (OptimizedHardware_Chat/rtl).
- `asconp.sv`: the Ascon-p round with each bit column's five S-box outputs
  packed into two Xilinx `LUT6_2` dual-output LUTs plus one inferred LUT.
  It instantiates a Xilinx primitive, so it builds only with AMD/Xilinx tools;
  `verif/lut6_2_model.sv` is a behavioral model for open-source simulation.

Verified: matches all 11 golden traces (verif/check_core.sh it13_packed_sbox).
