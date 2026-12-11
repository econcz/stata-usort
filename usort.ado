*! version 2.0.0  10dec2026  I I Bolotov
program define usort, byable(onecall)
	version 14.0
	/*
		Sorts the data in ascending or descending order by the collation rules
		of a locale. It accepts the gsort-like syntax with + and -, by, [if]
		and [in], words or substrings to be placed first or last, and the
		placement of the system missing value (.) and the extended missing
		values (.a, ..., .z). Each sort variable becomes one to three numeric
		or sort-key variables (class, word rank, value), and one stable Stata
		sort puts the data in order, so that ties keep their original order.

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 10 December 2026
	*/
	// syntax
	syntax anything [if] [in] [,											///
		First(string asis) Last(string asis) ignorec MFirst MLast ignorem	///
		LOCale(string) st(integer -1) case(integer -1) cslv(integer -1)		///
		norm(integer -1) num(integer -1) alt(integer -1) fr(integer -1)		///
		format(string) codepoint(integer 129769)							///
	]
	if ! _N                                                           exit 0
	if _by() & "`in'" != ""                                        error 190
	if "`mfirst'" != "" & "`mlast'" != ""                        {
		di as err "options mfirst and mlast may not be combined"
		exit 184
	}
	if ustrregexm(`"`anything'"', "[+-]\s+|[+-]$")                 error 100
	loc format      =   cond("`format'"  != "",   "`format'",  "%21.0g")
	conf form      `format'
	loc locale      =   cond("`locale'"  != "",   "`locale'",				///
													 c(locale_functions))
	foreach o in st case cslv norm num alt fr {  // values of ustrsortkeyex()
		loc a = cond("`o'" == "st", "-1 1 2 3 4 5",						///
			cond("`o'" == "case", "-1 0 1 2", "-1 0 1"))
		if ! `: list `o' in a'                                         {
			di as err "option `o'() must be one of `a'"
			exit 198
		}
	}
	loc x "`st', `case', `cslv', `norm', `num', `alt', `fr'"
	if "`x'" == "-1, -1, -1, -1, -1, -1, -1"							///
		  loc skey `"ustrsortkey(@, "`locale'")"'
	else  loc skey `"ustrsortkeyex(@, "`locale'", `x')"'
	// sort variables (wildcards expanded, duplicates and by-variables skipped)
	// and their signs
	foreach s of loc anything {
		loc d  = cond(substr("`s'", 1, 1) == "-", -1, 1)
		unab u : `=ustrregexrf("`s'", "^[+-]", "")'
		foreach v of loc u {
			if ! `: list v in vars' & ! `: list v in _byvars' {
				loc vars  `vars'  `v'
				loc signs `signs' `d'
			}
		}
	}
	loc nv : word count `vars'
	if ! `nv'                                                      {
		if "`_byvars'" != "" sort `_byvars', stable    // only by-variables
		exit 0
	}
	if c(maxvar) - c(k) < 3 * `nv' + 7                             error 900
	// first() and last(): words and the way they are matched
	foreach o in first last {
		loc m_`o' "=="
		if ustrregexm(`"``o''"', ",\s*(ustr)?(regexm?|r?pos)\s*$", 1) {
			loc m_`o' = ustrlower(ustrregexs(2))
			loc m_`o' = cond("`m_`o''" == "regexm", "regex", "`m_`o''")
			loc `o'   = ustrregexrf(`"``o''"', ",[^,]*$", "")
		}
		loc n_`o' : word count ``o''
		if "`m_`o''" != "regex"                                     continue
		foreach w of loc `o' {                         // invalid expressions
			if ustrregexm("", `"`w'"') < 0                               {
				di as err `"`o'(): invalid regular expression `w'"'
				exit 198
			}
		}
	}
	loc words = `n_first' + `n_last'
	// sort the data: errors restore the original order and data-sorted flag
	loc sorted : sortedby
	tempvar id
	qui g double `id' = _n
	cap noi _usort "`vars'" "`signs'" "`_byvars'" `"`if'"' `"`in'"'		///
		"`id'" `"`skey'"' "`format'" "`mfirst'" "`ignorem'" "`ignorec'"	///
		`"`first'"' `"`last'"' "`m_first'" "`m_last'" `words'
	if _rc {
		loc rc = _rc
		sort `id'
		if "`sorted'" != "" sort `sorted', stable
		exit `rc'
	}
end

program define _usort
	args vars signs byvars if in id skey format mfirst ignorem ignorec		///
		 first last m_first m_last words
	// the rows: all ([if] and [in] are evaluated before any sorting)
	tempvar sel ns tg
	qui g byte `sel' = 1 `if' `in'
	qui count if `sel' == 1
	if ! r(N)                                                         exit 0
	loc all = r(N) == _N
	// fast path: numeric variables in ascending order and Stata's own order
	loc fast = `all' & ! `words' & ("`mfirst'" == "" | "`ignorem'" != "")
	foreach v of loc vars {
		gettoken d signs : signs
		loc dirs `dirs' `d'
		cap conf str var `v', exact
		if ! _rc | `d' < 0                                      loc fast 0
	}
	if `fast' {
		drop `sel'
		sort `byvars' `vars', stable
		exit 0
	}
	// the keys of each variable: class, word rank and value
	loc i = 0
	foreach v of loc vars {
		loc d : word `++i' of `dirs'
		cap conf str var `v', exact
		loc str = ! _rc
		if `str' loc miss `"`v' == """'
		else     loc miss "`v' >= ."
		loc im ""
		if "`ignorem'" != "" loc im `"& ! (`miss')"'
		tempvar c r k t l
		/* class: 0 missing (mfirst), 2 first(), 3 missing string (ignorem),
		   4 other values, 5 missing number (ignorem), 6 last(), 8 missing  */
		loc m = cond("`ignorem'" != "", cond(`str', 3, 5),					///
				cond("`mfirst'" != "", 0, 8))
		qui g byte `c' = cond(`miss', `m', 4) if `sel'
		loc K `c'
		loc T `T' `c'
		if `words' {
			/* the text of a value: missing values are ., .a, ..., .z     */
			if `str' {
				qui g strL `t' = cond(`v' == "", ".", `v') if `sel'
				loc l ""
			}
			else {
				qui g strL `t' = cond(`v' < ., strtrim(string(`v',		///
					"`format'")), string(`v'))                    if `sel'
				if "`: val lab `v''" != "" qui decode `v', gen(`l')
				else loc l ""
			}
			qui g double `r' = .
			foreach o in first last {
				loc n : word count ``o''
				forv j = 1/`n' {
					loc w : word `j' of ``o''
					_usort_if `v' `t' "`l'" `"`w'"' "`m_`o''"			///
						"`ignorec'" "`str'"
					loc x = cond("`o'" == "first", `j', `n' - `j' + 1)
					qui replace `r' = `x' if `sel' & `r' >= . &			///
						`r(cond)' `im'
				}
				loc z = cond("`o'" == "first", 2, 6)
				qui replace `c' = `z' if `r' < . & ! inlist(`c', 2, 6)
			}
			drop `t'
			if "`l'" != "" drop `l'
			loc K `K' `r'
			loc T `T' `r'
		}
		/* value: the variable, its locale sort key, or a descending rank   */
		if ! `str' & `d' > 0 loc K `K' `v'
		else if ! `str'      {
			qui g double `k' = -`v' / 2 if `sel'	  // exact; missing below
			qui replace  `k' = -c(maxdouble) + 27e306 if `sel' & `v' == .
			qui replace `k' = -c(maxdouble) + 1e306*(27 - (strpos(c(alpha), ///
				substr(string(`v'), 2, 1)) + 1) / 2) if `sel' & `v' > .
			loc K `K' `k'
			loc T `T' `k'
		}
		else                 {
			loc x : subinstr local skey "@" "`v'"
			qui g `k' = `x' if `sel'
			if `d' < 0 {
				tempvar q
				sort `k'
				qui g double `q' = -sum(_n == 1 | `k' != `k'[_n - 1])
				drop `k'
				loc k `q'
			}
			loc K `K' `k'
			loc T `T' `k'
		}
		if `d' < 0 {                                   // descending: negate
			qui replace `c' = -`c'
			if `words' qui replace `r' = -`r'
		}
		loc keys `keys' `K'
	}
	// sort: all rows, or the selected rows in their own places
	if `all' {
		sort `byvars' `keys' `id'
		drop `T'
		/* the data-sorted flag on the sort variables: if Stata's own order
		   of the variables (and the by-variables) agrees with the result   */
		if strpos(" `dirs' ", "-1") | `words'                        exit 0
		loc e ""
		loc V `byvars' `vars'
		loc n : word count `V'
		if `n' > 40                                                   exit 0
		forv j = `n'(-1)1 {
			loc v : word `j' of `V'
			if "`e'" == "" loc e "(`v' < `v'[_n-1])"
			else loc e "(`v' < `v'[_n-1] | (`v' == `v'[_n-1] & `e'))"
		}
		cap count if _n > 1 & `e'
		if ! _rc & ! r(N) sort `byvars' `vars', stable
		exit 0
	}
	qui g byte `ns' = `sel' != 1
	sort `ns' `byvars' `keys' `id'
	qui count if ! `ns'
	loc n = r(N)
	qui g double `tg' = `id'
	mata: st_store((1::`n'), "`tg'", sort(st_data((1::`n'), "`id'"), 1))
	sort `tg'
	drop `T' `ns' `sel' `tg'
	if "`byvars'" != "" sort `byvars', stable
end

program define _usort_if, rclass
	args v t l w m ignorec str
	/* the condition under which variable `v' (text `t', value-label text
	   `l') matches the word `w' in mode `m' (==, pos, rpos, regex)       */
	if `"`w'"' == "" {                // an empty word matches nothing
		return loc cond "(0)"
		exit
	}
	loc s ""
	foreach x in t l {
		if "``x''" == "" continue
		loc y "``x''"
		if "`ignorec'" != "" & "`m'" != "regex" loc y "ustrlower(``x'')"
		loc u `"`w'"'
		if "`ignorec'" != "" & "`m'" != "regex" loc u = ustrlower(`"`w'"')
		if "`ignorec'" != "" & "`m'" == "regex" loc u `"(?i)`w'"'
		if      "`m'" == "=="    loc e `"`e'`s'`y' == `"`u'"'"'
		else if "`m'" == "pos"   loc e `"`e'`s'ustrpos(`y', `"`u'"') > 0"'
		else if "`m'" == "rpos"  loc e `"`e'`s'ustrrpos(`y', `"`u'"') > 0"'
		else                     loc e `"`e'`s'ustrregexm(`y', `"`u'"')"'
		loc s " | "
	}
	/* a number given as a word also matches the value exactly            */
	loc x = real(`"`w'"')
	if "`: type `v''" == "float" loc x "float(`x')"
	if ! `str' & "`m'" == "==" & real(`"`w'"') < .                         ///
		loc e `"`e'`s'`v' == `x'"'
	return loc cond `"(`e')"'
end
