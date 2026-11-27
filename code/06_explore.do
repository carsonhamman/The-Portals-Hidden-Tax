
clear all
if "$root" != "" cd "$root"   // set by 00Master.do
use "clean/analysis.dta", clear

xtile spend_q = EXP_WOMEN, nq(4)
tabstat win_per, by(spend_q) stats(n min p10 p25 median p75 max)
graph box win_per, over(spend_q)

xtile spend_q_10 = EXP_WOMEN, nq(10)
tabstat win_per, by(spend_q_10) stats(n min p10 p25 median p75 max)
tabstat EXP_WOMEN, by(spend_q_10) stats(median)
graph box win_per, over(spend_q_10)

// ---- 3. Power vs. non-power ----
twoway (scatter win_per EXP_WOMEN) (lfit win_per EXP_WOMEN) if season == 2025, by(power, xrescale)
bysort power: corr win_per EXP_WOMEN if season == 2025
bysort power: regress win_per EXP_WOMEN if season == 2025

gen spend_m = EXP_WOMEN/1000000
twoway scatter win_per spend_m, xscale(log) xlabel(0.5 1 2 5 10 15) by(power, xrescale)
gen log_spend = ln(EXP_WOMEN)
bysort power: regress win_per log_spend if season == 2025

//----4. Purdue
list team_display_name EXP_WOMEN win_per conference_name if team_id ==2509 & season==2025
gsort -EXP_WOMEN
list team_display_name EXP_WOMEN win_per if conference_name=="Big Ten Conference" & season == 2025
reg win_per EXP_WOMEN if season == 2025 & power==1
predict pred_win
gen gap = win_per - pred_win
graph hbar gap if conference_name == "Big Ten Conference" & season == 2025, over(team_display_name, sort(gap) descending) ytitle("Win % above or below budget prediction")
graph export "output/bigten_value.png", replace

//---- 5. Early transfer models (moved from 08transfers.do; not used in dashboard)
use "clean/analysis.dta", clear
reg win_per transfers win_lag
reg win_per transfers win_lag if power == 1
reg win_per spend_lag_mil win_lag if conference_id == 7
reg win_per transfers_out transfers win_lag
reg win_per transfers_out transfers win_lag, vce(cluster team_id)
reg win_per transfers_out transfers win_lag spend_lag_mil, vce(cluster team_id)
reg win_per transfers_out transfers win_lag spend_lag_mil if power == 0, vce(cluster team_id)
reg win_per transfers_out transfers win_lag spend_lag_mil if power == 1, vce(cluster team_id)
reg win_per transfers_out win_lag spend_lag_mil i.season if transfers == 0, vce(cluster team_id)
reg win_per transfers_out win_lag spend_lag_mil i.season if transfers > 0,  vce(cluster team_id)
gen any_in = transfers > 0
reg win_per c.transfers_out##i.any_in win_lag spend_lag_mil i.season, vce(cluster team_id)

//---- 6. Mid-major vs power: before/after tests (moved from 08transfers.do; not used in dashboard)
* --- the test ---
use "clean/crosstier.dta", clear
gen post = season >= 2023
gen mid_major_team = home_id if home_power == 0
replace mid_major_team = away_id if home_power == 1
reg mid_win post if home_power == 0, vce(cluster mid_major_team)
reg mid_win post if home_power == 1, vce(cluster mid_major_team)
reg mid_win post home_power, vce(cluster mid_major_team)
tabstat mid_win, by(post) stats(mean n)
tabstat mid_win if home_power == 0, by(post) stats(mean n)
tabstat mid_win if home_power == 1, by(post) stats(mean n)

* --- collapse for the chart ---
collapse (mean) mid_win_rate=mid_win (count) games=mid_win, by(season home_power)
replace mid_win_rate = round(100*mid_win_rate, 0.1)
format mid_win_rate %4.1f
export delimited using "output/chart4_crosstier.csv", datafmt replace

//---- 7. Does portal activity explain the mid-major drop? (moved from 08transfers.do; not used in dashboard)
use "clean/crosstier.dta", clear
keep if season>=2017
gen power_team = home_id if home_power == 1
gen mid_major_team = home_id if home_power == 0
replace power_team = away_id if away_power ==1
replace mid_major_team = away_id if away_power ==0
rename mid_major_team team_id
merge m:1 team_id season using "clean/analysis.dta", keepusing(in_minutes out_minutes)
drop if _merge ==2
drop _merge
rename in_minutes mid_in_min
rename out_minutes mid_out_min
rename team_id mid_major_team
rename power_team team_id
merge m:1 team_id season using "clean/analysis.dta", keepusing(in_minutes out_minutes)
drop if _merge ==2
drop _merge
rename in_minutes power_in_min
rename out_minutes power_out_min
rename team_id power_team
gen mid_net = (mid_in_min-mid_out_min)/100
gen power_net = (power_in_min-power_out_min)/100
gen post = season >= 2023
reg mid_win post home_power if !missing(mid_net, power_net), vce(cluster mid_major_team)
reg mid_win post home_power, vce(cluster mid_major_team)
tabstat mid_win, by(post) stats(mean n)
tabstat mid_win if home_power == 0, by(post) stats(mean n)
tabstat mid_win if home_power == 1, by(post) stats(mean n)

//---- 8. Win rate by period and venue, dumbbell chart (moved from 09charts.do; replaced by the yearly line chart; needs clean/crosstier.dta from 08transfers.do)
use "clean/crosstier.dta", clear
gen post = season >= 2023

preserve
collapse (mean) mid_win (count) games=mid_win, by(post)
gen venue = "All games"
save "clean/winrate_all.dta", replace
restore

collapse (mean) mid_win (count) games=mid_win, by(post home_power)
gen venue = "At home" if home_power == 0
replace venue = "On the road" if home_power == 1
drop home_power

append using "clean/winrate_all.dta"

gen period = "2012-2022" if post == 0
replace period = "2023-2026" if post == 1

gen win_pct = round(mid_win*100, 0.1)
format win_pct %4.1f
drop post mid_win

list
export delimited using "output/winrate_periods.csv", datafmt replace

//---- 9. 2025 budgets by group (moved from 09charts.do; from the earlier spending question, not used in dashboard)
use "clean/analysis.dta", clear
keep if season == 2025
drop if missing(real_exp)
keep team_display_name team_id conference_name conference_id power real_exp
gen budget_m = round(real_exp/1000000, 0.01)
gen group = "Mid-Major"
replace group = "Power" if power == 1
replace group = "Big Ten" if conference_id ==7
replace group = "Purdue" if team_id == 2509
count
count if power ==0
count if budget_m < 2.0 & power == 0
count if budget_m < 2.0 & power == 1
export delimited using "output/chart2_budgets.csv", replace

//---- 10. Transfer flows between tiers, Sankey chart (moved from 09charts.do; abandoned, not used in dashboard)
use "clean/player_seasons.dta", clear
bysort athlete_id (season): gen transfer = team_id != team_id[_n-1] if _n >1 
bysort athlete_id (season): gen from_team = team_id[_n-1] if transfer == 1
bysort athlete_id (season): gen prev_minutes = minutes[_n-1] if transfer == 1
bysort athlete_id (season): gen prev_season = season[_n-1] if transfer == 1
keep if transfer == 1 & season >= 2017
merge m:1 team_id season using "clean/conference.dta"
drop if _merge==2
drop _merge
rename conference_id to_conf
drop conference_name
rename team_id to_team
rename from_team team_id
rename season season_real
rename prev_season season
merge m:1 team_id season using "clean/conference.dta"
rename season prev_season
rename season_real season
drop if _merge ==2
drop _merge
rename conference_id from_conf
drop conference_name
rename team_id from_team
drop if missing(to_conf, from_conf)
gen to_power = inlist(to_conf, 2, 4, 7, 8, 21, 23)
gen from_power = inlist(from_conf, 2, 4, 7, 8, 21, 23)
gen from_group = "Mid-Major"
replace from_group = "Power" if from_power == 1
gen to_group = "Mid-Major"
replace to_group = "Power" if to_power ==1
collapse (count) players = athlete_id (sum) minutes=prev_minutes, by(from_group to_group)
gen starters = round(minutes/832, 0.1)
list
format starters %6.1f
export delimited using "output/chart3_flows.csv", datafmt replace

//---- 11. Team picker data (moved from 09charts.do; earlier idea, not used in dashboard)
use "clean/analysis.dta", clear
gen group = "Mid-Major"
replace group = "Power" if power ==1
gen win_pct = round(win_per*100, 0.1)
gen net_minutes = in_minutes-out_minutes
keep team_display_name conference_name group season win_pct transfers transfers_out net_minutes
rename (team_display_name conference_name) (team conference)
save "clean/picker_teams.dta", replace
collapse (mean) win_pct net_minutes transfers transfers_out, by(season group)
gen team = "All mid-majors"
replace team = "All Power" if group =="Power"
gen conference = "All"
replace win_pct = round(win_pct, 0.1)
replace net_minutes = round(net_minutes, 1)
replace transfers = round(transfers, 0.1)
replace transfers_out = round(transfers_out, 0.1)
append using "clean/picker_teams.dta"
format win_pct %4.1f
sort team season
list in 1/20
export delimited using "output/team_picker.csv", datafmt replace

//---- 12. Transfer share by season (moved from 09charts.do; earlier version of the Transfer Share chart, which now uses team_season.csv)
use "clean/team_transfers.dta", clear
merge m:1 team_id using "clean/crosswalk.dta" 
drop if _merge ==1
drop _merge
keep if season>=2017
collapse (sum) transfers (sum) players, by (season)
gen transfer_share = (transfers/players)*100
replace transfer_share = round(transfer_share,0.1)
format transfer_share %4.1f
export delimited using "output/chart1_share.csv", datafmt replace

//---- 13. Net transfer minutes by season and tier (moved from 09charts.do; earlier version of the Net Minutes chart, which now uses team_season.csv)
use "clean/team_transfers.dta", clear
merge 1:1 team_id season using "clean/transfers_out.dta"
drop if _merge==2
drop _merge
replace out_minutes = 0 if missing(out_minutes)
replace transfers_out = 0 if missing(transfers_out)
merge m:1 team_id using "clean/crosswalk.dta"
keep if _merge ==3
drop _merge
merge 1:1 team_id season using "clean/conference.dta"
keep if _merge ==3
drop _merge
keep if season>=2017
gen power = inlist(conference_id, 2, 4, 7, 8, 21, 23)
gen net_minutes = (in_minutes-out_minutes)
collapse (mean) net_minutes, by(season power)
replace net_minutes = round(net_minutes, 1)
reshape wide net_minutes, i(season) j(power)
rename net_minutes0 mid_major
rename net_minutes1 power_conf
list
export delimited using "output/chart_net_minutes.csv", datafmt replace
