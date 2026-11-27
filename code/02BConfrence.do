clear all
if "$root" != "" cd "$root"   // set by 00Master.do

// lookup table: conference id -> conference name
use "clean/teams.dta", clear

keep conference_id conference_name
duplicates drop
isid conference_id


save "clean/teams_conference_merge", replace

// each team's conference in each season
use "clean/games.dta", clear
keep season home_id home_conference_id 
rename home_id team_id
rename home_conference_id conference_id
duplicates drop
isid team_id season
destring conference_id, force replace 
merge m:1 conference_id using "clean/teams_conference_merge"
replace conference_name = "Independent" if conference_id==43 
tab _merge
drop _merge
// fix a few conferences with wrong ids or old names so each one has a single name
replace conference_id = 25 if team_id == 357 & season == 2023
replace conference_name = "Southland Conference" if team_id == 357 & season == 2023
replace conference_id = 3 if team_id == 2168 & season == 2024
replace conference_name = "Atlantic 10 Conference" if team_id == 2168 & season == 2024
replace conference_name = "Metro Atlantic Athletic Conference" if conference_id == 13
replace conference_name = "Western Athletic Conference" if conference_name == "United Athletic Conference"
replace conference_name = "Colonial/Coastal Athletic Association" if conference_name == "Coastal Athletic Association"
replace conference_name = "American Athletic Conference" if conference_name == "American Conference"
save "clean/conference.dta", replace 

