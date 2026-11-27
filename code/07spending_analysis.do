clear all
if "$root" != "" cd "$root"   // set by 00Master.do

use "clean/analysis.dta", clear
xtset team_id season
gen spend_lag = L.real_exp
gen win_lag = L.win_per
format spend_lag %12.0fc
gen real_mil = real_exp/1000000
gen spend_lag_mil = spend_lag/1000000
reg win_per spend_lag_mil win_lag
reg real_mil win_lag spend_lag_mil
reg win_per spend_lag_mil win_lag if conference_id == 7
