

set PROJECT_ROOT [file dirname [file normalize [info script]]]
set LOG_DIR      [file join $PROJECT_ROOT Logs]
set REPORT_DIR   [file join $PROJECT_ROOT Reports]
set SUMMARY_FILE [file join $REPORT_DIR flow_summary.txt]

set DEFAULT_SC_LIB_ROOT "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
if {![info exists ::env(SC_LIB_ROOT)] || $::env(SC_LIB_ROOT) eq ""} {
    set ::env(SC_LIB_ROOT) $DEFAULT_SC_LIB_ROOT
}
set SC_LIB_ROOT [file normalize $::env(SC_LIB_ROOT)]

# ------------------------------ helpers -------------------------------------
proc say {message} { puts "[clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}]  $message" }
proc ensure_dir {path} { if {![file isdirectory $path]} { file mkdir $path } }
proc is_windows {} { return [expr {$::tcl_platform(platform) eq "windows"}] }
proc null_device {} { return [expr {[is_windows] ? "NUL" : "/dev/null"}] }

proc env_or_default {name default_value} {
    if {[info exists ::env($name)] && $::env($name) ne ""} { return $::env($name) }
    return $default_value
}

# returns the executable path, or "" when it is not installed / not on PATH
proc find_tool {env_name default_name} {
    return [auto_execok [env_or_default $env_name $default_name]]
}
proc resolve_tool {env_name default_name} {
    set resolved [find_tool $env_name $default_name]
    if {$resolved eq ""} {
        error "TOOL_MISSING: cannot find '[env_or_default $env_name $default_name]'. Set $env_name to the full path or add it to PATH."
    }
    return $resolved
}


proc require_linux {stage} {
    if {[is_windows]} {
        error "TOOL_MISSING: stage '$stage' needs the Synopsys tools, which are Linux-only. Run this stage on the Linux lab machine."
    }
}

proc record_status {stage status details} {
    global SUMMARY_FILE
    ensure_dir [file dirname $SUMMARY_FILE]
    set f [open $SUMMARY_FILE a]
    puts $f [format "%-20s | %-8s | %s | %s" $stage $status [clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}] $details]
    close $f
}

proc project_relative {path} {
    global PROJECT_ROOT
    set prefix "${PROJECT_ROOT}/"
    if {[string first $prefix $path] == 0} { return [string range $path [string length $prefix] end] }
    return $path
}

proc read_text {path} { set f [open $path r]; set t [read $f]; close $f; return $t }

# first Error/Fatal lines + last lines of a tool log (Questa and Synopsys formats)
proc log_hint {log} {
    if {![file exists $log]} { return "" }
    set lines [split [string trimright [read_text $log]] "\n"]
    set errs {}
    foreach l $lines {
        if {[regexp {^\s*(#\s*)?(\*\*\s*)?(Error|ERROR|Fatal)} $l]} {
            lappend errs $l
            if {[llength $errs] >= 6} break
        }
    }
    set out ""
    if {[llength $errs] > 0} { append out "\nFirst errors in the log:\n  [join $errs "\n  "]" }
    append out "\nLast lines of the log:\n  [join [lrange $lines end-9 end] "\n  "]"
    return $out
}

proc run_external {stage cwd tool_name args} {
    global LOG_DIR
    ensure_dir $LOG_DIR
    set log_file [file join $LOG_DIR "${stage}.log"]
    set old_pwd [pwd]
    cd $cwd
    set command [concat $tool_name $args]   
    set ::STAGE_START [clock seconds]
    say "START $stage: [join $command { }] (cwd: [pwd])"
    set run_cmd [concat exec $command [list < [null_device] > $log_file 2>@1]]
    set code [catch {eval $run_cmd} result]
    cd $old_pwd
    if {$code != 0} {
        say "ERROR $stage failed. See $log_file"
        record_status $stage FAILED "See [project_relative $log_file]"
        return -code error "$stage failed: $result[log_hint $log_file]"
    }
    say "PASS $stage. Log: [project_relative $log_file]"
    record_status $stage PASS "Log: [project_relative $log_file]"
    return $log_file
}

proc require_outputs {stage log paths} {
    global STAGE_START
    foreach p $paths {
        if {![file exists $p]} {
            error "$stage did not produce [project_relative $p]. The tool exited without writing it - see [project_relative $log].[log_hint $log]"
        }
        if {[file mtime $p] < ($STAGE_START - 2)} {
            error "$stage: [project_relative $p] is an OLD file (not rewritten by this run) - the script stopped early. See [project_relative $log].[log_hint $log]"
        }
    }
}

proc require_files {stage paths} {
    foreach p $paths { if {![file exists $p]} { error "$stage prerequisite missing: $p" } }
}

# EDA shells often exit 0 even when the script failed -> scan the log for message IDs
proc fail_if_text_has {stage file patterns} {
    set txt [read_text $file]
    foreach p $patterns {
        if {[regexp -- $p $txt]} {
            set hint ""
            if {[string match *.log $file]} { set hint [log_hint $file] }
            error "$stage: found '$p' in [project_relative $file]. Fix this before continuing.$hint"
        }
    }
}

proc netlist_undefined_modules {netlist} {
    set txt [read_text $netlist]
    set defined {}
    foreach {m name} [regexp -all -inline -line {^\s*module\s+([A-Za-z0-9_]+)} $txt] { lappend defined $name }
    set skip {input output inout wire reg assign module endmodule supply0 supply1}
    set missing {}
    foreach {m type} [regexp -all -inline -line {^\s+([A-Za-z_][A-Za-z0-9_]*)\s+[^\s(]+\s*\(} $txt] {
        if {[lsearch -exact $skip $type] >= 0} continue
        if {[regexp {_X[0-9]+$} $type]} continue          ;# Nangate library cell
        if {[lsearch -exact $defined $type] < 0 && [lsearch -exact $missing $type] < 0} { lappend missing $type }
    }
    return $missing
}

proc check_netlist_complete {stage netlist} {
    set missing [netlist_undefined_modules $netlist]
    if {[llength $missing] > 0} {
        error "$stage: netlist [project_relative $netlist] instantiates modules it never defines: [join $missing {, }].\
These are black boxes (their logic is missing, so area/power/timing and gate-level simulation are wrong).\
Re-run synthesis and check synthesis/report/synth_reference.rpt / check_design output."
    }
}


proc note_timing_summary {stage summary_file} {
    if {![file exists $summary_file]} return
    set txt [read_text $summary_file]
    if {[string first VIOLATED $txt] >= 0} {
        say "WARNING $stage: timing VIOLATED in at least one corner - see [project_relative $summary_file]"
        record_status $stage WARN "Timing violated in at least one corner: [project_relative $summary_file]"
    }
}

proc check_pdk {need_physical} {
    global SC_LIB_ROOT
    set base [file join $SC_LIB_ROOT lib Front_End Liberty NLDM]
    set required [list \
        [file join $base NangateOpenCellLibrary_ss0p95v125c.db] \
        [file join $base NangateOpenCellLibrary_ff1p25vn40c.db] \
        [file join $base NangateOpenCellLibrary_tt1p1v25c.db] \
        [file join $base NangateOpenCellLibrary_ss0p95vn40c.db] \
        [file join $base NangateOpenCellLibrary_ff1p25v0c.db]]
    if {$need_physical} {
        lappend required \
            [file join $SC_LIB_ROOT tech techfile milkyway FreePDK45_10m.tf] \
            [file join $SC_LIB_ROOT tech rcxt FreePDK45_10m_Cmax.tlup] \
            [file join $SC_LIB_ROOT tech rcxt FreePDK45_10m_Cmin.tlup] \
            [file join $SC_LIB_ROOT tech rcxt FreePDK45_10m.map] \
            [file join $SC_LIB_ROOT tech strmout FreePDK45_10m_gdsout.map] \
            [file join $SC_LIB_ROOT lib Back_End mdb]
    }
    foreach p $required {
        if {![file exists $p]} {
            error "PDK file/folder not found: $p\nSet SC_LIB_ROOT to the NangateOpenCellLibrary_PDKv1_3_v2010_12 directory."
        }
    }
}

proc copy_dir_contents {src dst} {
    if {![file isdirectory $src]} return
    ensure_dir $dst
    foreach item [glob -nocomplain -directory $src *] { file copy -force $item $dst }
}

proc collect_reports {name sources} {
    global REPORT_DIR
    set dst [file join $REPORT_DIR $name]
    ensure_dir $dst
    foreach src $sources {
        if {[file exists $src]} {
            if {[file isdirectory $src]} { copy_dir_contents $src [file join $dst [file tail $src]] } \
            else { file copy -force $src $dst }
        }
    }
}

proc create_project_folders {} {
    global LOG_DIR REPORT_DIR
    foreach p [list $LOG_DIR $REPORT_DIR \
        [file join $REPORT_DIR Simulation] [file join $REPORT_DIR MATLAB_Bonus] \
        [file join $REPORT_DIR Synthesis] [file join $REPORT_DIR PreLayout_STA] \
        [file join $REPORT_DIR GateLevelSimulation] [file join $REPORT_DIR PlaceAndRoute] \
        [file join $REPORT_DIR PostLayout_STA]] { ensure_dir $p }
}

# ------------------------------- stages -------------------------------------
proc check_sim_pass {log pass_text what} {
    set txt [read_text $log]
    if {[string first $pass_text $txt] < 0 || [regexp {\[FAIL\]|FAIL:|test case\(s\) failed} $txt]} {
        error "$what did not report a clean PASS. Inspect $log[log_hint $log]"
    }
}

proc run_basic_simulation {} {
    global PROJECT_ROOT
    set do_file [file join $PROJECT_ROOT RTL system run_batch.do]
    require_files "Basic RTL simulation" [list $do_file \
        [file join $PROJECT_ROOT RTL TX Hamming_encode.v] [file join $PROJECT_ROOT RTL TX tx_fsm.v] \
        [file join $PROJECT_ROOT RTL TX Tx_wrapper.v] [file join $PROJECT_ROOT RTL RX headerdecoder.v] \
        [file join $PROJECT_ROOT RTL RX paritycheck.v] [file join $PROJECT_ROOT RTL RX rx_fsm.v] \
        [file join $PROJECT_ROOT RTL RX top.v] [file join $PROJECT_ROOT RTL system transceiver_top.v] \
        [file join $PROJECT_ROOT RTL system tb_transceiver_top.v]]
    set vsim [resolve_tool VSIM_CMD vsim]
    set log [run_external basic_rtl_simulation [file dirname $do_file] $vsim -c -do [list do [file tail $do_file]]]
    if {[regexp {license process} [read_text $log]]} { error "Questa could not get a license - see $log" }
    check_sim_pass $log "All test cases passed." "Basic RTL simulation"
    collect_reports Simulation [list $log]
}

proc run_matlab_bonus {} {
    global PROJECT_ROOT
    set bonus_dir [file join $PROJECT_ROOT RTL bonus]
    set do_file [file join $bonus_dir run_batch.do]
    require_files "MATLAB bonus verification" [list [file join $bonus_dir transceiver.m] \
        [file join $bonus_dir tx_hamming.m] [file join $bonus_dir rx_hamming.m] \
        [file join $bonus_dir tb_transceiver_top.v] $do_file]
    set matlab [resolve_tool MATLAB_CMD matlab]
    set vsim   [resolve_tool VSIM_CMD vsim]
    set matlab_log [run_external matlab_vector_generation $bonus_dir $matlab -batch "transceiver"]
    set vector_file [file join $bonus_dir matlab_vectors.txt]
    require_outputs "MATLAB vector generation" $matlab_log [list $vector_file]
    set sim_log [run_external matlab_rtl_comparison $bonus_dir $vsim -c -do [list do [file tail $do_file]]]
    check_sim_pass $sim_log "PASS: RTL results match" "MATLAB/RTL comparison"
    collect_reports MATLAB_Bonus [list $matlab_log $sim_log $vector_file]
}

proc run_bonus_sim_only {} {
    global PROJECT_ROOT
    set bonus_dir [file join $PROJECT_ROOT RTL bonus]
    set do_file [file join $bonus_dir run_batch.do]
    set vector_file [file join $bonus_dir matlab_vectors.txt]
    require_files "MATLAB bonus simulation" [list $do_file $vector_file]
    set vsim [resolve_tool VSIM_CMD vsim]
    set sim_log [run_external matlab_rtl_comparison $bonus_dir $vsim -c -do [list do [file tail $do_file]]]
    check_sim_pass $sim_log "PASS: RTL results match" "MATLAB/RTL comparison"
    collect_reports MATLAB_Bonus [list $sim_log $vector_file]
}

proc run_synthesis {} {
    global PROJECT_ROOT
    require_linux synth
    check_pdk 0
    set script [file join $PROJECT_ROOT synthesis syn.tcl]
    require_files Synthesis [list $script]
    set dc [resolve_tool DC_SHELL_CMD dc_shell]
    set log [run_external synthesis [file dirname $script] $dc -f [file tail $script]]
    set net [file join $PROJECT_ROOT synthesis output transceiver_top.v]
    require_outputs Synthesis $log [list $net \
        [file join $PROJECT_ROOT synthesis output transceiver_top.sdc] \
        [file join $PROJECT_ROOT synthesis output transceiver_top.sdf] \
        [file join $PROJECT_ROOT synthesis report synth_area.rpt] \
        [file join $PROJECT_ROOT synthesis report synth_timing.rpt] \
        [file join $PROJECT_ROOT synthesis report synth_power.rpt]]
    # dc_shell returns 0 even with unresolved references -> check explicitly
    fail_if_text_has Synthesis $log {{\(UID-341\)} {\(LNK-005\)} {\(LNK-003\)} {\(CMD-081\)}}
    fail_if_text_has Synthesis [file join $PROJECT_ROOT synthesis report synth_area.rpt] {{has '[0-9]+' unresolved references}}
    check_netlist_complete Synthesis $net
    collect_reports Synthesis [list [file join $PROJECT_ROOT synthesis report] [file join $PROJECT_ROOT synthesis output] $log]
}

proc run_pre_layout_sta {} {
    global PROJECT_ROOT
    require_linux sta_pre
    check_pdk 0
    set script [file join $PROJECT_ROOT STA sta.tcl]
    set net [file join $PROJECT_ROOT synthesis output transceiver_top.v]
    require_files "Pre-layout STA" [list $net [file join $PROJECT_ROOT synthesis output transceiver_top.sdc] $script]
    check_netlist_complete "Pre-layout STA" $net
    set pt [resolve_tool PT_SHELL_CMD pt_shell]
    set log [run_external pre_layout_sta [file dirname $script] $pt -f [file tail $script]]
    fail_if_text_has "Pre-layout STA" $log {{was not successfully linked} {\(LNK-003\)} {\(CMD-081\)}}
    set summary [file join $PROJECT_ROOT STA reports summary_MET_VIOLATED.rpt]
    require_outputs "Pre-layout STA" $log [list $summary]
    collect_reports PreLayout_STA [list [file join $PROJECT_ROOT STA reports] $log]
    note_timing_summary sta_pre $summary
}

proc run_gate_level_sim {} {
    global PROJECT_ROOT
    check_pdk 0
    set net [file join $PROJECT_ROOT synthesis output transceiver_top.v]
    set script [file join $PROJECT_ROOT GLS run_all_gls.tcl]
    require_files "Gate-level simulation" [list $net \
        [file join $PROJECT_ROOT synthesis output transceiver_top.sdf] \
        [file join $PROJECT_ROOT RTL system tb_transceiver_top.v] $script]
    check_netlist_complete "Gate-level simulation" $net
    set vsim [resolve_tool VSIM_CMD vsim]
    set log [run_external gate_level_simulation [file dirname $script] $vsim -c -do "do [file tail $script]"]
    check_sim_pass $log "All test cases passed." "Gate-level simulation"
    collect_reports GateLevelSimulation [list $log]
}

proc run_place_and_route {} {
    global PROJECT_ROOT
    require_linux pnr
    check_pdk 1
    set script [file join $PROJECT_ROOT PnR PnR.tcl]
    set net [file join $PROJECT_ROOT synthesis output transceiver_top.v]
    require_files "Place and route" [list $net [file join $PROJECT_ROOT synthesis output transceiver_top.sdc] $script]
    check_netlist_complete "Place and route" $net
    set icc [resolve_tool ICC_SHELL_CMD icc_shell]
    set log [run_external place_and_route [file dirname $script] $icc -f [file tail $script]]
    fail_if_text_has "Place and route" $log {{\(CMD-081\)}}
    require_outputs "Place and route" $log [list \
        [file join $PROJECT_ROOT PnR output transceiver_top.gds] \
        [file join $PROJECT_ROOT PnR output transceiver_top.spef] \
        [file join $PROJECT_ROOT PnR output transceiver_top_icc_nopg.v]]
    collect_reports PlaceAndRoute [list [file join $PROJECT_ROOT PnR report] [file join $PROJECT_ROOT PnR output] $log]
}

proc run_post_layout_sta {} {
    global PROJECT_ROOT STAGE_START
    require_linux sta_post
    check_pdk 0
    set script [file join $PROJECT_ROOT PnR pt_sta.tcl]
    require_files "Post-layout STA" [list \
        [file join $PROJECT_ROOT PnR output transceiver_top_icc_nopg.v] \
        [file join $PROJECT_ROOT PnR output transceiver_top.spef] \
        [file join $PROJECT_ROOT synthesis output transceiver_top.sdc] $script]
    set pt [resolve_tool PT_SHELL_CMD pt_shell]
    set log [run_external post_layout_sta [file dirname $script] $pt -f [file tail $script]]
    fail_if_text_has "Post-layout STA" $log {{was not successfully linked} {\(LNK-003\)} {\(CMD-081\)}}
    set reports [file join $PROJECT_ROOT PnR pt_reports]
    set fresh {}
    foreach f [glob -nocomplain -types f -directory $reports *] {
        if {[file mtime $f] >= ($STAGE_START - 2)} { lappend fresh $f }
    }
    if {[llength $fresh] == 0} {
        error "Post-layout STA wrote no new reports in PnR/pt_reports.[log_hint $log]"
    }
    collect_reports PostLayout_STA [list $reports $log]
    foreach f $fresh { note_timing_summary sta_post $f }
}

proc clean_generated_files {} {
    global PROJECT_ROOT
  
    set dirs [list]
    foreach d {RTL/system RTL/bonus RTL/TX RTL/RX GLS synthesis} { lappend dirs [eval file join [list $PROJECT_ROOT] [split $d /] work] }
    foreach d [glob -nocomplain [file join $PROJECT_ROOT synthesis alib-*]] { lappend dirs $d }
    foreach d $dirs { if {[file exists $d]} { file delete -force $d } }
    foreach pattern [list \
        [file join $PROJECT_ROOT RTL * *.wlf] [file join $PROJECT_ROOT GLS *.wlf] \
        [file join $PROJECT_ROOT RTL * transcript] [file join $PROJECT_ROOT GLS transcript] \
        [file join $PROJECT_ROOT GLS NangateOpenCellLibrary_local.v] \
        [file join $PROJECT_ROOT synthesis default.svf] [file join $PROJECT_ROOT synthesis filenames.log] \
        [file join $PROJECT_ROOT synthesis command.log]] {
        foreach f [glob -nocomplain $pattern] { file delete -force $f }
    }
    say "Removed simulator/synthesis caches. Reports and design outputs were preserved."
}

proc print_status {} {
    global SC_LIB_ROOT PROJECT_ROOT
    puts "\nPlatform : $::tcl_platform(os) ($::tcl_platform(platform))"
    puts "Project  : $PROJECT_ROOT"
    puts "PDK root : $SC_LIB_ROOT  \[[expr {[file isdirectory $SC_LIB_ROOT] ? "found" : "NOT FOUND"}]\]"
    puts "\nTools:"
    foreach {label env def stages} {
        Questa/ModelSim VSIM_CMD vsim "sim, bonus, gls"
        MATLAB MATLAB_CMD matlab "bonus"
        DesignCompiler DC_SHELL_CMD dc_shell "synth"
        PrimeTime PT_SHELL_CMD pt_shell "sta_pre, sta_post"
        ICCompiler ICC_SHELL_CMD icc_shell "pnr"} {
        set p [find_tool $env $def]
        puts [format "  %-16s %-8s %-40s (%s)" $label [expr {$p eq "" ? "MISSING" : "found"}] [lindex $p 0] $stages]
    }
    if {[is_windows]} { puts "\nNote: Windows detected - Synopsys stages (synth, sta_pre, sta_post, pnr) cannot run here." }
    puts ""
}

proc print_help {} {
    puts "\nASIC Project - Bonus Part 2 automation"
    puts "Usage: tclsh main.tcl <stage>"
    puts "\nStages:"
    puts "  status      Show platform, tools found and PDK location"
    puts "  setup       Create Logs/Reports directories and check project structure"
    puts "  sim         RTL system testbench in Questa                     (Linux or Windows)"
    puts "  bonus       MATLAB vector generation + MATLAB-vs-RTL check      (Linux or Windows)"
    puts "  bonus_sim   MATLAB-vs-RTL check using the existing vectors      (Linux or Windows)"
    puts "  synth       Design Compiler synthesis                           (LINUX)"
    puts "  sta_pre     Pre-layout multi-corner STA, PrimeTime              (LINUX)"
    puts "  gls         Gate-level simulation with the synthesis SDF        (needs PDK -> Linux)"
    puts "  pnr         IC Compiler floorplan/place/CTS/route               (LINUX)"
    puts "  sta_post    Post-layout multi-corner STA with SPEF              (LINUX)"
    puts "  rtl         sim + bonus"
    puts "  backend     synth + sta_pre + gls + pnr + sta_post"
    puts "  all         rtl + backend"
    puts "  clean       Remove only simulator/synthesis caches"
    puts "\nEnvironment overrides:"
    puts "  SC_LIB_ROOT VSIM_CMD MATLAB_CMD DC_SHELL_CMD ICC_SHELL_CMD PT_SHELL_CMD"
    puts "  SKIP_MISSING=1   skip (instead of stopping at) a stage whose tool is not installed"
    puts "Example: SKIP_MISSING=1 tclsh main.tcl all\n"
}

# ------------------------------- Main ---------------------------------------
create_project_folders
set stage [string tolower [lindex $argv 0]]
if {$stage eq ""} { set stage help }

switch -- $stage {
    help - -h - --help { print_help; exit 0 }
    status { print_status; exit 0 }
    setup {
        set required [list \
            [file join $PROJECT_ROOT RTL TX Hamming_encode.v] [file join $PROJECT_ROOT RTL RX rx_fsm.v] \
            [file join $PROJECT_ROOT RTL system transceiver_top.v] [file join $PROJECT_ROOT synthesis syn.tcl] \
            [file join $PROJECT_ROOT PnR PnR.tcl] [file join $PROJECT_ROOT STA sta.tcl]]
        require_files setup $required
        say "Project structure check passed."
        record_status setup PASS "Project source and main flow scripts found."
        exit 0
    }
    clean {
        clean_generated_files
        record_status clean PASS "Generated caches removed; reports preserved."
        exit 0
    }
    sim       { set stages {sim} }
    bonus     { set stages {bonus} }
    bonus_sim { set stages {bonus_sim} }
    synth     { set stages {synth} }
    sta_pre   { set stages {sta_pre} }
    gls       { set stages {gls} }
    pnr       { set stages {pnr} }
    sta_post  { set stages {sta_post} }
    rtl       { set stages {sim bonus} }
    backend   { set stages {synth sta_pre gls pnr sta_post} }
    all       { set stages {sim bonus synth sta_pre gls pnr sta_post} }
    default   { print_help; exit 2 }
}

# new run header; previous history in the summary file is kept
set sf [open $SUMMARY_FILE a]
puts $sf ""
puts $sf "RUN: tclsh main.tcl $stage   |   [clock format [clock seconds]]"
puts $sf "Project: $PROJECT_ROOT   |   PDK root: $SC_LIB_ROOT   |   Platform: $::tcl_platform(os)"
puts $sf [string repeat "-" 110]
close $sf

set failed 0
set skipped 0
set skip_missing [expr {[lsearch -exact {0 no false} [env_or_default SKIP_MISSING 0]] < 0}]
foreach item $stages {
    say "==================== STAGE: $item ===================="
    set code [catch {
        switch -- $item {
            sim       { run_basic_simulation }
            bonus     { run_matlab_bonus }
            bonus_sim { run_bonus_sim_only }
            synth     { run_synthesis }
            sta_pre   { run_pre_layout_sta }
            gls       { run_gate_level_sim }
            pnr       { run_place_and_route }
            sta_post  { run_post_layout_sta }
        }
    } result]
    if {$code != 0} {
        if {$skip_missing && [string match "TOOL_MISSING*" $result]} {
            say "SKIP $item: $result"
            record_status $item SKIPPED $result
            incr skipped
            continue
        }
        say "STOP: stage '$item' failed: $result"
        record_status $item FAILED $result
        set failed 1
        break
    }
}

set sf [open $SUMMARY_FILE a]
puts $sf [string repeat "-" 110]
puts $sf "Finished: [clock format [clock seconds]]   |   Overall status: [expr {$failed ? "FAILED" : "COMPLETED"}][expr {$skipped ? " ($skipped stage(s) SKIPPED - tool not installed)" : ""}]"
close $sf

if {$failed} {
    say "FLOW FAILED. Read Logs/ and Reports/flow_summary.txt for the first failing stage."
    exit 1
}
say "FLOW COMPLETED. See Reports/flow_summary.txt, Logs/ and the stage report folders."
exit 0