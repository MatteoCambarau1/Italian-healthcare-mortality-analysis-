****************************************************
* PROGETTO SANITA' – PUNTO (e)
* Mortalità totale e posti letto entro 30 minuti
* Analisi temporale e per macro-ripartizione
*
* File richiesti nella working directory:
* - db_mortalità.dta
* - doctors_and_beds_endowment_all.dta
****************************************************

clear all
set more off

cd "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità"

****************************************************
* 0) CROSSWALK codcom -> codreg20 + regione
****************************************************
use "db_mortalità.dta", clear

keep codcom codreg regione
duplicates drop codcom, force

gen codreg20 = codreg / 10
rename codcom codcom_str

keep codcom_str codreg20 regione
save "crosswalk_codcom_codreg20.dta", replace


****************************************************
* A) MORTALITA' – ITALIA-ANNO e MACRO-ANNO
****************************************************
use "db_mortalità.dta", clear

* Mortalità totale
egen mort_tot = rowtotal(decessi_tot*)

* Codice regione 1–20
gen codreg20 = codreg / 10

* Macro-ripartizioni
gen macro_rip = .
replace macro_rip = 1 if codreg20 >= 1  & codreg20 <= 8
replace macro_rip = 2 if codreg20 >= 9  & codreg20 <= 12
replace macro_rip = 3 if codreg20 >= 13 & codreg20 <= 18
replace macro_rip = 4 if codreg20 >= 19 & codreg20 <= 20

label define macro 1 "Nord" 2 "Centro" 3 "Sud" 4 "Isole", replace
label values macro_rip macro

* ITALIA – serie temporale
preserve
    collapse (sum) mort_tot, by(year)
    save "mort_italy_year.dta", replace
restore

* MACRO – serie temporale
collapse (sum) mort_tot, by(macro_rip year)
save "mort_macro_year.dta", replace


****************************************************
* B) POSTI LETTO entro 30 min – ITALIA-ANNO e MACRO-ANNO
****************************************************
use "doctors_and_beds_endowment_all.dta", clear

* Codice comune in formato compatibile
tostring codcom, gen(codcom_str) format(%06.0f)

* Merge con crosswalk
merge m:1 codcom_str using "crosswalk_codcom_codreg20.dta", ///
    keepusing(codreg20 regione)

keep if _merge == 3
drop _merge

* Macro-ripartizioni
gen macro_rip = .
replace macro_rip = 1 if codreg20 >= 1  & codreg20 <= 8
replace macro_rip = 2 if codreg20 >= 9  & codreg20 <= 12
replace macro_rip = 3 if codreg20 >= 13 & codreg20 <= 18
replace macro_rip = 4 if codreg20 >= 19 & codreg20 <= 20
label values macro_rip macro

* ITALIA – media sui comuni
preserve
    collapse (mean) postiletti_30 = postilettoprevisti_30_min, by(year)
    save "beds30_italy_year.dta", replace
restore

* MACRO – media sui comuni
collapse (mean) postiletti_30 = postilettoprevisti_30_min, by(macro_rip year)
save "beds30_macro_year.dta", replace


****************************************************
* C) CORRELAZIONI NEL TEMPO
****************************************************

* ITALIA
use "mort_italy_year.dta", clear
merge 1:1 year using "beds30_italy_year.dta"
keep if _merge == 3
drop _merge

di "--------------------------------------------"
di "CORRELAZIONE NEL TEMPO – ITALIA"
di "--------------------------------------------"
corr mort_tot postiletti_30

save "mort_beds30_italy_year.dta", replace


* MACRO-RIPARTIZIONI
use "mort_macro_year.dta", clear
merge 1:1 macro_rip year using "beds30_macro_year.dta"
keep if _merge == 3
drop _merge

di " "
di "--------------------------------------------"
di "CORRELAZIONI NEL TEMPO – MACRO-RIPARTIZIONI"
di "--------------------------------------------"

levelsof macro_rip, local(macro)
foreach m of local macro {
    di "--------------------------------------------"
    di "CORRELAZIONE NEL TEMPO – " "`: label macro `m''"
    di "--------------------------------------------"
    corr mort_tot postiletti_30 if macro_rip == `m'
}

save "mort_beds30_macro_year.dta", replace


****************************************************
* D) GRAFICO 1 – ITALIA (serie temporali, doppio asse)
****************************************************
use "mort_beds30_italy_year.dta", clear

* Normalizzazione per leggibilità
gen mort_std = mort_tot / 100000

twoway ///
    (line mort_std year, lwidth(medthick)) ///
    (line postiletti_30 year, yaxis(2) lpattern(dash)), ///
    xtitle("Anno") ///
    ytitle("Mortalità totale (×100.000)") ///
    ytitle("Posti letto entro 30 min", axis(2)) ///
    title("Mortalità e posti letto accessibili – Italia") ///
    legend(order(1 "Mortalità totale" 2 "Posti letto entro 30 min"))


****************************************************
* E) GRAFICO 2 – MACRO-RIPARTIZIONI (scatter + fit)
****************************************************
use "mort_beds30_macro_year.dta", clear

* Tasso di mortalità
gen mort_rate = mort_tot / pop * 100000

twoway ///
    (scatter mort_rate postiletti_30, msize(small)) ///
    (lfit mort_rate postiletti_30), ///
    by(macro_rip, ///
        title("Tasso di mortalità e posti letto per macro-ripartizione") ///
        note("")) ///
    xtitle("Posti letto entro 30 min") ///
    ytitle("Tasso di mortalità (per 100.000)")
