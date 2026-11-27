// convert the raw CSV files into Stata files (game_box is big, so this one is slow)
clear all
if "$root" != "" cd "$root"   // set by 00Master.do
capture log close
log using "output/import.log", replace text

// ---- 1. teams ----
import delimited "raw/teams.csv", varnames(1) bindquote(strict) clear
compress
describe, short
save "clean/teams.dta", replace

// ---- 2. rankings ----
import delimited "raw/rankings.csv", varnames(1) bindquote(strict) clear
compress
describe, short
save "clean/rankings.dta", replace

// ---- 3. games ----
import delimited "raw/games.csv", varnames(1) bindquote(strict) maxquotedrows(unlimited) clear
compress
describe, short
save "clean/games.dta", replace

// ---- 4. team_box ----
import delimited "raw/team_box.csv", varnames(1) bindquote(strict) clear
compress
describe, short
save "clean/team_box.dta", replace

// ---- 5. game_box ----
import delimited "raw/game_box.csv" , varnames(1) bindquote(strict) maxquotedrows(unlimited) clear
compress
describe, short
save "clean/game_box.dta", replace
log close
