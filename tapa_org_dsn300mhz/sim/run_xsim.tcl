###############################################################################
# run_xsim.tcl
#
# Build the indexer_top testbench in Vivado's XSim simulator.
#
# Unlike the iverilog flow (sim/run_iverilog.sh + sim/rtl/fp_ip_emu.sv), this
# does NOT substitute behavioral dummies for the floating-point "private" IP.
# Instead it imports the real Xilinx Floating-Point Operator cores from their
# .xci sources (rtl/*_ip/*.xci), generates their simulation models, and lets
# XSim simulate them directly.
#
# Usage (normally via run_xsim.sh):
#   vivado -mode batch -source sim/run_xsim.tcl
###############################################################################

set sim_dir   [file normalize [file dirname [info script]]]
set repo_root [file normalize $sim_dir/..]
set rtl_dir   $repo_root/rtl
set build_dir $sim_dir/build/xsim_proj
set part      xcv80-lsva4737-2MHP-e-S
set tb_top    tb_indexer_top

puts "INFO: repo_root  = $repo_root"
puts "INFO: rtl_dir    = $rtl_dir"
puts "INFO: build_dir  = $build_dir"
puts "INFO: part       = $part"

file mkdir $sim_dir/build

# Fresh project every run so stale IP generations never leak in.
create_project -force -part $part $tb_top $build_dir
set_property target_language Verilog [current_project]
set_property target_simulator XSim   [current_project]

# ---------------------------------------------------------------------------
# Design RTL: the Vitis HLS output. This includes the thin IP-wrapper modules
# (e.g. bm25_idf_fadd_32ns_32ns_32_1_primitive_dsp_1.v) that instantiate the
# corresponding *_ip core produced from the .xci below.
# ---------------------------------------------------------------------------
set rtl_files [concat [glob -nocomplain $rtl_dir/*.v] [glob -nocomplain $repo_root/wrap/*.v]]
if {[llength $rtl_files] == 0} {
    error "No RTL .v files found in $rtl_dir"
}
add_files -norecurse $rtl_files
puts "INFO: added [llength $rtl_files] RTL source files"

# Memory init files for $readmemh (HLS ROMs); xsim copies them into the run dir.
set rtl_data [glob -nocomplain $rtl_dir/*.dat]
if {[llength $rtl_data] > 0} {
    add_files -norecurse $rtl_data
    puts "INFO: added [llength $rtl_data] memory init file(s)"
}

# ---------------------------------------------------------------------------
# The "private" floating-point IP. Import every .xci and generate its
# simulation target so XSim has the real core (no fp_ip_emu.sv dummies).
# ---------------------------------------------------------------------------
set xci_files [glob -nocomplain $rtl_dir/*_ip/*.xci]
if {[llength $xci_files] == 0} {
    error "No IP .xci files found under $rtl_dir/*_ip/"
}
puts "INFO: importing [llength $xci_files] floating-point IP cores"
import_ip $xci_files

set ips [get_ips]

# The .xci cores were produced by Vitis HLS 2024.2; under a newer Vivado they
# come in "locked" and generate_target silently refuses ("file is locked").
# Upgrade them to the running tool version first so the cores can be generated.
puts "INFO: IP status before upgrade:"
report_ip_status -quiet
puts "INFO: upgrading IP cores to the current Vivado version"
upgrade_ip -quiet $ips

puts "INFO: generating simulation models for IPs: $ips"
generate_target simulation $ips
export_ip_user_files -of_objects $ips -no_script -sync -force -quiet

# ---------------------------------------------------------------------------
# Testbench
# ---------------------------------------------------------------------------
add_files -fileset sim_1 -norecurse $sim_dir/$tb_top.sv
set_property top $tb_top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Run until the testbench itself calls $finish (it has its own watchdog timeout).
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]

# ---------------------------------------------------------------------------
# Compile + elaborate + simulate with XSim. This also auto-compiles the
# floating_point_v7_1 simulation library the IP cores depend on.
# ---------------------------------------------------------------------------
puts "INFO: launching XSim behavioral simulation"
launch_simulation

set sim_log [file normalize $build_dir/$tb_top.sim/sim_1/behav/xsim/simulate.log]
puts "INFO: simulation finished; log at $sim_log"

close_sim -quiet
