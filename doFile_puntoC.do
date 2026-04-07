****************************************************
* PROGETTO SANITA' – PUNTO (c)
* Mappa Sardegna: variazione 2002–2018 del tasso di mortalità 75+
****************************************************

clear all
set more off

cd "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità"

*---------------------------------------------------
* 0) Setup: spmap + conversione shapefile 
*---------------------------------------------------
cap which spmap
if _rc ssc install spmap, replace

* Se NON hai ancora creato i .dta dallo shapefile:
* spshape2dta "Com01012018_g_WGS84.shp", replace saving(comuni_ita)

*---------------------------------------------------
* 1) Costruisci Δ mortalità 75+ (2018-2002) per comune (Sardegna)
*---------------------------------------------------
use "db_mortalità.dta", clear
keep if codreg == 200   // Sardegna nel tuo dataset mortalità

* Decessi 75+ (t16+t17+t18) e tasso per 10.000
cap drop dec_75plus mort_75plus
egen dec_75plus = rowtotal(eta_decessi_*t16 eta_decessi_*t17 eta_decessi_*t18)
gen mort_75plus = (dec_75plus / pop75plus) * 10000

* Solo 2002 e 2018
keep if inlist(year, 2002, 2018)
keep codcom year mort_75plus

* Mediana per comune-anno (robusta)
collapse (p50) mort_75plus, by(codcom year)

* Wide: una riga per comune con 2002 e 2018
reshape wide mort_75plus, i(codcom) j(year)

* Delta
gen delta_mort_75plus = mort_75plus2018 - mort_75plus2002

keep codcom delta_mort_75plus
rename codcom PRO_COM   // per matchare lo shapefile (PRO_COM)

* Assicura tipo numerico (shapefile di solito ha PRO_COM long)
cap confirm numeric variable PRO_COM
if _rc destring PRO_COM, replace ignore(" ")

save "delta_mort_75plus_comuni.dta", replace

*---------------------------------------------------
* 2) Merge con attributi shapefile e filtro Sardegna (attributi)
*---------------------------------------------------
use "comuni_ita.dta", clear

* Assicura tipo numerico anche qui (in caso sia string)
cap confirm numeric variable PRO_COM
if _rc destring PRO_COM, replace ignore(" ")

merge 1:1 PRO_COM using "delta_mort_75plus_comuni.dta"
tab _merge

* Sardegna nello shapefile: COD_REG == 20 (ISTAT)
keep if COD_REG == 20

* Tieni solo comuni con dato (matched)
keep if _merge == 3
drop _merge

*---------------------------------------------------
* 3) MAPPA (punto c): attributi in memoria + geometrie in using
*---------------------------------------------------
spmap delta_mort_75plus using "comuni_ita_shp.dta", ///
    id(_ID) ///
    clmethod(quantile) clnumber(5) ///
    fcolor(RdBu) ///
    ocolor(none) ///
    title("Variazione mortalità 75+ per comune in Sardegna (2002–2018)", size(medsmall)) ///
    legend( ///
        position(4) ///
        ring(0) ///
        region(lcolor(none)) ///
        title("Δ tasso per 10.000 (75+)", size(small)) ///
        size(small) ///
    )


