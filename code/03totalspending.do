clear all
if "$root" != "" cd "$root"   // set by 00Master.do

// EADA has one file per year; keep women's basketball at D-I schools (no 2021, the COVID season)
foreach y in 2017 2018 2019 2020 2022 2023 2024 2025 {
    import excel "raw/eada/schools_`y'.xlsx", firstrow clear
    keep if Sports == "Basketball"
    keep if classification_name == "NCAA Division I without football" | classification_name == "NCAA Division I-FBS" | classification_name == "NCAA Division I-FCS"
    keep unitid institution_name EXP_WOMEN classification_name state_cd REV_WOMEN PARTIC_WOMEN
	destring PARTIC_WOMEN EXP_WOMEN REV_WOMEN unitid, replace
    drop if missing(PARTIC_WOMEN) | PARTIC_WOMEN == 0
    gen season = `y'
    save "clean/eada_`y'.dta", replace
	
}
	
use	"clean/eada_2017.dta", clear

foreach y in 2018 2019 2020 2022 2023 2024 2025 {
	append using "clean/eada_`y'.dta"
	
	
	
}
// Penn State's EADA id changed; map the new one back so its years line up
replace unitid = 214777 if unitid == 495767

save "clean/total_spending_before_CPI.dta", replace

import delimited "raw/CPIAUCNS.csv", clear
generate temp_date = date(observation_date, "YMD")
generate season = year(temp_date)
drop temp_date observation_date
keep if season >= 2017

save "clean/CPI.dta", replace

use "clean/total_spending_before_CPI.dta", clear
merge m:1 season using "clean/CPI.dta"
drop if _merge == 2 
drop _merge
rename cpiaucns cpi
// adjust for inflation: 321.943 is the 2025 CPI, so real_exp is in 2025 dollars
gen real_exp = EXP_WOMEN * (321.943 / cpi)
save "clean/total_spending.dta", replace
