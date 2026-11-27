clear all
if "$root" != "" cd "$root"   // set by 00Master.do


use "clean/games.dta", clear
keep if season>=2017
keep if season_type ==2
count
keep season season_type home_id home_location home_display_name home_score away_id away_location away_display_name away_score
// split each game into a home row and an away row so every team gets one row per game
preserve
keep home_id home_location home_display_name home_score away_score season
rename (home_id home_location home_display_name home_score away_score) (team_id team_location team_display_name team_score opp_score)

save "clean/home_games.dta", replace

restore
keep away_id away_location away_display_name away_score season home_score
rename (home_score away_id away_location away_display_name away_score) (opp_score team_id team_location team_display_name team_score)

save "clean/away_games.dta", replace

use "clean/home_games.dta", clear

append using "clean/away_games.dta"
count
drop if missing(team_score)
// 0-0 scores are games that never got played
drop if team_score == 0 & opp_score == 0
gen win = (team_score> opp_score)
collapse (mean) win_per=win (sum) wins=win (count) games=win, by(team_id team_display_name season team_location)
// skip the 2021 COVID season and teams with too few games to trust
keep if season!=2021
keep if games >=18

 save "clean/team_season.dta", replace


