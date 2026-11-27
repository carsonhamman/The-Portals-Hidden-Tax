clear all
if "$root" != "" cd "$root"   // set by 00Master.do

use "clean/analysis.dta", clear

//// FINAL MODEL: win % on minutes lost and gained to transfers (in hundreds of minutes)
reg win_per out_mins_100 in_mins_100 win_lag spend_lag_mil, vce(cluster team_id)                          // all teams
reg win_per out_mins_100 in_mins_100 win_lag spend_lag_mil i.season, vce(cluster team_id)                 // all teams + season fixed effects
reg win_per out_mins_100 in_mins_100 win_lag spend_lag_mil i.season if power == 0, vce(cluster team_id)   // mid-majors: DASHBOARD MODEL
reg win_per out_mins_100 in_mins_100 win_lag spend_lag_mil i.season if power == 1, vce(cluster team_id)   // power teams (comparison)


//// STARTER MINUTES: average season minutes of each team's top 5 players (2017-2026, excluding 2021)
//   The mean (about 832) is the "one starter's worth" of minutes used in the calculator.
use "clean/player_seasons.dta", clear
merge m:1 team_id using "clean/crosswalk.dta"
drop if _merge == 1
drop _merge
bysort team_id season (minutes): keep if _n >= _N-4
summarize minutes if season >= 2017 & season != 2021

//// MID-MAJOR vs POWER GAMES: every regular-season game between a mid-major and a power team, 2012-2026
//   mid_win = 1 if the mid-major won. Saved as clean/crosstier.dta, which 09charts.do uses
//   for the "four worst years vs. power schools" chart.
use "clean/games.dta", clear
keep if season_type == 2
keep if season >= 2012
keep season home_id away_id home_score away_score
keep if !missing(home_score, away_score)
keep if home_score != 0 & away_score != 0

* --- home team's conference ---
rename home_id team_id
merge m:1 team_id season using "clean/conference.dta"
drop if _merge == 2
drop _merge
rename conference_id home_conf
drop conference_name
rename team_id home_id

* --- away team's conference ---
rename away_id team_id
merge m:1 team_id season using "clean/conference.dta"
drop if _merge == 2
drop _merge
rename conference_id away_conf
drop conference_name
rename team_id away_id

*--- power
drop if missing(home_conf, away_conf)
gen home_power = inlist(home_conf, 2, 4, 7, 8, 21, 23)
gen away_power = inlist(away_conf, 2, 4, 7, 8, 21, 23)
keep if home_power != away_power
gen mid_win = home_score>away_score if home_power==0
replace mid_win = away_score > home_score if home_power == 1

save "clean/crosstier.dta", replace

//// CALCULATOR: converts the mid-major model into wins per season for the dashboard
//   Units: wins per season. A starter's season = 832 min (8.32 x 100).
use "clean/analysis.dta", clear
reg win_per out_mins_100 in_mins_100 win_lag spend_lag_mil i.season if power == 0, vce(cluster team_id)
lincom out_mins_100 + in_mins_100        // asymmetry test (p-value for the caption)
summarize out_mins_100 in_mins_100 if e(sample), detail   // slider range check
summarize games if e(sample), meanonly
local g = r(mean)                        // avg games per season (~30.4)
local k = 8.32*`g'                       // starter's minutes -> wins (~253)
scalar b_out = `k'*_b[out_mins_100]
scalar b_in  = `k'*_b[in_mins_100]
matrix V = e(V)
scalar v_out = (`k')^2*V["out_mins_100","out_mins_100"]
scalar v_in  = (`k')^2*V["in_mins_100","in_mins_100"]
scalar c_oi  = (`k')^2*V["out_mins_100","in_mins_100"]
scalar tcrit = invttail(e(df_r), 0.025)
tempname pf
postfile `pf' str40 effect double(estimate lo hi) byte order using "clean/reg_effects.dta", replace
lincom `k'*out_mins_100
post `pf' ("Loses a starter's minutes") (r(estimate)) (r(lb)) (r(ub)) (1)
lincom `k'*in_mins_100
post `pf' ("Gains a starter's minutes") (r(estimate)) (r(lb)) (r(ub)) (2)
lincom `k'*(out_mins_100 + in_mins_100)
post `pf' ("Loses one, gains one") (r(estimate)) (r(lb)) (r(ub)) (3)
lincom `g'*spend_lag_mil
post `pf' ("Spends $1M more (prior year)") (r(estimate)) (r(lb)) (r(ub)) (4)
postclose `pf'
use "clean/reg_effects.dta", clear
format estimate lo hi %6.3f
export delimited using "output/reg_effects.csv", datafmt replace
list
clear
set obs 1
gen double b_out = scalar(b_out)
gen double b_in  = scalar(b_in)
gen double v_out = scalar(v_out)
gen double v_in  = scalar(v_in)
gen double c_oi  = scalar(c_oi)
gen double tcrit = scalar(tcrit)
format b_out-tcrit %9.5f
export delimited using "output/calc_params.csv", datafmt replace
list
expand 3
gen order = _n
gen str20 step = ""
replace step = "Lose starters"  if order == 1
replace step = "Gain transfers" if order == 2
replace step = "Net change"     if order == 3
export delimited using "output/calc_steps.csv", datafmt replace
list
