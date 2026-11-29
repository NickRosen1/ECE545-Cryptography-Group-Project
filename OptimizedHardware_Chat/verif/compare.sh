#!/usr/bin/env bash
# Compare each core to the original VHDL, and every output to the other SV core.
set -euo pipefail
cd "$(dirname "$0")"
reference=it7_with_shared_outputs
for design in "$reference" opt; do
    src=../rtl
    if [[ $design == "$reference" ]]; then src=../iterations/$reference; fi
    replay/build_replay.sh "$design" crypto_core_2pass_opt ../rtl/asconp.sv "$src/crypto_core_2pass_opt.sv"
done
tmp=$(mktemp -d)
trap 'rm -f "$tmp/reference.bin" "$tmp/candidate.bin"; rmdir "$tmp"' EXIT
for name in official_mode{0,1} extended_mode{0,1} badtag_official_mode{0,1} badtag_ext{0,1,3,6,10}_mode0; do
    trace=traces/$name.trc
    test -s "$trace"
    ISAP_OUTPUT_DUMP="$tmp/reference.bin" "replay/build/$reference/replay" "$trace"
    ISAP_OUTPUT_DUMP="$tmp/candidate.bin" replay/build/opt/replay "$trace"
    cmp "$tmp/reference.bin" "$tmp/candidate.bin"
    echo "$name: all iteration 7 and candidate output samples identical"
done
