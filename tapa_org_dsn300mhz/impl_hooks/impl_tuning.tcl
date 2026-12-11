# Sourced by slashkit inside the RM project via config.cfg [user_region] pre_synth=.
set _impl_tuning_dir [file dirname [file normalize [info script]]]
set _cdc_xdc [file join $_impl_tuning_dir user_clk_cdc.xdc]

add_files -fileset constrs_1 -norecurse $_cdc_xdc
set_property USED_IN {implementation} [get_files $_cdc_xdc]
# Must be read after slashkit's user_clock.xdc creates user_clk.
set_property PROCESSING_ORDER LATE [get_files $_cdc_xdc]

set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED true [get_runs impl_1]
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.ARGS.DIRECTIVE AggressiveExplore [get_runs impl_1]

# Reset fanout (~33K loads on the HLS ap_rst_n_inv): replicate by hierarchy in
# opt_design (tested: 46 replicas of ~513 loads). phys_opt cannot do it: placed
# timing is -inf because of static HBM NoC paths, and forced replication is a no-op.
set_property -name {STEPS.OPT_DESIGN.ARGS.MORE OPTIONS} -value {-hier_fanout_limit 512} -objects [get_runs impl_1]

# Kernel synthesis options (no RTL change). The kernel IP is synthesized in its own
# out-of-context run, which normally only exists after launch_runs. Create the BD's
# OOC runs here (standard BD Tcl flow) so the kernel run can be configured:
#   -keep_equivalent_registers : keep the per-operator HLS clock-enable registers
#                                separate instead of one ~10K-load net
#   -fanout_limit 400          : let synthesis replicate other high-fanout drivers
set _bd [get_files -quiet slash_base.bd]
if {[llength $_bd]} {
    generate_target all $_bd
    create_ip_run $_bd
    set _krun [get_runs -quiet *indexer_top_0_0_synth_1]
    if {[llength $_krun]} {
        set_property STEPS.SYNTH_DESIGN.ARGS.KEEP_EQUIVALENT_REGISTERS true $_krun
        # No FANOUT_LIMIT run property in 2025.1; pass it as an extra synth_design option.
        set_property -name {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} -value {-fanout_limit 400} -objects $_krun
        puts "impl_tuning: kernel synth run $_krun: keep_equivalent_registers=[get_property STEPS.SYNTH_DESIGN.ARGS.KEEP_EQUIVALENT_REGISTERS $_krun], more options=[get_property {STEPS.SYNTH_DESIGN.ARGS.MORE OPTIONS} $_krun]"
    } else {
        puts "impl_tuning: WARNING kernel OOC synth run not found; synthesis options not applied"
    }
}

# W1-r: more routing effort for the last routing-only (0 logic level) paths.
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE AggressiveExplore [get_runs impl_1]
