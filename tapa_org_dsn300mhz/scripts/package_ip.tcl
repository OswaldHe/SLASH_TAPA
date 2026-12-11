set script_dir  [file dirname [file normalize [info script]]]
set example_dir [file normalize [file join $script_dir ".."]]
set rtl_dir     [file join $example_dir "rtl"]
# Hand-written top wrapper (registered reset) around the unmodified TAPA RTL.
set wrap_dir    [file join $example_dir "wrap"]

proc add_unique {list_name value} {
  upvar 1 $list_name values
  if {[lsearch -exact $values $value] < 0} {
    lappend values $value
  }
}

proc strip_config_line {line} {
  regsub {#.*$} $line "" line
  return [string trim $line]
}

proc safe_name {name} {
  set safe [string tolower $name]
  regsub -all {[^A-Za-z0-9_]} $safe "_" safe
  return $safe
}

proc parse_connectivity_config {cfg_file} {
  if {![file exists $cfg_file]} {
    error "Connectivity config not found: $cfg_file"
  }

  set fh [open $cfg_file r]
  set lines [split [read $fh] "\n"]
  close $fh

  set kernel_name ""
  set kernel_instances {}
  foreach raw_line $lines {
    set line [strip_config_line $raw_line]
    if {$line eq ""} {
      continue
    }

    if {[regexp {^nk[[:space:]]*=[[:space:]]*([^:[:space:]]+):([0-9]+):([^:[:space:]]+)$} \
          $line -> name count instances]} {
      if {$kernel_name ne "" && $kernel_name ne $name} {
        error "Only one RTL kernel can be packaged per config: saw '$kernel_name' and '$name'"
      }
      set kernel_name $name
      set kernel_instances [split $instances "."]
    }
  }

  if {$kernel_name eq ""} {
    error "No nk=<kernel>:<count>:<instance> entry found in $cfg_file"
  }
  if {[llength $kernel_instances] == 0} {
    error "No kernel instance names found in nk= entry in $cfg_file"
  }

  set mem_axi_interfaces {}
  foreach raw_line $lines {
    set line [strip_config_line $raw_line]
    if {$line eq ""} {
      continue
    }

    if {[regexp {^sp[[:space:]]*=[[:space:]]*([^.[:space:]]+)\.([^:[:space:]]+):([^[:space:]]+)$} \
          $line -> instance iface target]} {
      if {[lsearch -exact $kernel_instances $instance] >= 0 &&
          ([string match "HBM*" $target] || $target eq "MEM")} {
        add_unique mem_axi_interfaces $iface
      }
    }
  }

  if {[llength $mem_axi_interfaces] == 0} {
    error "No memory sp=<instance>.<axi_if>:HBM* or :MEM entries found for kernel '$kernel_name' in $cfg_file"
  }

  return [dict create \
    kernel_name $kernel_name \
    kernel_instances $kernel_instances \
    mem_axi_interfaces $mem_axi_interfaces]
}

proc get_property_first {object properties} {
  foreach prop $properties {
    if {![catch {get_property $prop $object} value] && $value ne ""} {
      return $value
    }
  }
  return ""
}

proc bus_interface_name {bus_if} {
  set name [get_property_first $bus_if {NAME name}]
  if {$name ne ""} {
    return $name
  }
  return [lindex [split $bus_if "/"] end]
}

proc discover_axi_slave_busifs {core} {
  set result {}
  foreach bus_if [ipx::get_bus_interfaces -of_objects $core] {
    set name [bus_interface_name $bus_if]
    set mode [string tolower [get_property_first $bus_if {INTERFACE_MODE interface_mode MODE mode}]]
    set bus_type [string tolower [get_property_first $bus_if {BUS_TYPE_VLNV bus_type_vlnv}]]
    if {$mode eq "slave" && [string match "*axi*" $bus_type]} {
      add_unique result $name
    }
  }

  foreach fallback {s_axi_control s00_axi s_axi} {
    if {[llength $result] == 0 && [ipx::get_bus_interfaces $fallback -of_objects $core] ne ""} {
      add_unique result $fallback
    }
  }
  return $result
}

proc discover_busifs_by_type {core type_pattern fallback_names} {
  set result {}
  foreach bus_if [ipx::get_bus_interfaces -of_objects $core] {
    set bus_type [string tolower [get_property_first $bus_if {BUS_TYPE_VLNV bus_type_vlnv}]]
    if {[string match $type_pattern $bus_type]} {
      lappend result $bus_if
    }
  }

  if {[llength $result] == 0} {
    foreach fallback $fallback_names {
      set bus_if [ipx::get_bus_interfaces $fallback -of_objects $core]
      if {$bus_if ne ""} {
        lappend result $bus_if
      }
    }
  }
  return $result
}

set cfg_file [file join $example_dir "config.cfg"]
if {[llength $argv] >= 1 && [lindex $argv 0] ne ""} {
  set cfg_file [file normalize [lindex $argv 0]]
}

set cfg [parse_connectivity_config $cfg_file]
set kernel_name        [dict get $cfg kernel_name]
set mem_axi_interfaces [dict get $cfg mem_axi_interfaces]
set kernel_safe_name   [safe_name $kernel_name]

set build_dir [file join $example_dir "build" "package_ip"]
set ip_dir    [file join $example_dir "ip_repo" "${kernel_safe_name}_1_0"]
if {[llength $argv] >= 2 && [lindex $argv 1] ne ""} {
  set ip_dir [file normalize [lindex $argv 1]]
}

file mkdir $build_dir
file mkdir $ip_dir

create_project -force "${kernel_safe_name}_ip" $build_dir -part xcv80-lsva4737-2MHP-e-S
set_property target_language Verilog [current_project]

set rtl_sources {}
foreach pattern {*.v *.sv *.vh *.svh} {
  set rtl_sources [concat $rtl_sources [glob -nocomplain -type f [file join $rtl_dir $pattern]]]
}
set rtl_sources [concat $rtl_sources [glob -nocomplain -type f [file join $wrap_dir *.v]]]
set rtl_sources [lsort -unique $rtl_sources]
if {[llength $rtl_sources] == 0} {
  error "No RTL sources found in $rtl_dir"
}
add_files -norecurse $rtl_sources

# Memory init files referenced by $readmemh in the RTL (e.g. HLS ROMs). They must
# travel with the IP, otherwise synthesis initializes the ROM to zeros.
set rtl_data [lsort -unique [glob -nocomplain -type f [file join $rtl_dir *.dat]]]
if {[llength $rtl_data] > 0} {
  puts "Adding [llength $rtl_data] memory init file(s):"
  foreach f $rtl_data { puts "  $f" }
  add_files -norecurse $rtl_data
}

set private_ip_xcis {}
foreach pattern [list [file join $rtl_dir "*.xci"] [file join $rtl_dir "*" "*.xci"]] {
  set private_ip_xcis [concat $private_ip_xcis [glob -nocomplain -type f $pattern]]
}
set private_ip_xcis [lsort -unique $private_ip_xcis]
if {[llength $private_ip_xcis] > 0} {
  puts "Adding private IP XCI files:"
  foreach xci $private_ip_xcis {
    puts "  $xci"
  }
  add_files -norecurse $private_ip_xcis

  # The .xci cores were generated with an older Vitis/Vivado and come in
  # "locked" under the current tool version, which blocks generation/packaging.
  # Upgrade them to the running tool version first (same as sim/run_xsim.tcl).
  set private_ips [get_ips]
  if {[llength $private_ips] > 0} {
    puts "Upgrading private IP cores to the current Vivado version:"
    foreach ip $private_ips {
      puts "  $ip"
    }
    upgrade_ip -quiet $private_ips
  }
}

# Kernel synthesis constraints (packaged with the IP; used in its OOC synthesis).
set kernel_xdc [file join [file dirname [file normalize [info script]]] kernel_synth.xdc]
if {[file exists $kernel_xdc]} {
  puts "Adding kernel constraints: $kernel_xdc"
  add_files -fileset constrs_1 -norecurse $kernel_xdc
  set_property USED_IN {synthesis implementation out_of_context} [get_files $kernel_xdc]
}

set_property top $kernel_name [current_fileset]
update_compile_order -fileset sources_1

ipx::package_project \
  -root_dir $ip_dir \
  -vendor amd.com \
  -library slash_examples \
  -taxonomy /UserIP/SLASH \
  -name $kernel_name \
  -import_files \
  -set_current true

set core [ipx::current_core]
set_property name $kernel_name $core
set_property display_name "SLASH RTL Kernel: $kernel_name" $core
set_property description "RTL kernel packaged for SLASH from config.cfg connectivity metadata" $core
set_property version 1.0 $core

set assoc_busifs [discover_axi_slave_busifs $core]
foreach iface $mem_axi_interfaces {
  if {[ipx::get_bus_interfaces $iface -of_objects $core] eq ""} {
    puts "WARNING: memory AXI interface '$iface' from $cfg_file was not found in packaged IP"
  } else {
    add_unique assoc_busifs $iface
  }
}

set reset_ifs [discover_busifs_by_type $core "*reset*" {ap_rst_n aresetn resetn}]
set reset_names {}
foreach rst_if $reset_ifs {
  add_unique reset_names [bus_interface_name $rst_if]
}
set reset_name [lindex $reset_names 0]

set clock_ifs [discover_busifs_by_type $core "*clock*" {ap_clk aclk s00_axi_aclk}]
if {[llength $clock_ifs] == 0} {
  puts "WARNING: no clock bus interface found in packaged IP"
}
foreach clk_if $clock_ifs {
  if {[llength $assoc_busifs] > 0} {
    set assoc_busif [ipx::get_bus_parameters ASSOCIATED_BUSIF -of_objects $clk_if]
    if {$assoc_busif eq ""} {
      set assoc_busif [ipx::add_bus_parameter ASSOCIATED_BUSIF $clk_if]
    }
    set_property value [join $assoc_busifs ":"] $assoc_busif
  }

  if {$reset_name ne ""} {
    set assoc_reset [ipx::get_bus_parameters ASSOCIATED_RESET -of_objects $clk_if]
    if {$assoc_reset eq ""} {
      set assoc_reset [ipx::add_bus_parameter ASSOCIATED_RESET $clk_if]
    }
    set_property value $reset_name $assoc_reset
  }
}

foreach rst_if $reset_ifs {
  set rst_name [string tolower [bus_interface_name $rst_if]]
  if {[regexp {(_n|resetn|aresetn)$} $rst_name]} {
    set polarity [ipx::get_bus_parameters POLARITY -of_objects $rst_if]
    if {$polarity eq ""} {
      set polarity [ipx::add_bus_parameter POLARITY $rst_if]
    }
    set_property value "ACTIVE_LOW" $polarity
  }
}

ipx::update_checksums $core
ipx::check_integrity $core
ipx::save_core $core
close_project
