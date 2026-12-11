# Kernel-IP constraints, packaged with the IP by package_ip.tcl and applied in the
# kernel's out-of-context synthesis. Constraints only; the TAPA RTL is unchanged.
# The clock-enable fan-out is handled by -keep_equivalent_registers (impl_hooks/impl_tuning.tcl);
# a DONT_TOUCH on grp_fu_*_ce_reg in XDC does not stop the merge (measured in T2a).
#
# topk_parallel_cmp one-hot FSM state registers drive ~4K loads; let synthesis replicate them.
set_property MAX_FANOUT 256 [get_cells -quiet -hierarchical -filter {NAME =~ *topk_parallel_cmp*/ap_CS_fsm_reg*}]
