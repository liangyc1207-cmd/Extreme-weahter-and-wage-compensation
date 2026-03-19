use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10

 gen logyear= log(realincome_year)
  	
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 replace bt15_20_10 = 0
 
 *coldward=1

 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if coldward == 1, absorb($fe) cluster(citycode) 
 est store Migration_colder

 *coldward=0

 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if coldward == 0, absorb($fe) cluster(citycode) 
 est store No_Migration_colder


clear
input str10 temp_bin estimate_cold se_cold estimate_noncold se_noncold
"≤5℃"     0.04095 0.01310  0.00800  0.00346  
"5-10℃"   0.03622 0.01125  0.00851  0.00244  
"10-15℃"  0.01784 0.00883  0.00530 0.00236
"15-20℃"  0  0  0 0
"20-25℃"  -0.01831 0.00618  0.00491 0.00194
"≥25℃"    -0.01002 0.01006  0.00784 0.00255
end

gen x = _n


gen min95_cold = estimate_cold - 1.96 * se_cold
gen max95_cold = estimate_cold + 1.96 * se_cold
gen min95_noncold = estimate_noncold - 1.96 * se_noncold
gen max95_noncold = estimate_noncold + 1.96 * se_noncold


local ref_x = 4
local ref_cold = estimate_cold[`ref_x']
local ref_noncold = estimate_noncold[`ref_x']

foreach v in estimate_cold min95_cold max95_cold {
    replace `v' = `v' - `ref_cold'
}

foreach v in estimate_noncold min95_noncold max95_noncold {
    replace `v' = `v' - `ref_noncold'
}

replace estimate_cold = 0 if x == `ref_x'
replace min95_cold = -1.96 * se_cold[`ref_x'] if x == `ref_x'
replace max95_cold = 1.96 * se_cold[`ref_x'] if x == `ref_x'

replace estimate_noncold = 0 if x == `ref_x'
replace min95_noncold = -1.96 * se_noncold[`ref_x'] if x == `ref_x'
replace max95_noncold = 1.96 * se_noncold[`ref_x'] if x == `ref_x'

graph twoway ///
    (rarea min95_cold max95_cold x, fcolor("30 144 255%15") lcolor("30 144 255%0") lwidth(0.5)) ///
    (rarea min95_noncold max95_noncold x, fcolor("220 20 60%15") lcolor("220 20 60%0") lwidth(0.5)) ///
    (line estimate_cold x, lcolor("0 0 205%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_noncold x, lcolor("178 34 34%50") lwidth(0.6) lpattern(dash)) ///
    (scatter estimate_cold x, mcolor("0 0 205%50") msize(0.8) msymbol(O_hollow) mlwidth(0.8)) ///
    (scatter estimate_noncold x, mcolor("178 34 34%50") msize(0.8) msymbol(D_hollow) mlwidth(0.8)) ///
    , ///
    xlabel(1 "≤5℃" 2 "5-10℃" 3 "10-15℃" 4 "15-20℃" 5 "20-25℃" 6 "≥25℃", labsize(3.7) noticks) ///
    ylabel(-0.05 "-0.05" -0.025 "-0.03" 0 "0" 0.025 "0.03" 0.05 "0.05" 0.075 "0.08" 0.1 "0.1", ///
       labsize(3.5) nogrid glcolor(gs14) glwidth(0.2)) ///
    yline(0, lcolor(black) lpattern(dot) lwidth(0.5)) ///
    xtitle("Temperature Bins", size(medium) margin(medium)) ///
    ytitle("Coefficient Estimate (95% CI)", size(medium)) ///
    legend(order(5 "Coldward Migrants" 6 "Non-coldward Migrants" ///
                 1 "Coldward Migrants 95% CI" 2 "Non-coldward Migrants 95% CI") ///
           cols(2) size(small) symxsize(*0.5) keygap(*0.3)) ///
    graphregion(color(white) margin(large)) ///
    plotregion(margin(zero)) ///
    xsize(10) ysize(7) ///
    xscale(range(0.7 6.3))
#delimit cr

graph export "C:\Users\86182\Desktop\Figure3D.png", replace width(6000) height(4200)