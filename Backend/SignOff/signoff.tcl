# Run from: /home/ahesham/AsicProject/signoff
# Usage:    tclsh signoff.tcl

# --- 1. Your project paths & names ---
set top      transceiver_top
set pnr_out  ../pnr/output
set in_gds   $pnr_out/${top}.gds
set in_v     $pnr_out/${top}_icc.v

set lib_gds  /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Back_End/gds/NangateOpenCellLibrary.gds
set lib_spi  /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Back_End/spice/NangateOpenCellLibrary.spi
set drc_src  /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/tech/runset/calibre/calibreDRC.rul
set lvs_src  /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/tech/runset/calibre/calibreLVS.rul

proc slurp {f} {
    set h [open $f r]; fconfigure $h -translation binary
    set d [read $h]; close $h; return $d
}
proc spit {f d} {
    set h [open $f w]; fconfigure $h -translation binary
    puts -nonewline $h $d; close $h
}
proc run_cmd {cmd log} {
    puts "-> Running: $cmd  (log: $log)"
    if {[catch {eval exec $cmd >& $log} msg]} {
        puts "   NOTE: Check $log ($msg)"
    }
}

# Split a GDS file into its header and one block per cell
proc gds_split {data hdrVar cellVar orderVar} {
    upvar $hdrVar hdr $cellVar cell $orderVar order
    set order {}; set hdr ""; set i 0; set start -1; set n [string length $data]
    while {$i + 4 <= $n} {
        binary scan $data "@${i}SS" len type
        set len [expr {$len & 0xffff}]
        if {$len < 4} break
        set rec [expr {($type >> 8) & 0xff}]
        if {$rec == 5} {
            if {$hdr eq ""} {set hdr [string range $data 0 [expr {$i-1}]]}
            set start $i
        } elseif {$rec == 6} {
            set name [string trimright [string range $data [expr {$i+4}] [expr {$i+$len-1}]] "\0"]
        } elseif {$rec == 7} {
            set cell($name) [string range $data $start [expr {$i+$len-1}]]
            lappend order $name
        }
        incr i $len
    }
}

# Position and direction of the first placed copy of a cell
proc find_place {blk want} {
    set i 0; set n [string length $blk]; set name ""
    while {$i + 4 <= $n} {
        binary scan $blk "@${i}SS" len type
        set len [expr {$len & 0xffff}]; set rec [expr {($type >> 8) & 0xff}]
        set p [expr {$i+4}]
        switch $rec {
            10 {set mir 0; set rot 0; set name ""}
            18 {set name [string trimright [string range $blk $p [expr {$i+$len-1}]] "\0"]}
            26 {binary scan $blk "@${p}S" s; set mir [expr {($s & 0x8000) != 0}]}
            28 {binary scan $blk "@${p}H4" a; set rot [expr {$a eq "42b4"}]}
            16 {if {$name eq $want} {binary scan $blk "@${p}II" x y; return [list $x $y [expr {$mir ^ $rot}]]}}
        }
        incr i $len
    }
    error "cell $want is not placed in the design"
}

proc gds_text {layer x y s} {
    if {[string length $s] % 2} {append s "\0"}
    set r [binary format SS 4 0x0C00]
    append r [binary format SSS 6 0x0D02 $layer] [binary format SSS 6 0x1602 0]
    append r [binary format SSII 12 0x1003 $x $y]
    append r [binary format SS [expr {[string length $s]+4}] 0x1906] $s [binary format SS 4 0x1100]
    return $r
}

# --- 2. Sanity check ---
foreach f [list $in_gds $in_v $lib_gds $lib_spi $drc_src $lvs_src] {
    if {![file exists $f]} {
        error "Missing file: $f"
    }
}

# --- 3. Merge standard cells and stamp VDD/VSS labels ---
puts "== 1. Merging standard cells into ${top}_merged.gds"
gds_split [slurp $in_gds]  hd dc dorder
gds_split [slurp $lib_gds] hl lc lorder
binary scan [string range $hd [expr {[string length $hd]-16}] end] H32 ud
binary scan [string range $hl [expr {[string length $hl]-16}] end] H32 ul
if {$ud ne $ul} {error "the two GDS files use different units"}

foreach {x y flip} [find_place $dc($top) DFFR_X1] break
set vdd_y [expr {$flip ? $y-14000 : $y+14000}]
set end [expr {[string length $dc($top)]-4}]
set dc($top) "[string range $dc($top) 0 [expr {$end-1}]][gds_text 11 $x $y VSS][gds_text 11 $x $vdd_y VDD][string range $dc($top) $end end]"

set out $hd; set swapped 0
foreach c $dorder {
    if {[info exists lc($c)]} {append out $lc($c); incr swapped} else {append out $dc($c)}
}
append out [binary format SS 4 0x0400]
spit ${top}_merged.gds $out
puts "   $swapped cell types replaced, wrote ${top}_merged.gds"

# --- 4. Patch Verilog netlist and rule files ---
puts "== 2. Preparing ${top}_lvs.v, drc.rul, and lvs.rul"
set v [slurp $in_v]
regsub -all -line {^[ \t]*supply[01][ \t]+V(DD|SS)[ \t]*;} $v "" v
regsub "module\\s+${top}\\s*\\(" $v "module $top (VDD , VSS , " v
regsub "(module\\s+${top}\\s*\\(\[^;\]*;)" $v "\\1\ninput  VDD ;\ninput  VSS ;" v
spit ${top}_lvs.v $v

set drc_rul [string map [list \
    "PATH TO GDS FILE" ${top}_merged.gds \
    "TOP CELL NAME"    $top \
] [slurp $drc_src]]
spit drc.rul $drc_rul

set lvs_rul [string map [list \
    PATH_TO_GDS   ${top}_merged.gds \
    PATH_TO_SPICE ${top}_lvs.spi \
    TOP_CELL_NAME $top \
] [slurp $lvs_src]]
spit lvs.rul "$lvs_rul\nTEXT DEPTH PRIMARY\nLVS POWER NAME VDD\nLVS GROUND NAME VSS\n"

# --- 5. Run v2lvs, Calibre DRC, and Calibre LVS ---
file delete -force drc_summary.report drc.results lvs.rep lvs.rep.ext ${top}_lvs.spi

puts "== 3. Running v2lvs"
run_cmd "v2lvs -v ${top}_lvs.v -lsp $lib_spi -s $lib_spi -o ${top}_lvs.spi" v2lvs.log

puts "== 4. Running Calibre DRC"
run_cmd "calibre -drc drc.rul" drc.log

puts "== 5. Running Calibre LVS"
run_cmd "calibre -lvs lvs.rul" lvs.log

# --- 6. Print short summary ---
puts "\n========== RESULTS =========="
if {[file exists drc_summary.report]} {
    foreach line [split [slurp drc_summary.report] "\n"] {
        if {[regexp -nocase {^ *RULECHECK .*Total Result Count *= *([0-9]+)} $line -> n] && $n > 0} {
            puts "DRC: $line"
        }
        if {[regexp {TOTAL DRC Results Generated} $line]} {
            puts "DRC: $line"
        }
    }
} else {
    puts "DRC did not finish â check drc.log"
}

if {[file exists lvs.rep]} {
    set rep [slurp lvs.rep]
    foreach line [split $rep "\n"] {
        if {[regexp {^[ #]*(CORRECT|INCORRECT|NOT COMPARED) *#?} $line]} {
            puts "LVS: [string trim $line]"
            break
        }
    }
    if {[regexp {INCORRECT} $rep]} {
        puts "--- LVS mismatch preview ---"
        set show 0; set printed 0
        foreach line [split $rep "\n"] {
            if {[regexp {INCORRECT (NETS|INSTANCES)|DISCREPANCY} $line]} {set show 25}
            if {$show > 0 && $printed < 60} {puts "   $line"; incr show -1; incr printed}
        }
    }
} else {
    puts "LVS did not finish â check lvs.log and v2lvs.log"
}

