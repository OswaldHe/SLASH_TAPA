#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

mkdir -p sim/build
iverilog -g2012 -Wall -Wno-timescale -o sim/build/tb_vecadd.vvp -s tb_vecadd -f sim/files.f
vvp sim/build/tb_vecadd.vvp
