# Codex AI prompt log for November 29, 2026

This session reviewed and tested area reductions for the ISAP-A-128A FPGA core. The prompts below are recorded in order, with a summary of the work each prompted.

## 1. Review the hardware and recommend a first experiment

> Review the ISAP-A-128A hardware in this repository. Determine which RTL changes reduced FPGA area between SystemVerilogHardware/ and OptimizedHardware/, then identify the most promising remaining opportunity to reduce area while preserving cycle-exact behavior. This is a design review. Leave the repository unchanged.
>
> 1. Reconstruct the optimization history from the RTL and routed reports.
>
> Start with SystemVerilogHardware/rtl/crypto_core_2pass.sv, OptimizedHardware/rtl/crypto_core_2pass_opt.sv, and the snapshots in OptimizedHardware/iterations/. Read OptimizedHardware/ITERATIONS.md for the parent of each iteration. Several iterations branch, so compare each snapshot with its actual parent. For each distinct change, explain what hardware it altered and show the measured change in routed LUTs, occupied slices, FFs, and timing.
>
> Use the straight SystemVerilog port as the baseline. The project records 1,488 LUTs and 456 slices for that core, versus 1,250 LUTs and 394 slices for iteration 7. Check those figures against the per-design reports in OptimizedHardware/vivado/results/. The collected CSV’s generic “opt” row has older figures, so use the named it7_with_shared_outputs_core reports for the comparison. Keep core-only and wrapper results separate. Explain at least one interaction where a change’s area impact depended on which other changes were present.
>
> 2. Inspect iteration 7 for remaining area opportunities.
>
> Read the current core and its asconp.sv round logic alongside the hierarchical utilization and critical-path reports. Trace wide signals from their sources through selection logic to their destination registers or outputs. Look for concrete opportunities such as mutually exclusive operations feeding duplicate logic, wide muxes with redundant inputs, or registers whose values are never needed simultaneously. Treat each as a hypothesis to check against the RTL. Account for existing sharing, and explain what makes any proposed change different from iterations 1–8.
>
> Preserve the external interface, cycle-by-cycle outputs and handshakes, latency, throughput in cycles per byte, backpressure behavior, and authentication-failure handling. Follow the project’s logic-depth constraint and retain setup and hold closure at 100 MHz. Report any tradeoff between LUT count, occupied slices, other FPGA resources, and timing.
>
> 3. Return a ranked recommendation and a reproducible first experiment.
>
> Give a compact table of the historical changes, followed by the strongest remaining candidates supported by the evidence. For each candidate, cite the file, signal or RTL block, and relevant report. Describe the proposed rewrite, the hardware it could eliminate, what extra logic it could introduce, and what could make it fail to save area. Clearly label measured results and predictions. If the reports cannot attribute LUTs to a particular expression, say so.
>
> Finish with the single experiment you would run first from iteration 7. Specify the smallest isolated RTL edit, the behavior most at risk, and how to check it using the existing golden-trace flow in OptimizedHardware/verif/. Describe how to compare the candidate against iteration 7 using the same Vivado 2025.1 build settings, xc7a12tcsg325-3 target, 10 ns clock, and top level. Judge area from placed-and-routed utilization, using Yosys estimates only for screening. If you find no credible opportunity, explain which evidence led you to that conclusion.

Codex reconstructed the optimization history by comparing each snapshot with its actual parent. It checked the archived Vivado 2025.1 core results of 1,488 → 1,250 LUTs and 456 → 394 occupied slices, kept wrapper figures separate, and recommended a low-word absorb enable as the first cycle-exact experiment. This review was read-only.

## 2. Implement the first experiment in a separate folder

> Could you do that? I would not like any of the current files to be edited. I would like for edited files to be placed in an OptimizedHardware_Chat folder. I would like for Vivado tests to be ran on it as well.

Codex created `OptimizedHardware_Chat/` and changed the low absorb-word write enable there. The local Vivado 2026.1 builds measured 1,237 → 1,225 routed LUTs and 390 → 389 slices, with setup and hold closure at 100 MHz and maximum register-to-register depth of eight. Both cores passed the 11 golden traces and matched every sampled output. [First experiment](../OptimizedHardware_Chat/RESULTS.md)

## 3. Find further area improvements

> Could you come up with anymore improvements that could decrease the area?

Codex tested four more variants from the low-word design. The second absorb word enable, explicit key/nonce word enables, and parallel upper-state mux increased area. Iteration 13 packed Ascon substitution functions into AMD dual-output LUTs, reaching 1,185 routed LUTs and 383 slices with +3.093 ns setup slack, +0.096 ns hold slack, 942 FFs, and eight logic levels. It passed the 11 golden traces, matched iteration 7 on all 1,848,718 sampled cycles, and passed 512 Vivado Simulator round comparisons. [Follow-up experiments](../OptimizedHardware_Chat/FOLLOWUP_RESULTS.md)

## 4. Explain how to verify the measurements in Vivado

> Could you tell me how I can verify these results in the Vivado gui?

Codex gave Vivado GUI and Tcl Console instructions for opening the routed iteration 13 and low-word parent checkpoints and regenerating utilization and timing reports. The expected comparison was 40 fewer LUTs and six fewer slices for the packed round. [Area and timing report](../OptimizedHardware_Chat/AREA_TIMING_REPORT.md#reproduce-or-inspect)

## 5. Write the area and timing report with an AI handoff

> Could you write a report file in OptimizedHardware_Chat with a report of the area and timing, changes made to the design to decrease area? I would like for there to also be an AI handoff area in case I need to run more tests on it in the future.

Codex wrote a report that consolidates the area and timing results, retained RTL changes, experiments that increased area, and verification evidence. Its handoff identifies the exact starting sources, reproduction commands, and untested ideas. [Area and timing report](../OptimizedHardware_Chat/AREA_TIMING_REPORT.md)

## 6. Write a general README

> Could you also write a README in the folder that also goes over everything and points to the area_timing_report if an ai agent needs to figure out where to go from there? I would like the readme to be more of a general overview more than going into the specifications

Codex added a short folder overview linking the RTL snapshots, Vivado artifacts, verification tools, and report handoff. [README](../OptimizedHardware_Chat/README.md)

## 7. Draft a commit message

> Could you write a commit message that goes over the changes?

Codex drafted a commit message titled “Reduce ISAP-A-128A FPGA area with packed Ascon S-boxes” covering the RTL changes, routed savings, verification, and documentation.

## 8. Update the AI prompt record

> Could you update the prompts codex gpt file to summarize this chat window? I would like for it to mention all of the prompts made to keep record of how we used AI on this project.

Codex updated this log with the user prompts in order, the outcome of each request, and links to the project artifacts.
