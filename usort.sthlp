{smcl}
{* *! version 2.0.0  10dec2026}{...}
{vieweralsosee "[D] sort" "help sort"}{...}
{vieweralsosee "[D] gsort" "help gsort"}{...}
{vieweralsosee "[FN] ustrsortkey()" "help f_ustrsortkey"}{...}
{vieweralsosee "[FN] ustrsortkeyex()" "help f_ustrsortkeyex"}{...}
{vieweralsosee "" "--"}{...}
{viewerjumpto "Syntax" "usort##syntax"}{...}
{viewerjumpto "Options" "usort##options"}{...}
{viewerjumpto "Description" "usort##description"}{...}
{viewerjumpto "Methods" "usort##methods"}{...}
{viewerjumpto "Remarks" "usort##remarks"}{...}
{viewerjumpto "Speed" "usort##speed"}{...}
{viewerjumpto "Examples" "usort##examples"}{...}
{viewerjumpto "Stored results" "usort##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "usort##warnings"}{...}
{viewerjumpto "Limitations" "usort##limitations"}{...}
{viewerjumpto "What's new" "usort##whatsnew"}{...}
{viewerjumpto "References" "usort##references"}{...}

{title:Title}

{phang}
{cmd:usort} {hline 2} Byable, locale-based ascending and descending sort that
supports conditional statements, observation ranges, and user-defined handling
of substrings and missing values


{title:Requirements}

{phang}
Stata 14 or later. No other packages are needed.


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:usort}
[{cmd:+}|{cmd:-}]{varname}
[[{cmd:+}|{cmd:-}]{varname} {it:...}]
{ifin}
[{cmd:,} {it:options}]

{pstd}
{varname} may contain wildcards (e.g. {cmd:-f*}); a variable named twice is
sorted on its first mention only. {cmd:+} (ascending, the default) and
{cmd:-} (descending) must be attached to the name ({cmd:-mpg}, not
{cmd:- mpg}). A {cmd:by} variable in the list is skipped.

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Substrings and missing values}
{synopt:{opt f:irst(words [, pos|rpos|regex])}}put the values that match the
        {it:words} first, in the order of the words{p_end}
{synopt:{opt l:ast(words [, pos|rpos|regex])}}put the values that match the
        {it:words} last, word 1 last{p_end}
{synopt:{opt ignorec}}ignore case when matching the {it:words}{p_end}
{synopt:{opt mf:irst}}put missing values first{p_end}
{synopt:{opt ml:ast}}put missing values last; the default{p_end}
{synopt:{opt ignorem}}treat missing values as ordinary values{p_end}

{syntab:Locale}
{synopt:{opth loc:ale(string)}}locale for sorting strings; default is
        {cmd:c(locale_functions)}{p_end}
{synopt:{opt st(#)}}strength: -1 (default), 1, 2, 3, 4, or 5{p_end}
{synopt:{opt case(#)}}case ordering: -1 (default), 0, 1, or 2{p_end}
{synopt:{opt cslv(#)}}case level: -1 (default), 0, or 1{p_end}
{synopt:{opt norm(#)}}normalization: -1 (default), 0, or 1{p_end}
{synopt:{opt num(#)}}numeric ordering of digits: -1 (default), 0, or 1{p_end}
{synopt:{opt alt(#)}}alternate handling of blanks and punctuation: -1
        (default), 0, or 1{p_end}
{synopt:{opt fr(#)}}French (backward) secondary ordering: -1 (default), 0,
        or 1{p_end}

{syntab:Miscellaneous}
{synopt:{opth format(%fmt)}}format in which numbers are compared with the
        {it:words}; default is {cmd:%21.0g}{p_end}
{synopt:{opt codepoint(#)}}accepted for compatibility with version 1; has no
        effect{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
{cmd:by} is allowed, but not with {cmd:in}; see {help by}.{p_end}
{p 4 6 2}
Weights are not allowed.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:usort} puts the observations in ascending or descending order of one or
more variables. It extends {helpb sort} and {helpb gsort} in four ways:

{phang2}{c -} strings are sorted by the collation rules of a locale
({help f_ustrsortkey:ustrsortkey()} or
{help f_ustrsortkeyex:ustrsortkeyex()}), so that, for example, Czech
{bf:ch} comes after {bf:h} and Swedish {bf:Å} after {bf:Z};{p_end}
{phang2}{c -} values that equal, contain or match given words can be put first
({opt first()}) or last ({opt last()}), in the order of the words;{p_end}
{phang2}{c -} missing values can be put first ({opt mfirst}) or last
({opt mlast}), for strings and numbers alike;{p_end}
{phang2}{c -} with [{it:if}] or [{it:in}], only the selected observations are
put in order, among the places they occupy, and the other observations do not
move.{p_end}

{pstd}
Numbers are sorted as numbers, and the sort is stable: observations with equal
values keep their order.


{marker options}{...}
{title:Options}

{dlgtab:Substrings and missing values}

{phang}
{opt first(words [, pos|rpos|regex])} puts the values that match the
{it:words} first: the values that match word 1, then those that match word 2,
and so on, followed by all other values. Words are separated by blanks; enclose
a word with blanks in double quotes. An empty word ({cmd:""}) matches nothing.
A value matches a word if it equals the
word (the default), if it contains the word ({it:pos}: 
{help f_ustrpos:ustrpos()} > 0; {it:rpos}: {help f_ustrrpos:ustrrpos()} > 0),
or if it matches the word as a regular expression ({it:regex}:
{help f_ustrregexm:ustrregexm()}). A value that matches several words takes the
first of them. Values that match the same word are sorted among themselves as
usual.

{phang}
{opt last(words [, pos|rpos|regex])} puts the values that match the
{it:words} last: word 1 last, word 2 second to last, and so on. Matching works
as in {opt first()}, which takes precedence if a value matches words of both.
Missing values come after the values that match {opt last()} unless
{opt mfirst} or {opt ignorem} is specified.

{phang}
{opt ignorec} ignores case when matching the {it:words} of {opt first()} and
{opt last()}. It does not change the order of the other values.

{phang}
{opt mfirst} puts missing values first, in Stata's order {bf:.}, {bf:.a}, ...,
{bf:.z}, and the empty string first among strings.

{phang}
{opt mlast}, the default, puts missing values last, in the same order.
{opt mfirst} and {opt mlast} may not be combined.

{phang}
{opt ignorem} treats missing values as ordinary values: they are not matched
by the {it:words}, and they keep Stata's own place (the empty string before
all other strings, missing numbers after all other numbers). {opt mfirst} and
{opt mlast} then have no effect.

{dlgtab:Locale}

{phang}
{opth locale(string)} specifies the locale whose rules order strings, e.g.
{cmd:en_US}, {cmd:cs_CZ} or {cmd:sv_SE}; see {stata unicode locale list}. The
default is {cmd:c(locale_functions)}.

{phang}
{opt st(#)}, {opt case(#)}, {opt cslv(#)}, {opt norm(#)}, {opt num(#)},
{opt alt(#)}, and {opt fr(#)} are the arguments {it:st}, {it:case}, {it:cslv},
{it:norm}, {it:num}, {it:alt}, and {it:fr} of
{help f_ustrsortkeyex:ustrsortkeyex()}. With all of them at -1, the default,
{help f_ustrsortkey:ustrsortkey()} is used. A value outside the listed ones
gives an error. For example, {cmd:num(1)} sorts {bf:a2} before {bf:a10}, and
{cmd:st(1)} ignores accents and case.

{dlgtab:Miscellaneous}

{phang}
{opth format(%fmt)} specifies the format in which numbers are written when they
are compared with the {it:words} of {opt first()} and {opt last()}; the default
is {cmd:%21.0g}. Numbers are always sorted as numbers.

{phang}
{opt codepoint(#)} is accepted for compatibility with version 1 and has no
effect.


{marker methods}{...}
{title:Methods}

{pstd}
Each sort variable becomes up to three temporary keys:

{phang2}{c -} a {it:class}: 0 for missing values with {opt mfirst}, 2 for
values that match {opt first()}, 4 for other values, 6 for values that match
{opt last()}, and 8 for missing values with {opt mlast} (3 and 5 for missing
strings and numbers with {opt ignorem});{p_end}
{phang2}{c -} the {it:rank} of the matched word (only with {opt first()} or
{opt last()});{p_end}
{phang2}{c -} the {it:value}: for a number, the number itself; for a string,
its locale sort key ({help f_ustrsortkey:ustrsortkey()} or
{help f_ustrsortkeyex:ustrsortkeyex()}).{p_end}

{pstd}
For a descending variable, the class and the rank are negated, a number is
replaced by its negative (missing values by -0 for {bf:.}, -1 for {bf:.a}, ...,
-26 for {bf:.z}), and a string by the negative of its rank among the sort keys.
The data are then put in order by one call of
{cmd:sort} {it:byvars keys id}, where {it:id} is the original observation
number, which makes the sort stable. No copy of the data is made
({helpb preserve} is not used), and {cmd:by} groups are sorted in the same
call. Ascending numeric variables without options are sorted by
{cmd:sort} {it:byvars varlist}{cmd:, stable} directly.

{pstd}
With [{it:if}] or [{it:in}], the keys are built for the selected observations
only; these are sorted after the other ones, and {help mata:Mata} moves them
back to the places they occupied, in the new order.

{pstd}
After a successful call on all observations, the data are marked as sorted by
the {cmd:by} variables and, if all sort variables are ascending without
{opt first()} or {opt last()} and the result agrees with Stata's own order,
by the sort variables as well; see {helpb describe}.


{marker remarks}{...}
{title:Remarks}

{pstd}
Remarks are presented under the following headings:

{phang2}{help usort##order:Order of missing values and descending variables}
{p_end}
{phang2}{help usort##words:Words of first() and last()}{p_end}
{phang2}{help usort##subset:Selected observations}{p_end}
{phang2}{help usort##flag:Sorted flag}{p_end}

{marker order}{...}
{pstd}
{bf:Order of missing values and descending variables.} A descending variable
({cmd:-}{it:varname}) reverses its whole order, including missing values and
the {it:words} of {opt first()} and {opt last()}. With the default
{opt mlast}, {cmd:usort -x} therefore puts missing values first ({bf:.z}, ...,
{bf:.a}, {bf:.}), as {cmd:gsort -x, mfirst} does, and {cmd:usort -x, mfirst}
puts them last.

{marker words}{...}
{pstd}
{bf:Words of first() and last().} Words are compared with the value as text:
strings as they are, numbers in {opt format()}, and missing values as {bf:.},
{bf:.a}, ..., {bf:.z} (the empty string as {bf:.}), so that
{cmd:first(. .a)} puts these first. For a variable with a value label, the
words are also compared with the label text, e.g. {cmd:first(Foreign)}. A word
that is a number also matches that number exactly. In regular expressions, use
e.g. {bf:^[.]$} or {bf:^[.]a$} for missing values. An invalid regular
expression gives an error.

{marker subset}{...}
{pstd}
{bf:Selected observations.} With [{it:if}] or [{it:in}], the selected
observations are put in order among the places they occupy; the other
observations do not move. With {cmd:by}, the observations are first put in
order of the {cmd:by} variables, and the selected observations are then sorted
within the groups. {cmd:by} may not be combined with {cmd:in}.

{marker flag}{...}
{pstd}
{bf:Sorted flag.} Descending variables, {opt first()}, {opt last()}, and
[{it:if}] or [{it:in}] give an order that Stata's {helpb sort} does not
know, so the data are then marked as sorted by the {cmd:by} variables only, or
not at all. With more than 40 sort variables, the data are marked as sorted
by them only if they are all numeric.

{marker ports}{...}
{pstd}
{bf:Other languages.} The same command, with the same rules and examples, is
available for Python ({browse "https://github.com/econcz/pyusort":pyusort}),
R ({browse "https://github.com/econcz/rusort":rusort}), Julia
({browse "https://github.com/econcz/USort.jl":USort.jl}), and MATLAB and GNU
Octave ({browse "https://github.com/econcz/musort":musort}).


{marker speed}{...}
{title:Speed}

{pstd}
The table gives the best of three times in seconds for 1,000,000
observations, measured with {helpb timer} in Stata/MP 19 on 4 cores (Apple
Silicon, macOS). The data consist of a double {cmd:x} (normal, 1% missing),
an integer {cmd:g} with 100 values, and a {cmd:str8} {cmd:s}; each command
starts from the same random order. Version 1.2.0 is the previous version of
{cmd:usort}, whose results for negative and large numbers are wrong (see
{help usort##whatsnew:What's new}).

        Task                           sort    gsort    usort    usort
                                                        1.2.0    2.0.0
        {hline 62}
        x ascending                   0.180    0.127    7.003    0.186
          with sort, stable           0.144
        x descending                      .    0.379    6.992    0.275
          with gsort, mfirst                   0.219
        s ascending                   0.168    0.143    5.354    0.517
        s descending                      .    0.306    5.357    0.656
        g ascending, x descending         .    0.442   12.458    0.317
          with by g:                      .        .   11.386    0.338
        x if g < 50                       .        .    6.489    0.528
        s with first(a, pos)              .        .    1.897    0.720
        {hline 62}
        {it:.: not available.  sort g x (both ascending) takes 0.154 s.}

{pstd}
For 100,000 observations, {cmd:usort} 2.0.0 takes 0.009 to 0.059 seconds
(version 1.2.0: 0.146 to 1.252 seconds). It is as fast as {helpb sort} for
ascending numbers, faster than {helpb gsort} for descending numbers and
several keys, and about three times slower than {helpb sort} for strings,
which it orders by locale rules ({helpb sort} and {helpb gsort} compare
bytes). {cmd:fsort}
({browse "https://ideas.repec.org/c/boc/bocode/s458213.html":ftools}) and
{cmd:hashsort} (gtools) were not available on the test machine. The do-file
{cmd:bench2.do} in the {cmd:tests} folder reproduces the table.


{marker examples}{...}
{title:Examples}

{pstd}
The examples use the automobile data shipped with Stata.

        * Example 1: missing values first
        {cmd:. sysuse auto, clear}
        {cmd:. usort rep78, mfirst}
        {cmd:. list make rep78 in 1/6, noobs clean}
        * the five cars without rep78 come first, then Olds Starfire (1)

        * Example 2: descending order of two variables
        {cmd:. usort -mpg -price}
        {cmd:. list make mpg price in 1/4, noobs clean}
        * VW Diesel (41), then Datsun 210 and Subaru (35, by price)

        * Example 3: sort domestic cars only; foreign cars do not move
        {cmd:. sysuse auto, clear}
        {cmd:. generate o = _n}
        {cmd:. usort -mpg -price if ! foreign}
        {cmd:. assert o == _n if foreign}

        * Example 4: in Czech order within groups, VW models first
        {cmd:. sysuse auto, clear}
        {cmd:. sort foreign}
        {cmd:. by foreign: usort make, first(VW, pos) locale(cs_CZ)}
        {cmd:. list make foreign in 52/57, noobs clean}
        * the four VW models open the group of foreign cars
        {cmd:. describe, short}
        * sorted by: foreign

        * Example 5: words of first() and last(), missing values last
        {cmd:. usort rep78, first(3) last(1)}
        {cmd:. list rep78 in 68/74, noobs clean}
        * 3 first, then 2, 4 and 5, then 1, then the missing values

        * Example 6: words matched against value labels
        {cmd:. usort foreign, first(Foreign)}
        {cmd:. list make foreign in 1/2, noobs clean}

        * Example 7: regular expressions, ignoring case
        {cmd:. usort make, first(^(linc|merc), regex) ignorec}
        {cmd:. list make in 1/8, noobs clean}
        * the three Lincolns, then the five Mercuries

        * Example 8: an observation range
        {cmd:. sysuse auto, clear}
        {cmd:. usort price in 1/10}
        {cmd:. list make price in 1/11, noobs clean}
        * observations 1 to 10 are ordered by price; 11 on do not move

        * Example 9: the order of a locale
        {cmd:. clear}
        {cmd:. input str12 name}
        {cmd:  "Chata"}
        {cmd:  "Hrad"}
        {cmd:  "Cesta"}
        {cmd:  "Ångström"}
        {cmd:  "Zebra"}
        {cmd:  "čaj"}
        {cmd:  end}
        {cmd:. usort name, locale(en_US)}
        * Ångström čaj Cesta Chata Hrad Zebra
        {cmd:. usort name, locale(cs_CZ)}
        * Ångström Cesta čaj Hrad Chata Zebra
        {cmd:. usort name, locale(sv_SE)}
        * čaj Cesta Chata Hrad Zebra Ångström

        * Example 10: missing values and descending order
        {cmd:. clear}
        {cmd:. input x}
        {cmd:  3}
        {cmd:  .}
        {cmd:  .a}
        {cmd:  -1}
        {cmd:  .b}
        {cmd:  2}
        {cmd:  end}
        {cmd:. usort x}
        * -1 2 3 . .a .b
        {cmd:. usort x, mfirst}
        * . .a .b -1 2 3
        {cmd:. usort -x}
        * .b .a . 3 2 -1


{marker results}{...}
{title:Stored results}

{pstd}
{cmd:usort} stores no results; the contents of {cmd:r()} are not preserved.
It changes the order of the observations and the sorted flag of the data
(see {help usort##flag:Sorted flag}).


{marker warnings}{...}
{title:Warnings and troubleshooting}

{pstd}
After any error, the data, their order, and the sorted flag are as before the
call.

{phang2}{c -} {it:options mfirst and mlast may not be combined} (r(184)):
specify one of them;{p_end}
{phang2}{c -} {it:may not combine by and in} (r(190)): use [{it:if}] with
{cmd:by}, or {cmd:in} without it;{p_end}
{phang2}{c -} {it:invalid syntax} (r(100)): attach {cmd:+} or {cmd:-} to the
variable name ({cmd:-mpg}, not {cmd:- mpg});{p_end}
{phang2}{c -} {it:option st() must be one of -1 1 2 3 4 5} and the like
(r(198)): use one of the listed values in {opt st()}, ..., {opt fr()};{p_end}
{phang2}{c -} {it:first(): invalid regular expression} (r(198)): correct the
word, or omit {it:regex} to compare it as text;{p_end}
{phang2}{c -} {it:no room to add more variables} (r(900)): {cmd:usort} needs
up to three temporary variables per sort variable; drop variables or increase
{helpb maxvar};{p_end}
{phang2}{c -} {it:option ... not allowed} (r(198)): unknown options are not
accepted (version 1 ignored them).{p_end}


{marker limitations}{...}
{title:Limitations}

{phang}{c -} {bf:Names.} Variables named like Stata's temporary variables
({bf:__} followed by six digits or capital letters) may clash with the
temporary keys; Stata reserves such names.{p_end}
{phang}{c -} {bf:Sorted flag.} With more than 40 sort variables, one of which
is a string, the data are not marked as sorted by the sort variables.{p_end}
{phang}{c -} {bf:Strings.} {bf:strL} values are sorted by their locale sort
key, which may not tell apart binary values that differ after the first
nonprintable character.{p_end}
{phang}{c -} {bf:Locales.} An unknown locale is accepted by ICU and falls back
to the root order; check the order with a few values first.{p_end}


{marker whatsnew}{...}
{title:What's new in version 2.0.0}

{pstd}
Version 2.0.0 is a redesign of version 1.2.0 (20 November 2025):

{p 8 10 2}
- one stable {cmd:sort} on temporary keys replaces sorting text in
{help mata:Mata}; there is no {helpb preserve} and, with {cmd:by}, no
temporary file per group, so that {cmd:usort} is 10 to 40 times faster (2.6
times with {opt first()}) and close to {helpb sort} and {helpb gsort};{p_end}
{p 8 10 2}
- numbers are sorted as numbers: negative values (-5 before -0.5) and large
values (9e19 before 1e20) are in the right order;{p_end}
{p 8 10 2}
- the sort is stable: observations with equal values keep their order;{p_end}
{p 8 10 2}
- {opt mfirst} puts {bf:.} before {bf:.a}, ..., {bf:.z}, as Stata does, and
missing values are last by default also with {opt first()} and
{opt last()};{p_end}
{p 8 10 2}
- {it:words} may contain apostrophes and backslashes (e.g.
{cmd:first(O'Brien)}), and a descending variable is reversed also within
a word that matches numbers and missing values, e.g. {cmd:first(., pos)}, and
an empty word matches nothing in every mode;{p_end}
{p 8 10 2}
- the {it:words} are also compared with value labels, and numbers in
{opt format()} (default {cmd:%21.0g});{p_end}
{p 8 10 2}
- the data are marked as sorted by the sort variables only if that is true
(not for descending variables), and a {cmd:by} variable in the sort list is
skipped;{p_end}
{p 8 10 2}
- unknown options, {opt mfirst} with {opt mlast}, {cmd:by} with {cmd:in},
invalid values of {opt st()}, ..., {opt fr()}, and invalid regular expressions
give an error; after an error, the data and their order are unchanged;{p_end}
{p 8 10 2}
- {opt codepoint()} has no effect.{p_end}


{title:Acknowledgements}

{pstd}
A special thanks to Leonardo Guizzetti for requesting and testing the first
version of this program.


{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 2.0.0 was prepared with the assistance of Claude (Anthropic), an AI
assistant.

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
    Bolotov, I. (2024). USORT: Stata module to perform locale-based ascending
    and descending sort that supports conditional statements, observation
    ranges, and user-defined handling of substrings and missing values.
    Available from {browse "https://ideas.repec.org/c/boc/bocode/s459385.html"}.
{p_end}


{marker references}{...}
{title:References}

{phang}
Unicode Consortium. 2024. Unicode Collation Algorithm. Unicode Technical
Standard #10. {browse "https://www.unicode.org/reports/tr10/"}.
{p_end}
