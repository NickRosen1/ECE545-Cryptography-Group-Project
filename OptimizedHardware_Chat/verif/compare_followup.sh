#!/usr/bin/env bash
# Run after golden trace generation and the iteration 7 replay build.
set -euo pipefail
cd "$(dirname "$0")"
variants=(it10_absorb_word1 it11_key_nonce_words it12_upper_onehot)
if (( $# )); then variants=("$@"); fi
for design in "${variants[@]}"; do
    round=(../rtl/asconp.sv)
    if [[ -f "../iterations/$design/asconp.sv" ]]; then
        round=("${XILINX_VIVADO:?}/data/verilog/src/unisims/LUT6_2.v" "../iterations/$design/asconp.sv")
    fi
    replay/build_replay.sh "$design" crypto_core_2pass_opt "${round[@]}" \
        "../iterations/$design/crypto_core_2pass_opt.sv"
done
tmp=$(mktemp -d)
trap 'rm -f "$tmp/reference.bin" "$tmp/candidate.bin"; rmdir "$tmp"' EXIT
for name in official_mode{0,1} extended_mode{0,1} badtag_official_mode{0,1} badtag_ext{0,1,3,6,10}_mode0; do
    trace=traces/$name.trc
    test -s "$trace"
    ISAP_OUTPUT_DUMP="$tmp/reference.bin" replay/build/it7_with_shared_outputs/replay "$trace"
    for design in "${variants[@]}"; do
        ISAP_OUTPUT_DUMP="$tmp/candidate.bin" "replay/build/$design/replay" "$trace"
        cmp "$tmp/reference.bin" "$tmp/candidate.bin"
        echo "$design $name: all outputs identical to iteration 7"
    done
done
