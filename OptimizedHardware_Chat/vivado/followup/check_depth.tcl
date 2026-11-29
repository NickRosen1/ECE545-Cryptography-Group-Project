# Compare structural primitive levels on all FF-to-FF paths, including CE and SR.
# Port and constant origins do not contribute. Count a carry primitive as one
# level, conservatively treating its inputs as dependencies of its outputs.
proc reg_depth {cell} {
    global depth
    if {[info exists depth($cell)]} {return $depth($cell)}
    set kind [get_property REF_NAME $cell]
    if {[string match FD* $kind]} {return 0}
    if {$kind in {VCC GND}} {return -1}
    if {![regexp {^(LUT[1-6](_2)?|MUXF[78]|CARRY4|INV)$} $kind]} {
        error "Unexpected primitive $cell ($kind)"
    }
    set best -1
    foreach src [input_drivers $cell] {
        set d [reg_depth $src]
        if {$d >= 0} {set best [expr {max($best, 1+$d)}]}
    }
    set depth($cell) $best
    return $best
}

proc input_drivers {cell} {
    set inputs [get_pins -quiet -of_objects $cell -filter {DIRECTION == IN && REF_PIN_NAME != C}]
    set nets [get_nets -quiet -of_objects $inputs]
    set drivers [get_pins -quiet -leaf -of_objects $nets -filter {DIRECTION == OUT}]
    return [get_cells -quiet -of_objects $drivers]
}

foreach dir $argv {
    open_checkpoint [file join $dir routed.dcp]
    unset -nocomplain depth
    set best -1
    set endpoint ""
    set regs [get_cells -hier -filter {IS_PRIMITIVE && REF_NAME =~ FD*}]
    foreach reg $regs {
        foreach src [input_drivers $reg] {
            set d [reg_depth $src]
            if {$d > $best} {set best $d; set endpoint $reg}
        }
    }
    set f [open [file join $dir structural_depth.txt] w]
    puts $f "FFs checked: [llength $regs]; maximum structural register-to-register primitive levels: $best; example endpoint: $endpoint"
    close $f
    close_design
}
