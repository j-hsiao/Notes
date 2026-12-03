package require Tk

oo::class create circle {
	variable canvas id
	constructor {canv x y {radius 1}} {
		my variable canvas id
		set canvas $canv
		set l [expr {$x-$radius}]
		set t [expr {$y-$radius}]
		set r [expr {$x+$radius}]
		set b [expr {$y+$radius}]
		set id [$canv create oval $l $t $r $b]
		puts "created circle for canvas ${canv}: ${id}"
	}
	destructor {
		my variable canvas id
		if {[string length "$canvas"]} {
			$canvas delete $id
		}
	}

	method <cloned> {other} {
		puts "cloning other $other"
		next $other
		my variable canvas id
		set id [eval $canvas create oval [$canvas coords $id]]
		my check
	}

	method radius {} {
		lassign [$canvas coords $id] l t r b
		return [expr {($r-$l)/2}]
	}

	method check {} {
		my variable canvas id
		puts "canvas is $canvas and id is $id"
	}
	method moveto {x y} {
		my variable canvas id
		set radius [my radius]
		puts "moving to $x $y with radius $radius"
		lassign [$canvas coords $id] l t r b
		puts "original: $l $t $r $b"
		puts "delta: [expr $x-$radius-$l] [expr $y-$t-$radius]"
		$canvas move $id [expr $x-$radius-$l] [expr $y-$t-$radius]
		puts "final coordinates: [$canvas coords $id]"
		puts "bbox [$canvas bbox $id]"
	}
}

canvas .canv -borderwidth 0 -highlightthickness 0

puts "highlight thickness: [.canv cget -highlightthickness]"
puts "border width: [.canv cget -borderwidth]"

grid .canv
set x [circle new .canv 50 50 10]
$x check
after 2000 $x destroy

bind . <Escape> {destroy .}
set y [::oo::copy $x]


$y check
$y moveto 100 100


puts "[$y radius]"
after 4000 $y moveto 50 50

bind . <Button-1> [list $y moveto %x %y]
bind . <B1-Motion> [list $y moveto %x %y]

tkwait window .
