* 1. Pulizia e caricamento directory 
clear all
* Directory aggiornata
use "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità/db_mortalità.dta", clear

* 2. Creazione della variabile decessi Over 75

* Aggregazione regionale
collapse (sum) total_m pop pop75plus, by(codreg year)

* 3. Creazione del Tasso di Mortalità specifico per Over 75
* (Nota: uso total_m su pop75plus se i decessi sono riferiti a quella fascia, 
* altrimenti usiamo il tasso di mortalità generale pesato per i 75+)
gen m_rate_75 = (total_m / pop75plus) * 10000
label var m_rate_75 "Tasso mortalità Over 75 (x 10.000 ab.)"

* 4. Setup Panel
xtset codreg year

* 5. Definizione variabili Event Study (Sun & Abraham)
gen treat_year = 2006 if codreg == 200
bysort codreg: egen first_treat = min(treat_year)
gen never_treated = (first_treat == .)
gen ry = year - first_treat

* Binning -5 e +5
gen g_5b = ry <= -5
forvalues k = 4(-1)2 {
    gen g_`k' = ry == -`k'
}
forvalues k = 0/4 {
    gen g`k' = ry == `k'
}
gen g5b = ry >= 5

* 6. Regressione e salvataggio stime
eventstudyinteract m_rate_75 g_5b g_4-g_2 g0-g4 g5b, cohort(first_treat) control_cohort(never_treated) absorb(i.codreg i.year) vce(cluster codreg)

* 7. Estrazione per grafico
matrix C = e(b_iw)
mata st_matrix("A", sqrt(diagonal(st_matrix("e(V_iw)"))))
matrix C = C \ A'

* 8. Grafico
coefplot matrix(C[1]), vertical se(C[2]) ///
    xline(4.5, lcolor(gs11) lpattern(longdash)) yline(0) ///
    title("Impatto Piano di Rientro: Mortalità Over 75", size(small)) ///
    ytitle("Variazione Tasso Mortalità Over 75") ///
    connect(line) graphregion(color(white))
