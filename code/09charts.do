clear all
if "$root" != "" cd "$root"   // set by 00Master.do

//// SECTION 1 · Transfer Share, Net Minutes, KPIs -> output/team_season.csv
use "clean/team_transfers.dta", clear
merge 1:1 team_id season using "clean/transfers_out.dta"
drop if _merge ==2
drop _merge
replace out_minutes = 0 if out_minutes==.
replace transfers_out = 0 if transfers_out==.
merge m:1 team_id using "clean/crosswalk.dta"
keep if _merge==3
drop _merge
merge 1:1 team_id season using "clean/conference.dta"
keep if _merge ==3
drop _merge
keep if season>=2017
gen power = inlist(conference_id, 2, 4, 7, 8, 21, 23)
gen net_minutes = (in_minutes-out_minutes)
merge 1:1 team_id season using "clean/analysis.dta", keepusing(win_per real_exp)
drop if _merge ==2
drop _merge
merge m:1 team_id using "clean/teams.dta", keepusing(display_name)
drop if _merge ==2
replace display_name = "Mercyhurst Lakers" if team_id == 2385
replace display_name = "St. Francis (PA) Red Flash" if team_id == 2598
drop _merge
rename display_name team
gen group = "Mid-Major"
replace group = "Power" if power==1
gen win_pct = round(win_per*100,0.1)
gen budget_m = round(real_exp/1000000,0.1)
format win_pct budget_m %9.1f
keep team conference_name group season transfers transfers_out players in_minutes out_minutes net_minutes win_pct budget_m
order team season conference_name group
export delimited using "output/team_season.csv", datafmt replace

//// SECTION 2 · Player names (needed for the transfer list below)
use "clean/game_box.dta", clear
keep athlete_id athlete_display_name
drop if athlete_id =="NA"
destring athlete_id, gen(athlete_i)
drop athlete_id
rename athlete_i athlete_id
duplicates drop athlete_id, force
save "clean/player_names.dta", replace

//// SECTION 2 · Experience chart -> output/transfers_players.csv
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
rename team_id to_team
rename conference_name to_conf_name
rename from_team team_id
rename season season_real
rename prev_season season
merge m:1 team_id season using "clean/conference.dta"
rename season prev_season
rename season_real season
drop if _merge ==2
drop _merge
rename conference_id from_conf
rename conference_name from_conf_name
rename team_id from_team
drop if missing(to_conf, from_conf)
gen to_power = inlist(to_conf, 2, 4, 7, 8, 21, 23)
gen from_power = inlist(from_conf, 2, 4, 7, 8, 21, 23)
gen from_group = "Mid-Major"
replace from_group = "Power" if from_power == 1
gen to_group = "Mid-Major"
replace to_group = "Power" if to_power ==1
rename to_team team_id
merge m:1 team_id using "clean/teams.dta", keepusing(display_name)
drop if _merge == 2
drop _merge
rename display_name to_team_name
rename team_id to_team
rename from_team team_id
merge m:1 team_id using "clean/teams.dta", keepusing(display_name)
drop if _merge == 2
drop _merge
rename display_name from_team_name
rename team_id from_team
merge m:1 athlete_id using "clean/player_names.dta"
drop if _merge ==2
drop _merge
keep athlete_display_name season from_team_name to_team_name from_conf_name from_group to_conf_name to_group prev_minutes
rename athlete_display_name player
order player season from_team_name from_conf_name from_group to_team_name to_conf_name to_group prev_minutes
export delimited using "output/transfers_players.csv", datafmt replace

//// SECTION 2 · Win rate vs power schools chart -> output/chart4_overall.csv
use "clean/crosstier.dta", clear
collapse (mean) mid_win_rate=mid_win (count) games=mid_win, by(season)
replace mid_win_rate = round(100*mid_win_rate, 0.1)
list
format mid_win_rate %4.1f
export delimited using "output/chart4_overall.csv", datafmt replace

//// SECTION 3 · Calculator presets -> output/calc_presets.csv
import delimited "output/team_season.csv", clear
keep if group == "Mid-Major"
collapse (mean) lost=out_minutes gained=in_minutes, by(season)
replace lost   = round(lost, 10)
replace gained = round(gained, 10)
gen order = season - 2016
tostring season, replace
gen preset = "Average mid-major, " + season
drop season
set obs `=_N + 1'
replace preset = "Lose and replace 1 starter" in L
replace lost   = 830 in L
replace gained = 830 in L
replace order  = 11 in L
order preset lost gained order
export delimited using "output/calc_presets.csv", replace
list
