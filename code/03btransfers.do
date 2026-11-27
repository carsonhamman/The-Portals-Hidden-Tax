clear all
if "$root" != "" cd "$root"   // set by 00Master.do

// build one row per player per season: her team, games, and minutes
use "clean/game_box.dta", clear
keep athlete_id team_id season game_id minutes
destring minutes, replace force
// throw out impossible minute values
replace minutes = . if minutes < 0 | minutes > 70
keep if season >=2015
drop if athlete_id =="NA"
destring athlete_id, replace
collapse (count) games=game_id (sum) minutes, by(season team_id athlete_id)
// a few players split their games evenly between two teams in one season; there's no clear team, so drop them
bysort athlete_id season (games): gen tie = games[_N] == games[_N-1] if _N > 1
drop if tie == 1
drop tie
// otherwise, assign each player to the team she played the most games for
bysort athlete_id season (games): keep if _n == _N
isid athlete_id season


save "clean/player_seasons.dta", replace

use "clean/player_seasons.dta", clear
// a transfer = she's on a different team than in her previous season
bysort athlete_id (season): gen transfer = team_id != team_id[_n-1] if _n >1 
bysort athlete_id (season): gen from_team = team_id[_n-1] if transfer == 1
bysort athlete_id (season): gen prev_minutes = minutes[_n-1] if transfer == 1
// transfers leaving each team, and the minutes they take with them
preserve
keep if !missing(from_team)
collapse (count) transfers_out=athlete_id (sum) out_minutes=prev_minutes, by(from_team season)
rename from_team team_id
save "clean/transfers_out.dta", replace
restore
// transfers arriving at each team, and the minutes they played the season before
collapse (sum) transfers=transfer (count) players=athlete_id (sum) in_minutes=prev_minutes, by(team_id season)

save "clean/team_transfers.dta", replace

