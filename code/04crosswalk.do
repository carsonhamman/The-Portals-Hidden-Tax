clear all
if "$root" != "" cd "$root"   // set by 00Master.do

use "clean/team_season.dta", clear
keep team_id team_location
duplicates drop
// ESPN lists some teams under two names over the years (e.g. IUPUI and IU Indianapolis); drop the old names so each team has one
drop if inlist(team_location, "IUPUI", "UMass", "UAlbany", "App State", "Maryland-Eastern Shore", "St. Francis (PA)", "Tarleton", "Texas A&M-Commerce", "St. Thomas - Minnesota")

save "clean/espn_schools.dta", replace

use "clean/eada_2025.dta", clear
// trim common words so EADA school names look like ESPN team names
gen clean_name = subinstr(institution_name, "The University of ","", .)
replace clean_name = subinstr(clean_name, "University of " , "", .)
replace clean_name = subinstr(clean_name, " University" , "", .)
replace clean_name = subinstr(clean_name, "A & M" , "A&M", .)
replace clean_name = subinstr(clean_name, "A & T" , "A&T", .)
replace clean_name = subinstr(clean_name, "-Main Campus" , "", .)
replace clean_name = strtrim(clean_name)
// hand matches for names the cleanup can't fix
quietly do "code/04manualmatches.do"

save "clean/eada_schools.dta", replace

use "clean/espn_schools.dta", clear
rename team_location  clean_name
merge 1:1 clean_name using "clean/eada_schools.dta"

*----Manually cleaning-----*
// shows any ESPN teams that still didn't match (just a check)
list clean_name if _merge == 1

keep if _merge == 3
keep team_id unitid
save "clean/crosswalk.dta", replace
