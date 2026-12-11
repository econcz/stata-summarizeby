* TEST BATTERY for summarizeby 2.0.0: run from a folder with an empty
* profile.do; global SBY = folder of the ado-file under test (optional)
version 16.0
clear all
set more off
if "$SBY" != "" adopath ++ "$SBY"
cap program drop chk
program define chk
	args name cond
	cap assert `cond'
	di as txt "T|`name'|" cond(_rc, "FAIL", "ok")
end
* 1. old call: all variables, every r() of summarize, data replaced
sysuse auto, clear
summarizeby, clear
chk all_rows `"_N == 11 & variable[1] == "price" & variable[_N] == "foreign""'
chk all_vals `"abs(mean[1] - 6165.257) < .001 & N[1] == 74"'
* 2. old call: detail
sysuse auto, clear
summarizeby, clear detail
chk detail `"_N == 11 & ! mi(p50[1])"'
* 3. old call: exp_list, by() and saving(); the data stay in memory
sysuse auto, clear
tempfile s
summarizeby mean=r(mean) sd=r(sd) min=r(min) max=r(max), by(foreign) sa(`s')
chk keep_data `"_N == 74 & c(k) == 12"'
use `s', clear
chk by_rows `"_N == 20 & variable[1] == "price" & variable[3] == "mpg""'
chk by_order `"foreign[1] == 0 & foreign[2] == 1"'
chk by_novar `"variable != "foreign""'
sysuse auto, clear
qui sum price if foreign
loc m = r(mean)
use `s', clear
chk by_vals `"abs(mean[2] - `m') < 1e-3"'
* 4. weights (r(111) in version 1)
sysuse auto, clear
summarizeby mean=r(mean) N=r(sum_w), clear
loc n0 = N[1]
sysuse auto, clear
qui sum price [fw = rep78]
loc m = r(mean)
loc n = r(sum_w)
summarizeby mean=r(mean) N=r(sum_w) [fw = rep78], clear
chk fw `"abs(mean[1] - `m') < 1e-3 & N[1] == `n' & variable[_N] != "rep78""'
* 5. if, in and varlist()
sysuse auto, clear
qui sum mpg if foreign
loc m = r(mean)
summarizeby mean=r(mean) if foreign, clear varlist(price mpg)
chk if_vals `"_N == 2 & variable[2] == "mpg" & abs(mean[2] - `m') < 1e-4"'
sysuse auto, clear
qui sum price in 1/10
loc m = r(mean)
summarizeby mean=r(mean) in 1/10, clear by(foreign)
chk in_vals `"abs(mean[1] - `m') < 1e-3 & _N == 10"'
* 6. string variables are skipped
sysuse auto, clear
summarizeby, clear
chk nostr `"variable[1] != "make""'
* 7. option checks: nothing is computed and the data stay
sysuse auto, clear
cap summarizeby, clear saving(x)
chk excl "_rc == 198 & _N == 74"
cap summarizeby
chk none "_rc == 198 & _N == 74"
keep make
cap summarizeby, clear
chk nonum "_rc == 102 & _N == 74"
* 8. statsby options pass through (total)
sysuse auto, clear
summarizeby mean=r(mean), clear by(foreign) total varlist(price)
chk total "_N == 3 & mi(foreign[3])"
* 9. saving() with replace
sysuse auto, clear
summarizeby mean=r(mean), saving("sby.dta", replace)
summarizeby mean=r(mean), saving("sby.dta")
chk save `"fileexists("sby.dta")"'
di as txt "T|DONE"
