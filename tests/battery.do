* battery.do: usort 2.0.0 tests (prints T|name|ok or T|name|FAIL)
* run from a scratch folder with an empty profile.do; global USORT = folder
* of the usort.ado under test
version 14
clear all
set more off
adopath ++ "$USORT"
discard
qui findfile usort.ado
di "RESOLVED `r(fn)'"
cap program drop chk
program chk
	args name cond
	cap assert `cond'
	di "T|`name'|" cond(_rc, "FAIL", "ok")
end
cap program drop seq
program seq                                         // the values in row order
	args v
	loc s ""
	forv i = 1/`=_N' {
		cap conf str var `v'
		if ! _rc loc s `"`s'|`=`v'[`i']'"'
		else     loc s "`s'|`=string(`v'[`i'])'"
	}
	c_local seq `"`s'"'
end
cap program drop mk
program mk                                   // random data with ties, missings
	args n seed
	clear
	set seed `seed'
	qui set obs `n'
	g long id = _n
	g double x = round(rnormal() * 5, .5)
	replace x = .   if runiform() < .05
	replace x = .a  if runiform() < .03
	replace x = .z  if runiform() < .03
	g int  g = floor(runiform() * 7)
	g float f = runiform() * 1e6 - 5e5
	g str8 s = word("alfa Beta beta čaj Čaj ahoj zebra Ångström", ///
		ceil(runiform() * 8))
	replace s = "" if runiform() < .05
	g long y = floor(runiform() * 4) - 2
end

* 1. numeric, ascending: Stata's order, stable, flag ------------------------
mk 3000 1
usort x
g long o1 = _n
loc fl : sortedby
sort x id
chk num_asc  "o1 == _n"
chk num_flag `""`fl'" == "x""'
mk 3000 2
usort x f y
g long o1 = _n
sort x f y id
chk num3_asc "o1 == _n"
* 2. negatives and large numbers --------------------------------------------
clear
input double x
-5
-10
3
-.5
100
-100.25
2
12345678901234567
12345678901234565
1e20
9e19
-1e20
.
.a
end
g long id = _n
usort x
seq x
chk neg_big `"`"`seq'"' == "|-1.00e+20|-100.25|-10|-5|-.5|2|3|100|1.23e+16|1.23e+16|9.00e+19|1.00e+20|.|.a""'
chk big_ord "x[9] < x[10]"
* 3. descending numeric: the reverse of ascending ---------------------------
mk 3000 3
usort -x
g long o1 = _n
gsort -x id, mfirst
chk num_desc "o1 == _n"
chk desc_noflag `""`: sortedby'" != "x""'
mk 3000 4
usort -f x -y
g long o1 = _n
gsort -f x -y id
chk mixed_num "o1 == _n"
* 4. strings in the locale's order; "" last (first for -s) -----------------
foreach loc in en cs {
	mk 3000 5
	usort s, locale(`loc')
	g long o1 = _n
	g k = ustrsortkey(s, "`loc'")
	g byte m = s == ""
	sort m k id
	chk str_asc_`loc' "o1 == _n"
	mk 3000 5
	usort -s, locale(`loc')
	g long o1 = _n
	g k = ustrsortkey(s, "`loc'")
	g byte m = s == ""
	gsort -m -k id
	chk str_desc_`loc' "o1 == _n"
}
mk 3000 6
usort -s x, locale(cs)
g long o1 = _n
g k = ustrsortkey(s, "cs")
g byte m = s == ""
gsort -m -k x id
chk str_mixed "o1 == _n"
* 5. by ---------------------------------------------------------------------
mk 3000 7
sort g id
by g: usort -x
g long o1 = _n
gsort g -x id, mfirst
chk by_desc "o1 == _n"
chk by_flag `""`: sortedby'" == "g""'
mk 3000 8
sort g id
by g: usort x
chk by_flag2 `""`: sortedby'" == "g x""'
* 6. if and in: the selected rows sorted in their own places -----------------
loc j = 0
foreach c in `"if g == 1"' `"in 100/900"' `"if x > 0 & s != """' {
	loc ++j
	mk 2000 9
	g byte sel = 0
	qui replace sel = 1 `c'
	g long pos = _n
	tempfile a b
	preserve
	qui keep if sel
	sort x id
	g long rk = _n
	keep id rk
	qui save `a'
	restore
	preserve
	qui keep if sel
	g long rk = _n
	keep rk pos
	ren pos target
	qui save `b'
	restore
	qui merge 1:1 id using `a', nogen
	qui merge m:1 rk using `b', nogen
	qui replace target = pos if ! sel
	sort pos
	usort x `c'
	chk sub_`j' "target == _n"
}
mk 2000 10
sort g id
by g: usort -x if y > 0
g long o1 = _n
chk by_if_flag `""`: sortedby'" == "g""'
* 7. first() and last() -----------------------------------------------------
clear
input str10 s
"b"
"VW Golf"
"a"
"Audi"
"VW Polo"
""
"c"
end
usort s, first(VW, pos)
seq s
chk first_pos `"`"`seq'"' == "|VW Golf|VW Polo|a|Audi|b|c|""'
usort s, last(a b)
seq s
chk last_exact `"`"`seq'"' == "|Audi|c|VW Golf|VW Polo|b|a|""'
usort s, first("VW Polo" c) mfirst
seq s
chk first_quoted `"`"`seq'"' == "||VW Polo|c|a|Audi|b|VW Golf""'
usort s, first(^v, regex) ignorec
seq s
chk first_regex_ic `"`"`seq'"' == "|VW Golf|VW Polo|a|Audi|b|c|""'
usort s, first(audi) ignorec
seq s
chk first_ic `"`"`seq'"' == "|Audi|a|b|c|VW Golf|VW Polo|""'
usort -s, first(VW, pos)
seq s
chk desc_first `"`"`seq'"' == "||c|b|Audi|a|VW Polo|VW Golf""'
usort s, first(.)
seq s
chk first_missing_str `"`"`seq'"' == "||a|Audi|b|c|VW Golf|VW Polo""'
clear
input x
3
1
.
2
.b
.a
4
end
label define L 1 "one" 2 "two" 3 "three" 4 "four"
label values x L
usort x, first(3 1)
seq x
chk first_num `"`"`seq'"' == "|3|1|2|4|.|.a|.b""'
usort x, first(two) last(three)
seq x
chk first_label `"`"`seq'"' == "|2|1|4|3|.|.a|.b""'
usort x, mfirst
seq x
chk mfirst `"`"`seq'"' == "|.|.a|.b|1|2|3|4""'
usort -x
seq x
chk desc_default `"`"`seq'"' == "|.b|.a|.|4|3|2|1""'
usort -x, mfirst
seq x
chk desc_mfirst `"`"`seq'"' == "|4|3|2|1|.b|.a|.""'
usort x, first(.a .)
seq x
chk first_mwords `"`"`seq'"' == "|.a|.|1|2|3|4|.b""'
usort x, first(.a .) ignorem
seq x
chk ignorem_words `"`"`seq'"' == "|1|2|3|4|.|.a|.b""'
usort x, mfirst ignorem
seq x
chk ignorem_mfirst `"`"`seq'"' == "|1|2|3|4|.|.a|.b""'
usort x, last(1) ignorem
seq x
chk ignorem_last `"`"`seq'"' == "|2|3|4|.|.a|.b|1""'
* 8. errors leave the data as they were --------------------------------------
sysuse auto, clear
sort price
g long o = _n
foreach c in "usort mpg, mfirst mlast" "usort - mpg" "usort nosuchvar" ///
	"usort mpg, nosuchoption" "by foreign: usort mpg in 1/5" ///
	"usort mpg, locale(cs) st(99)" "usort make, case(7)" {
	cap `c'
	loc rc = _rc
	chk err_`=strtoname("`c'")' "`rc' != 0 & o == _n"
	chk err_flag_`=strtoname("`c'")' `""`: sortedby'" == "price""'
}
cap usort mpg, mfirst mlast
chk err184 "_rc == 184"
sort foreign
cap by foreign: usort mpg in 1/5
chk err190 "_rc == 190"
* 9. the examples of the help file ------------------------------------------
sysuse auto, clear
usort rep78, mfirst
chk ex1 "mi(rep78[1]) & rep78[_N] == 5"
bysort foreign: usort make, first(VW, pos) loc(cs_CZ)
chk ex2 `"strpos(make[53], "VW") == 1 & strpos(make[56], "VW") == 1 & strpos(make[57], "VW") == 0 & "`: sortedby'" == "foreign""'
usort -mpg -price
g long o1 = _n
gsort -mpg -price
chk ex3 "o1 == _n"
sysuse auto, clear
g long o = _n
usort -mpg -price if ! foreign
chk ex4 "o == _n if foreign"
chk ex4b "mpg >= mpg[_n + 1] if ! foreign & _n < 52"
* 10. empty data, one row, all rows selected by if, varlist forms ----------
clear
set obs 0
g x = .
usort x
chk empty "_N == 0"
set obs 1
replace x = 1
usort -x
chk one "x == 1"
mk 500 11
usort x if 1
chk if_all_flag `""`: sortedby'" == "x""'
mk 500 12
usort -f* +x y
g long o1 = _n
gsort -f x y id
chk wildcard "o1 == _n"
* 11. by-variable in the sort list, invalid regular expression -------------
sysuse auto, clear
g long id = _n
sort foreign id
by foreign: usort foreign price
chk byvar_flag `""`: sortedby'" == "foreign price""'
g long o1 = _n
sort foreign price id
chk byvar_order "o1 == _n"
sysuse auto, clear
sort price
g long o = _n
cap usort make, first("([", regex)
chk regex_rc "_rc == 198"
chk regex_data "o == _n"
chk regex_flag `""`: sortedby'" == "price""'
cap usort make, last(VW "a(", regex)
chk regex_rc2 "_rc == 198 & o == _n"
di "T|DONE"
