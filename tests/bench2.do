* bench2.do: timings of usort against Stata's sort, gsort and ftools' fsort
* prints B|label|n|case|seconds (the best of three runs); run from a scratch
* folder with an empty profile.do; global USORT = folder of the usort.ado
* under test, global LABEL = its name in the output, global OTHERS = 1 to
* time sort, gsort and fsort as well
version 14
clear all
set more off
adopath ++ "$USORT"
discard
qui findfile usort.ado
di "RESOLVED `r(fn)'"
di "MACHINE|`c(stata_version)'|`c(processors)'|`c(os)'|`c(machine_type)'"
cap program drop tm
program tm
	args n name cmd
	loc best = .
	forv i = 1/3 {
		sort id
		timer clear 1
		timer on 1
		qui `cmd'
		timer off 1
		qui timer list 1
		loc best = min(`best', r(t1))
	}
	di "B|$LABEL|`n'|`name'|" %9.3f `best'
end
clear
qui set obs 2
g id = _n
cap fsort id                             // fsort may not load
loc fs = ! _rc
foreach n of numlist 10000 100000 1000000 {
	clear
	set seed 1
	qui set obs `n'
	g double x = round(rnormal() * 100, .01)
	qui replace x = . if runiform() < .01
	g int g = floor(runiform() * 100)
	g str8 s = char(97 + floor(runiform() * 26)) + string(floor(runiform() * 1e4))
	g long id = _n
	if "$OTHERS" != "" {
		foreach c in "sort x" "sort x, stable" "gsort x" "gsort -x"			///
			"gsort -x, mfirst" "sort s" "gsort s" "gsort -s" "sort g x"		///
			"gsort g -x" {
			tm `n' `"`c'"' `"`c'"'
		}
		if `fs' {
			foreach c in "fsort x" "fsort s" "fsort g x" {
				tm `n' `"`c'"' `"`c'"'
			}
		}
	}
	foreach c in "usort x" "usort -x" "usort s" "usort -s" "usort g -x"		///
		"usort x if g < 50" "usort s, first(a, pos)" {
		tm `n' `"`c'"' `"`c'"'
	}
	tm `n' "bysort g: usort -x" "bysort g: usort -x"
}
di "B|DONE"
