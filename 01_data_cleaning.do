* Merge Demo & Place
use "data/PSU 2013.dta"
duplicates report communityID
merge 1:m communityID using "data/CHARLS_raw.dta"
drop if _merge == 2
drop _merge

* Data Cleaning (Use merged data)
use "data/CHARLS_use.dta"

keep ID householdID communityID hhid ID_w1 householdID_w1 rabyear r1agey r4agey ragender raeduc_c raeducl r1mstat r4mstat r1mnev r4mnev r1hukou r4hukou h1rural h4rural r1shlta r4shlta province province_eng city city_eng r1cesd10 r4cesd10 hh1atotf h4atotf hh1atotb h4atotb hh1adurbl h4adurbl hh1afixc h4afixc inw1 inw4 hh4cperc hh1cperc hh4ctot hh1ctot hh4itot hh1itot h1hhres h4hhres r1lbrf_c r4lbrf_c r1hiothp r4hiothp r1higov r4higov r1hibpe r4hibpe r1diabe r4diabe r1hearte r4hearte r1stroke r4stroke r1psyche r4psyche

gen ln_income1 = log(hh1itot + 1)
gen ln_income4 = log(hh4itot + 1)

* 1. Keep only respondents observed in 2011 or 2018
replace inw1 = . if inw1 == 0
replace inw4 = . if inw4 == 0

* 2. Convert CHARLS special missing values to system missing
foreach v of varlist r1agey r4agey ragender raeduc_c raeducl r1mstat r4mstat r1mnev r4mnev r1hukou r4hukou h1rural h4rural r1shlta r4shlta r1cesd10 r4cesd10  hh1itot hh4itot hh1ctot hh4ctot hh1atotf h4atotf hh1atotb h4atotb hh1adurbl h4adurbl hh1afixc h4afixc hh1cperc hh4cperc h1hhres h4hhres r1lbrf_c r4lbrf_c r1higov r4higov r1hiothp r4hiothp r1hibpe r4hibpe r1diabe r4diabe r1hearte r4hearte r1stroke r4stroke r1psyche r4psyche {
	capture replace `v' = . if `v' >= .
}

* 3. Generate cleaner analysis variables for 2011
gen depression_2011 = r1cesd10
gen age_2011        = r1agey
gen health_2011     = r1shlta
gen rural_2011      = h1rural
gen hukou_2011      = r1hukou
gen married_2011    = inlist(r1mstat, 1, 2, 3)
gen hhsize_2011     = h1hhres
gen income_2011     = hh1itot
gen loginc_2011     = log(hh1itot + 1)
gen cons_2011       = hh1ctot
gen logcons_2011    = log(hh1ctot + 1)

* 4. Generate cleaner analysis variables for 2018
gen depression_2018 = r4cesd10
gen age_2018        = r4agey
gen health_2018     = r4shlta
gen rural_2018      = h4rural
gen hukou_2018      = r4hukou
gen married_2018    = inlist(r4mstat, 1, 2, 3)
gen hhsize_2018     = h4hhres
gen income_2018     = hh4itot
gen loginc_2018     = log(hh4itot + 1)
gen cons_2018       = hh4ctot
gen logcons_2018    = log(hh4ctot + 1)

* 5. Time-invariant / baseline covariates
gen female = (ragender == 2) if !missing(ragender)
gen educ_cat = raeduc_c
gen educ_level = raeducl

* 6. Health insurance variables
gen insurance_2011 = (r1higov == 1 | r1hiothp == 1) if !missing(r1higov) | !missing(r1hiothp)
gen insurance_2018 = (r4higov == 1 | r4hiothp == 1) if !missing(r4higov) | !missing(r4hiothp)

* 7. Chronic disease index
egen chronic_2011 = rowtotal(r1hibpe r1diabe r1hearte r1stroke r1psyche), missing
egen chronic_2018 = rowtotal(r4hibpe r4diabe r4hearte r4stroke r4psyche), missing

* 8. Employment status
gen employed_2011 = inlist(r1lbrf_c, 1, 2, 3) if !missing(r1lbrf_c)
gen employed_2018 = inlist(r4lbrf_c, 1, 2, 3) if !missing(r4lbrf_c)

* 9. Drop observations missing key outcome or treatment matching variables
drop if missing(ID)
drop if missing(communityID)
drop if missing(city)
drop if missing(province)

* 10. Reshape wide to long
reshape long depression_ age_ health_ rural_ hukou_ married_ hhsize_ income_ loginc_ cons_ logcons_ insurance_ chronic_ employed_, i(ID) j(year)

* 11. Rename
rename depression_ depression
rename age_ age
rename health_ health
rename rural_ rural
rename hukou_ hukou
rename married_ married
rename hhsize_ household_size
rename income_ income
rename loginc_ log_income
rename cons_ consumption
rename logcons_ log_consumption
rename insurance_ insurance
rename chronic_ chronic
rename employed_ employed

gen year = .
replace year = 2011 if inw1 == 1
replace year = 2018 if inw4 == 1

* DFI data cleaning
use "data/数字普惠金融市级.dta"

rename 省份 province_dfi
rename 地区 city_dfi
rename 年份 year
rename 数字普惠金融指数 DFI
rename 数字经济指数 digital_economy_index
rename 每百人互联网用户数 internet_users
rename 计算机服务和软件从业人员占比 computer_service_share
rename 人均电信业务总量 telecom_percapita
rename 每百人移动电话用户数 mobile_users

keep if inlist(year, 2011, 2018)

gen city = city_dfi
replace city = province_dfi if inlist(province_dfi, "北京市", "上海市", "天津市", "重庆市")

replace city = strtrim(city)
replace city = stritrim(city)

collapse (mean) DFI digital_economy_index internet_users computer_service_share telecom_percapita mobile_users (firstnm) province_dfi city_dfi, by(city year)

duplicates report city year

save DFI_cleaned.dta, replace

* Final merge
use "data/CHARLS_cleaned.dta"

merge m:1 city year using "data/DFI_cleaned.dta"

tab _merge
list city year if _merge != 3
drop if _merge != 3
drop _merge

save "data/Data_for_run.dta"
