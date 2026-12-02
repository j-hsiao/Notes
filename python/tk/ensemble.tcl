namespace eval ns {
	namespace eval inner {
		namespace export f1
		namespace ensemble create
	}
}

namespace eval ns {
	namespace eval inner {
		proc f1 {a} {
			puts $a
		}
	}
}

ns::inner f1 hello
