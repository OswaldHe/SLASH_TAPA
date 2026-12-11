#!/usr/bin/env bash
###############################################################################
# run_xsim.sh
#
# Run the indexer_top testbench in Vivado XSim, building the real Xilinx
# Floating-Point Operator IP from rtl/*_ip/*.xci (no behavioral dummies).
#
# This is the XSim counterpart of run_iverilog.sh. The heavy lifting lives in
# run_xsim.tcl, which this wrapper drives through `vivado -mode batch`.
#
# Env knobs:
#   SIM_LOG      where to copy the combined Vivado/XSim log
#                (default: sim/build/tb_indexer_top_xsim.log)
#   SIM_TIMEOUT  wall-clock timeout for the whole flow (default: 3600s)
###############################################################################
set -euo pipefail

sim_dir="$(cd "$(dirname "$0")" && pwd)"
repo_root="$(cd "$sim_dir/.." && pwd)"
cd "$repo_root"

mkdir -p sim/build
log="${SIM_LOG:-sim/build/tb_indexer_top_xsim.log}"
timeout_duration="${SIM_TIMEOUT:-3600s}"
: > "$log"

echo "INFO: logging XSim build+simulation to $log"
echo "INFO: vivado wall-clock timeout is $timeout_duration" | tee -a "$log"

if ! command -v vivado >/dev/null 2>&1; then
    echo "FAIL: vivado not found on PATH (source the Vivado settings64.sh first)" | tee -a "$log"
    exit 1
fi

set +e
timeout --foreground "$timeout_duration" \
    vivado -mode batch -nojournal -notrace \
           -log sim/build/vivado_xsim.log \
           -source sim/run_xsim.tcl 2>&1 | tee -a "$log"
status=${PIPESTATUS[0]}
set -e

if [[ "$status" -eq 124 ]]; then
    echo "FAIL: vivado/xsim wall-clock timeout after $timeout_duration" | tee -a "$log"
    exit 124
fi

# Surface the testbench's own PASS/FAIL verdict as the script's exit status.
if grep -q "^PASS:" "$log"; then
    echo "RESULT: PASS" | tee -a "$log"
    exit 0
fi

echo "RESULT: FAIL (no PASS line from testbench; status=$status)" | tee -a "$log"
[[ "$status" -eq 0 ]] && status=1
exit "$status"
