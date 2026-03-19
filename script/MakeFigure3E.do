use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10

 gen logyear= log(realincome_year)
  	
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 replace bt15_20_10 = 0
 
 *hotward=1
 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if hotward == 1, absorb($fe) cluster(citycode) 
 est store Migration_hotter

 *hotward=0
 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if hotward == 0, absorb($fe) cluster(citycode)
 est store No_Migration_hotter

 clear
 input str10 temp_bin estimate_hot se_hot estimate_nonhot se_nonhot
"≤5℃"    -0.00747 0.0106  0.00860  0.00371  
"5-10℃"  -0.00601 0.00636  0.00930  0.00276 
"10-15℃"  -0.00834 0.00565  0.00603 0.00265
"15-20℃"  0  0  0 0
"20-25℃"  0.00339 0.00620  0.00471 0.00191
"≥25℃"    0.00671 0.00674  0.00724 0.00259
 end

 gen x = _n

 gen min95_hot = estimate_hot - 1.96 * se_hot
 gen max95_hot = estimate_hot + 1.96 * se_hot
 gen min95_nonhot = estimate_nonhot - 1.96 * se_nonhot
 gen max95_nonhot = estimate_nonhot + 1.96 * se_nonhot

 local ref_x = 4
 local ref_hot = estimate_hot[`ref_x']
 local ref_nonhot = estimate_nonhot[`ref_x']

 foreach v in estimate_hot min95_hot max95_hot {
    replace `v' = `v' - `ref_hot'
}

 foreach v in estimate_nonhot min95_nonhot max95_nonhot {
    replace `v' = `v' - `ref_nonhot'
}

 replace estimate_hot = 0 if x == `ref_x'
 replace min95_hot = -1.96 * se_hot[`ref_x'] if x == `ref_x'
 replace max95_hot = 1.96 * se_hot[`ref_x'] if x == `ref_x'

 replace estimate_nonhot = 0 if x == `ref_x'
 replace min95_nonhot = -1.96 * se_nonhot[`ref_x'] if x == `ref_x'
 replace max95_nonhot = 1.96 * se_nonhot[`ref_x'] if x == `ref_x'

 graph twoway ///
    (rarea min95_hot max95_hot x, fcolor("30 144 255%15") lcolor("30 144 255%0") lwidth(0.5)) ///
    (rarea min95_nonhot max95_nonhot x, fcolor("220 20 60%15") lcolor("220 20 60%0") lwidth(0.5)) ///
    (line estimate_hot x, lcolor("0 0 205%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_nonhot x, lcolor("178 34 34%50") lwidth(0.6) lpattern(dash)) ///
    (scatter estimate_hot x, mcolor("0 0 205%50") msize(0.8) msymbol(O_hollow) mlwidth(0.8)) ///
    (scatter estimate_nonhot x, mcolor("178 34 34%50") msize(0.8) msymbol(D_hollow) mlwidth(0.8)) ///
    , ///
    xlabel(1 "≤5℃" 2 "5-10℃" 3 "10-15℃" 4 "15-20℃" 5 "20-25℃" 6 "≥25℃", labsize(3.7) noticks) ///
    ylabel(-0.04 "-0.04" -0.03 "-0.03" -0.02 "-0.02" -0.01 "-0.01" 0 "0" 0.01 "0.01" 0.02 "0.02" 0.03 "0.03" 0.04 "0.04", ///
       labsize(3.2) nogrid glcolor(gs14) glwidth(0.2)) ///
    yline(0, lcolor(black) lpattern(dot) lwidth(0.5)) ///
    xtitle("Temperature Bins", size(medium) margin(small)) ///
    ytitle("Coefficient Estimate (95% CI)", size(medium)) ///
    legend(order(5 "Hotward Migrants" 6 "Non-hotward Migrants" ///
                 1 "Hotward Migrants 95% CI" 2 "Non-hotward Migrants 95% CI") ///
           cols(2) size(small) symxsize(*0.5) keygap(*0.3)) ///
    graphregion(color(white) margin(large)) ///
    plotregion(margin(zero)) ///
    xsize(10) ysize(7) ///
    xscale(range(0.7 6.3))
#delimit cr

graph export "C:\Users\86182\Desktop\Figure3E.png", replace width(6000) height(4200)
