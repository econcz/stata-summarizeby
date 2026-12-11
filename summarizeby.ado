*! version 2.0.0  11dec2026  I I Bolotov
program define summarizeby
	version 8.0
	/*
		Runs statsby with summarize on every (numeric) variable of the data
		or of a varlist and collects the results in one dataset with one row
		per variable (and group of by()), as statsby does for one command.

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 11 December 2026
	*/
	// syntax
	syntax [anything(name=exp_list equalok)] [fw iw pw aw] [if] [in]		///
		[, CLEAR SAving(string) Detail MEANonly Format VARlist(varlist)		///
		BY(varlist) *]
	// check the options before any work
	if "`clear'" != "" & `"`saving'"' != "" {
		di as err "clear and saving() are mutually exclusive options"
		exit 198
	}
	if "`clear'" == "" & `"`saving'"' == "" {
		di as err "specify either clear or saving()"
		exit 198
	}
	if `"`saving'"' != "" {
		/* saving(filename[, replace]): the file is replaced, as before     */
		gettoken sfile : saving, parse(",")
		loc sfile = trim(`"`sfile'"')
	}
	if "`weight'" != "" {
		loc wgt `"[`weight'`exp']"'
	}
	// the variables: varlist() or all, without by() and the weight variable
	if "`varlist'" == "" {
		qui ds
		loc varlist `r(varlist)'
	}
	if "`weight'" != "" {
		/* the weight variable is not summarized                          */
		loc wv = trim(subinstr(`"`exp'"', "=", "", 1))
		loc varlist : list varlist - wv
	}
	if "`by'" != "" {
		loc varlist : list varlist - by
		loc byopt by(`by')
	}
	loc vars
	foreach v of local varlist {
		cap confirm numeric variable `v'
		if ! _rc {
			loc vars `vars' `v'
		}
	}
	if "`vars'" == "" {
		di as err "no numeric variables to summarize"
		exit 102
	}
	tempfile tmpf data
	marksample touse, novarlist
	// accumulate the results of each variable into `tmpf', in their order
	preserve
	qui keep if `touse'
	qui save `data'
	loc first 1
	foreach var of local vars {
		qui use `data', clear
		qui statsby `exp_list', clear `byopt' `options':					///
			summarize `var' `wgt', `detail' `meanonly' `format'
		qui gen str32 variable = "`var'"
		if ! `first' {
			qui append using `tmpf'
		}
		qui save `tmpf', replace
		loc first 0
	}
	/* the last variable was saved first: restore the order of the variables
	   and of the groups (statsby keeps the order of by())                  */
	qui use `tmpf', clear
	tempvar id k
	qui gen long `id' = _n
	qui gen long `k' = 0
	loc j = 0
	foreach var of local vars {
		loc ++j
		qui replace `k' = `j' if variable == "`var'"
	}
	sort `k' `id'
	drop `id' `k'
	order variable
	label var variable "variable name"
	if `"`saving'"' != "" {
		qui save `"`sfile'"', replace
		restore
	}
	else {
		restore, not
	}
end
