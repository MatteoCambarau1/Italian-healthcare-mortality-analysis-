clear all
set more off
set matsize 1000  /* Aumentato per gestire la mole di dati comunali */

* ==============================================================================
* 1. PREPARAZIONE DEI DATI 
* ==============================================================================

* Caricamento dati accessibilità
use "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità/doctors_and_beds_endowment_all.dta", clear

rename postilettoutilizzati_20_min letti_20
rename medici_20_min medici_20

* Pulizia duplicati prima del merge
duplicates drop codcom year, force
tempfile temp_access
save "`temp_access'"

* Caricamento database mortalità
use "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità/db_mortalità.dta", clear
destring codcom, replace

* Merge 1:1 (rimaniamo a livello di singolo comune)
merge 1:1 codcom year using "`temp_access'"
keep if _merge == 3
drop _merge

* ==============================================================================
* 2. CREAZIONE INDICATORI E SETTAGGIO PANEL
* ==============================================================================

* Calcolo tassi per 10.000 abitanti (livello comunale)
gen bed_rate_20 = (letti_20 / pop) * 10000
gen doc_rate_20 = (medici_20 / pop) * 10000

label var bed_rate_20 "Posti letto entro 20 min (x 10.000 ab.)"
label var doc_rate_20 "Medici entro 20 min (x 10.000 ab.)"

* Impostiamo il panel sui comuni
xtset codcom year

* ==============================================================================
* 3. DEFINIZIONE COORTI E RELATIVE TIME (LIVELLO REGIONALE)
* ==============================================================================

gen treat_year = .
replace treat_year = 2007 if inlist(codreg, 70, 120, 130, 140, 150, 190, 200)
replace treat_year = 2009 if codreg == 180 
replace treat_year = 2010 if codreg == 160 

bysort codcom: egen first_treat = min(treat_year)
gen never_treated = (first_treat == .)
gen ry = year - first_treat

* Generazione Lead e Lag (Binned) - Finestra -5 a +5
gen g_5b = (ry <= -5 & never_treated == 0)
forvalues k = 4(-1)2 {
    gen g_`k' = (ry == -`k' & never_treated == 0)
}
forvalues k = 0/4 {
    gen g`k' = (ry == `k' & never_treated == 0)
}
gen g5b = (ry >= 5 & never_treated == 0)

foreach v of varlist g_5b-g5b {
    replace `v' = 0 if `v' == .
}

* ==============================================================================
* 4. ESECUZIONE EVENT STUDY INTERACT (ESTIMATORE SUN & ABRAHAM)
* ==============================================================================

* --- ANALISI POSTI LETTO ---
eventstudyinteract bed_rate_20 g_5b g_4-g_2 g0-g4 g5b, ///
    cohort(first_treat) control_cohort(never_treated) absorb(i.codcom i.year) vce(cluster codreg)

matrix C = e(b_iw)
mata st_matrix("A", sqrt(diagonal(st_matrix("e(V_iw)"))))
matrix C = C \ A'

coefplot matrix(C[1]), vertical se(C[2]) ///
    xline(4.5, lcolor(gs12) lpattern(dash)) yline(0) ///
    title("Effetto Piano di Rientro: Posti Letto in 20 minuti", size(medium)) ///
    ytitle("Variazione Posti Letto x 10.000 ab.") ///
    xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4") ///
    connect(line) graphregion(color(white)) name(g_letti_com, replace)

* --- ANALISI MEDICI ---
eventstudyinteract doc_rate_20 g_5b g_4-g_2 g0-g4 g5b, ///
    cohort(first_treat) control_cohort(never_treated) absorb(i.codcom i.year) vce(cluster codreg)

matrix M = e(b_iw)
mata st_matrix("Am", sqrt(diagonal(st_matrix("e(V_iw)"))))
matrix M = M \ Am'

coefplot matrix(M[1]), vertical se(M[2]) ///
    xline(4.5, lcolor(gs12) lpattern(dash)) yline(0) ///
    title("Effetto Piano di Rientro: Medici in 20 minuti", size(medium)) ///
    ytitle("Variazione Medici x 10.000 ab.") ///
    xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4") ///
    connect(line) graphregion(color(white)) name(g_medici_com, replace)

* Pulizia automatica della directory 
capture erase "temp_access.dta"
