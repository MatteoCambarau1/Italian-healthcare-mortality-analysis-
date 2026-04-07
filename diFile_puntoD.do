****************************************************
* PROGETTO SANITA' – PUNTO (d)
* Distribuzione delle cause di morte
* in contesti ad alta mobilità extraregionale
****************************************************

clear all
set more off

cd "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità"

use "db_mortalità.dta", clear

* Proxy mobilità extraregionale
gen codreg_dest = floor(dest_codcom/10000) if !missing(dest_codcom)
gen mobilita_extra = (codreg_dest != codreg) if !missing(codreg_dest)

* Sardegna
keep if codreg == 200

*---------------------------------------------------
* Distribuzione delle principali cause di morte
*---------------------------------------------------
collapse (sum) decessi_tot9 decessi_tot10 decessi_tot11

rename decessi_tot9  mort_cardio
rename decessi_tot10 mort_resp
rename decessi_tot11 mort_digest

* Quote percentuali
egen tot_decessi = rowtotal(mort_cardio mort_resp mort_digest)
gen sh_cardio = mort_cardio / tot_decessi
gen sh_resp   = mort_resp   / tot_decessi
gen sh_digest = mort_digest / tot_decessi

* Visualizza
list mort_cardio mort_resp mort_digest sh_cardio sh_resp sh_digest


*---------------------------------------------------
* Grafico: distribuzione delle cause di morte
* nei contesti ad alta mobilità extraregionale
*---------------------------------------------------

graph bar sh_cardio sh_resp sh_digest, ///
    blabel(bar, format(%4.2f)) ///
    legend(order(1 "Cardiovascolari" 2 "Respiratorie" 3 "Digestive")) ///
    ytitle("Quota sul totale dei decessi") ///
    title("Cause di morte (Sardegna)") ///
    bargap(30)


	
	

