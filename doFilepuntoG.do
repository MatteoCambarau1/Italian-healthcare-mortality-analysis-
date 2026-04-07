clear all
set more off

* Caricamento database mortalità (Livello Comunale)
use "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità/db_mortalità.dta", clear
destring codcom, replace

* ==============================================================================
* 1. PREPARAZIONE VARIABILI (NON AGGREGATE)
* ==============================================================================

* Calcolo tassi per 10.000 abitanti a livello comunale
gen rate_tot = (total_m / pop) * 10000
gen rate_75  = (total_m / pop75plus) * 10000 

label var rate_tot "Tasso mortalità Totale (x 10k ab.)"
label var rate_75  "Tasso mortalità Over 75 (x 10k ab.)"

* Impostiamo il panel sui comuni
xtset codcom year

* ==============================================================================
* 2. SETUP EVENT STUDY (DEFINIZIONE TRATTAMENTO)
* ==============================================================================

gen treat_year = .
* Coorte 2007 (Principali regioni PdR)
replace treat_year = 2007 if inlist(codreg, 70, 120, 130, 140, 150, 190, 200) 
* Coorti successive
replace treat_year = 2009 if codreg == 180 
replace treat_year = 2010 if codreg == 160 

bysort codcom: egen first_treat = min(treat_year)
gen never_treated = (first_treat == .)
gen ry = year - first_treat

* Generazione Lead e Lag (Binned)
gen g_5b = (ry <= -5 & never_treated == 0)
forvalues k = 4(-1)2 {
    gen g_`k' = (ry == -`k' & never_treated == 0)
}
forvalues k = 0/4 {
    gen g`k' = (ry == `k' & never_treated == 0)
}
gen g5b = (ry >= 5 & never_treated == 0)

* Pulizia missing
foreach v of varlist g_5b-g5b {
    replace `v' = 0 if `v' == .
}

* ==============================================================================
* 3. ANALISI 1: MORTALITÀ TOTALE (COMUNALE)
* ==============================================================================
* Nota: Usiamo absorb(i.codcom) per catturare i fixed effects comunali
eventstudyinteract rate_tot g_5b g_4-g_2 g0-g4 g5b, ///
    cohort(first_treat) control_cohort(never_treated) absorb(i.codcom i.year) vce(cluster codreg)

matrix C_tot = e(b_iw)
mata st_matrix("A_tot", sqrt(diagonal(st_matrix("e(V_iw)"))))
matrix C_tot = C_tot \ A_tot'

coefplot matrix(C_tot[1]), vertical se(C_tot[2]) ///
    xline(4.5, lcolor(gs11) lpattern(longdash)) yline(0) ///
    title("Impatto PdR: Mortalità Totale ", size(medium)) ///
    ytitle("Variazione Tasso (x 10.000 ab.)") ///
    ylabel(, grid) xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4") ///
    connect(line) graphregion(color(white)) name(g_mortalita_tot_com, replace)

* ==============================================================================
* 4. ANALISI 2: MORTALITÀ OVER 75 (COMUNALE)
* ==============================================================================
eventstudyinteract rate_75 g_5b g_4-g_2 g0-g4 g5b, ///
    cohort(first_treat) control_cohort(never_treated) absorb(i.codcom i.year) vce(cluster codreg)

matrix C_75 = e(b_iw)
mata st_matrix("A_75", sqrt(diagonal(st_matrix("e(V_iw)"))))
matrix C_75 = C_75 \ A_75'

coefplot matrix(C_75[1]), vertical se(C_75[2]) ///
    xline(4.5, lcolor(gs11) lpattern(longdash)) yline(0) ///
    title("Impatto PdR: Mortalità Over 75 ", size(medium)) ///
    ytitle("Variazione Tasso (x 10.000 ab.)") ///
    ylabel(, grid) xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4") ///
    connect(line) graphregion(color(white)) name(g_mortalita_75_com, replace)

* Pulizia automatica della directory
capture erase "temp_access.dta"
