****************************************************
* PROGETTO SANITA' - PUNTO (a)
* Serie storiche mortalità femminile (per 10.000)
* Gruppi: sopra/sotto mediana 2002
****************************************************

clear all
set more off

*---------------------------------------------------*
* 1) Crea classificazione comuni (2002) e salva group2002.dta
*---------------------------------------------------*
use "db_mortalità.dta", clear
keep if year == 2002

capture drop dec_f_tot mort_f_10000 above_median_2002

egen dec_f_tot = rowtotal(dec_F*)
gen mort_f_10000 = (dec_f_tot / popf) * 10000

summ mort_f_10000, detail
gen above_median_2002 = mort_f_10000 > r(p50)

label define med 0 "Sotto/uguale mediana 2002" 1 "Sopra mediana 2002", replace
label values above_median_2002 med

keep codcom above_median_2002
duplicates drop codcom, force
save "group2002.dta", replace


*---------------------------------------------------*
* 2) Ricarica panel completo e fai merge del gruppo
*---------------------------------------------------*
use "db_mortalità.dta", clear
merge m:1 codcom using "group2002.dta", nogen

* Check veloce
tab above_median_2002 if year==2002


*---------------------------------------------------*
* 3) Calcola tasso femminile per 10.000 per tutti gli anni
*---------------------------------------------------*
capture drop dec_f_tot mort_f_10000
egen dec_f_tot = rowtotal(dec_F*)
gen mort_f_10000 = (dec_f_tot / popf) * 10000


*---------------------------------------------------*
* 4) Serie storica: MEDIANA annuale per gruppo + grafico
*---------------------------------------------------*
preserve

collapse (p50) mort_f_10000, by(year above_median_2002)

* Check: devono essere 34 osservazioni (17 anni x 2 gruppi)
count

twoway ///
(line mort_f_10000 year if above_median_2002==0, sort lwidth(medthick)) ///
(line mort_f_10000 year if above_median_2002==1, sort lwidth(medthick)), ///
yscale(range(0 200)) ///
ylabel(0(50)200, labsize(small)) ///
legend(order(1 "Sotto/uguale mediana 2002" 2 "Sopra mediana 2002") ///
       position(2) ring(0) size(small)) ///
xtitle("Anno", size(small)) ///
ytitle("Mediana mortalità femminile per 10.000 abitanti", size(small)) ///
title("Evoluzione della mortalità femminile nei comuni italiani (2002–2018)", size(medsmall)) ///
name(ts_mort, replace)

* (Opzionale) salva il grafico in PNG nella cartella del progetto
graph export "ts_mort_femm_mediana_2002_2018.png", replace

restore

****************************************************
* FINE PUNTO (a)
****************************************************



