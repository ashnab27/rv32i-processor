#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p results
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
run() {
    top=$1
    name=$2
    expected=$3
    shift 3
    iverilog -g2005 -s "$top" "$@" -o "$tmp/core.vvp" ./*.v pipeline/*.v tests/*.v
    vvp -n "$tmp/core.vvp" +waves > "results/$name.txt"
    if ! grep -qx "$expected" "results/$name.txt"; then
        cat "results/$name.txt"
        exit 1
    fi
    echo "$name  $expected"
}
run tb_processor baseline 'ALL TESTS PASSED'
run tb_processor pipeline 'ALL TESTS PASSED' -DPIPELINE
run tb_pipeline hazards 'PIPELINE TEST PASSED'
run tb_comparison comparison 'COMPARISON PASSED'
run tb_predictor predictor 'PREDICTOR TEST PASSED'
