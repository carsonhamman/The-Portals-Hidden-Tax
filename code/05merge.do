// combine everything into one team-season dataset for the analysis
clear all
if "$root" != "" cd "$root"   // set by 00Master.do


 use "clean/team_season.dta", clear
 merge m:1 team_id using "clean/crosswalk.dta"
 keep if _merge == 3
 drop _merge
 merge 1:1 unitid season using "clean/total_spending.dta"
 drop if _merge == 2
 drop _merge
 merge 1:1 team_id season using "clean/conference.dta"
 drop if _merge ==2
 drop _merge
 merge 1:1 team_id season using "clean/team_transfers.dta"
 drop if _merge ==2
 drop _merge
 merge 1:1 team_id season using "clean/transfers_out.dta"
 replace transfers_out = 0 if missing(transfers_out)
 replace out_minutes = 0 if missing(out_minutes)
 drop if _merge==2
 drop _merge
 // same conference name fixes as 02BConfrence.do
 replace conference_name = "Southland Conference" if team_display_name == "Texas A&M-Corpus Christi Islanders" & season == 2023
replace conference_name = "Atlantic 10 Conference" if team_display_name == "Dayton Flyers" & season == 2024
replace conference_name = "Metro Atlantic Athletic Conference" if conference_id == 13
replace conference_name = "Western Athletic Conference" if conference_name == "United Athletic Conference"
replace conference_name = "Colonial/Coastal Athletic Association" if conference_name == "Coastal Athletic Association"
replace conference_name = "American Athletic Conference" if conference_name == "American Conference"
// power conferences: ACC (2), Big East (4), Big Ten (7), Big 12 (8), Pac-12 (21), SEC (23)
gen power = inlist(conference_id, 2, 4, 7, 8, 21, 23)
 drop team_location institution_name
 order team_id unitid team_display_name season state_cd conference_id conference_name power classification_name games wins win_per REV_WOMEN EXP_WOMEN cpi real_exp PARTIC_WOMEN players transfers
 format EXP_WOMEN REV_WOMEN real_exp %12.0fc
 label variable EXP_WOMEN    "Women's basketball expenses ($)"
label variable REV_WOMEN    "Women's basketball revenue ($)"
label variable PARTIC_WOMEN "Roster size (women's basketball)"
label variable win_per      "Regular-season win %"
label variable power        "Power conference (1 = yes)"
 label variable real_exp "Women's basketball expenses (2025 base $)"
 // last season's spending and record, used as controls in the model
 xtset team_id season
gen spend_lag = L.real_exp
gen win_lag = L.win_per
gen transfer_lag = L.transfers
format spend_lag %12.0fc
gen real_mil = real_exp/1000000
gen spend_lag_mil = spend_lag/1000000
// minutes in hundreds so the regression numbers are easier to read
gen out_mins_100 = out_minutes/100
gen in_mins_100 = in_minutes/100
 save "clean/analysis.dta", replace
 