********************************************************************************
* PROGETTO SANITA' – SARDEGNA 
********************************************************************************

clear all
set more off

* 1. SET-UP DIRECTORY E DATASET
cd "/Users/matteocambarau/Documents/UniCA/DSBAI/Economia delle Tecnologia dell'Informazione/Progetto_Sanità"
use "db_mortalità.dta", clear

* Filtro Sardegna
keep if codreg == 200

* ------------------------------------------------------------------------------
* PARTE 1: MORTALITA' TOTALE E PER SESSO
* ------------------------------------------------------------------------------

* Calcolo decessi totali e tassi
capture drop dec_tot mort_tot_10000
egen dec_tot = rowtotal(dec_M* dec_F*)
gen mort_tot_10000 = (dec_tot / pop) * 10000

* Calcolo per sesso
capture drop dec_m_tot dec_f_tot mort_m_10000 mort_f_10000
egen dec_m_tot = rowtotal(dec_M*)
egen dec_f_tot = rowtotal(dec_F*)
gen mort_m_10000 = (dec_m_tot / popm) * 10000
gen mort_f_10000 = (dec_f_tot / popf) * 10000

* ------------------------------------------------------------------------------
* PARTE 2: STEP 4 - PANEL PER FASCE D'ETA' (Normalizzato 10.000 ab.)
* ------------------------------------------------------------------------------

* Aggregazione decessi per fascia
capture drop dec_114 dec_1549 dec_5064 dec_75plus
egen dec_114 = rowtotal(eta_decessi_*t1 eta_decessi_*t2 eta_decessi_*t3)
egen dec_1549 = rowtotal(eta_decessi_*t4 eta_decessi_*t5 eta_decessi_*t6 eta_decessi_*t7 eta_decessi_*t8 eta_decessi_*t9 eta_decessi_*t10)
egen dec_5064 = rowtotal(eta_decessi_*t11 eta_decessi_*t12 eta_decessi_*t13)
egen dec_75plus = rowtotal(eta_decessi_*t16 eta_decessi_*t17 eta_decessi_*t18)

* Calcolo tassi per 10.000 abitanti
capture drop mort_114 mort_1549 mort_5064 mort_75plus
gen mort_114 = (dec_114 / pop114) * 10000
gen mort_1549 = (dec_1549 / pop1549) * 10000
gen mort_5064 = (dec_5064 / pop5064) * 10000
gen mort_75plus = (dec_75plus / pop75plus) * 10000

preserve
    * Aggregazione: Media per i giovani (per evitare linea piatta), Mediana per gli altri
    collapse (mean) mort_114 (p50) mort_1549 mort_5064 mort_75plus, by(year)

    * Generazione dei 4 grafici (Comandi su riga singola per evitare errori)
    twoway (line mort_114 year, sort lcolor(blue) lwidth(medthick)), title("1-14 anni (Media)") ytitle("Tasso per 10.000 ab.") name(g1, replace) nodraw
    twoway (line mort_1549 year, sort lcolor(green) lwidth(medthick)), title("15-49 anni (Mediana)") ytitle("Tasso per 10.000 ab.") name(g2, replace) nodraw
    twoway (line mort_5064 year, sort lcolor(orange) lwidth(medthick)), title("50-64 anni (Mediana)") ytitle("Tasso per 10.000 ab.") name(g3, replace) nodraw
    twoway (line mort_75plus year, sort lcolor(red) lwidth(medthick)), title("75+ anni (Mediana)") ytitle("Tasso per 10.000 ab.") name(g4, replace) nodraw

    * Combinazione finale in un'unica immagine
    graph combine g1 g2 g3 g4, cols(2) rows(2) title("Mortalità in Sardegna per fasce d'età (2002-2018)") note("Dati normalizzati per 10.000 abitanti") name(panel_eta_final, replace)

    * Esportazione (pulizia directory attiva)
    graph export "mortalita_panel_10k_sardegna.png", replace
    graph drop g1 g2 g3 g4
restore

* ------------------------------------------------------------------------------
* PARTE 3: STEP 5 - DIFFERENZE TRA ASL (Boxplot)
* ------------------------------------------------------------------------------

preserve
    * Solo ASL territoriali (escludo AOU)
    keep if inlist(codasl_old, 200101,200102,200103,200104,200105,200106,200107,200108)

    collapse (p50) mort_tot_10000, by(codasl_old year)

    label define asl_sard_lbl 200101 "Cagliari" 200102 "Sassari" 200103 "Nuoro" 200104 "Oristano" 200105 "Sanluri" 200106 "Carbonia" 200107 "Lanusei" 200108 "Olbia", replace
    label values codasl_old asl_sard_lbl

    graph box mort_tot_10000, over(codasl_old, label(angle(45) size(small))) ytitle("Mediana mortalità per 10.000 ab.") title("Mortalità per ASL - Sardegna (2002-2018)") name(box_asl_sard, replace)
    
    graph export "boxplot_mortalita_asl.png", replace
restore

* Fine del do-file

********************************************************************************
* STEP 4 — Analisi Mortalità: Grafico Unico 
********************************************************************************

* 1. Pulizia preventiva
capture drop dec_114 dec_1549 dec_5064 dec_75plus
capture drop mort_114 mort_1549 mort_5064 mort_75plus
graph drop _all

* 2. Aggregazione Decessi
egen dec_114 = rowtotal(eta_decessi_*t1 eta_decessi_*t2 eta_decessi_*t3)
egen dec_1549 = rowtotal(eta_decessi_*t4 eta_decessi_*t5 eta_decessi_*t6 eta_decessi_*t7 eta_decessi_*t8 eta_decessi_*t9 eta_decessi_*t10)
egen dec_5064 = rowtotal(eta_decessi_*t11 eta_decessi_*t12 eta_decessi_*t13)
egen dec_75plus = rowtotal(eta_decessi_*t16 eta_decessi_*t17 eta_decessi_*t18)

* 3. Calcolo dei Tassi per 10.000 abitanti
gen mort_114 = (dec_114 / pop114) * 10000
gen mort_1549 = (dec_1549 / pop1549) * 10000
gen mort_5064 = (dec_5064 / pop5064) * 10000
gen mort_75plus = (dec_75plus / pop75plus) * 10000

* 4. Elaborazione dati
preserve
    collapse (mean) mort_114 (p50) mort_1549 mort_5064 mort_75plus, by(year)

    * --- IMMAGINE 1: GRAFICO UNICO (Confronto livelli) ---
    twoway (line mort_114 year, sort lwidth(medthick)) ///
           (line mort_1549 year, sort lwidth(medthick)) ///
           (line mort_5064 year, sort lwidth(medthick)) ///
           (line mort_75plus year, sort lwidth(medthick)), ///
           legend(order(1 "1-14" 2 "15-49" 3 "50-64" 4 "75+") position(3) ring(0)) ///
           title("Mortalità in Sardegna per fasce d'età (Confronto)") ///
           ytitle("Tasso per 10.000 ab.") xtitle("Anno") name(gr_unico, replace)
    
    graph export "mortalita_grafico_unico.png", replace
