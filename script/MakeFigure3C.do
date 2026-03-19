use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10

 gen logyear= log(realincome_year)
  	
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 replace bt15_20_10 = 0
 
 *（edu_r == 1）
reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if edu == 1, absorb($fe) cluster(citycode) 
est store Compulsory_education

*edu_r == 2）
reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if edu == 2 , absorb($fe) cluster(citycode) 
est store Secondary_education

*（edu_r == 3）
reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if edu == 3, absorb($fe) cluster(citycode) 
est store Higher_education

clear
input str10 temp_bin estimate_compulsory se_compulsory estimate_secondary se_secondary estimate_higher se_higher
"≤5℃"     0.00819 0.00402  0.00998  0.00581  -0.00752  0.00807  
"5-10℃"   0.00735 0.00307  0.01633  0.00482  0.00724  0.00622  
"10-15℃"  0.00602 0.00295  0.00517 0.00428  0.00130  0.00566
"15-20℃"  0  0        0  0        0  0        
"20-25℃"  0.00437 0.00234  0.00412 0.00342  0.00150  0.00529
"≥25℃"    0.00757 0.00292  0.01059 0.00428  0.00535  0.00567
end

gen x = _n

gen min95_compulsory = estimate_compulsory - 1.96 * se_compulsory
gen max95_compulsory = estimate_compulsory + 1.96 * se_compulsory
gen min95_secondary = estimate_secondary - 1.96 * se_secondary
gen max95_secondary = estimate_secondary + 1.96 * se_secondary
gen min95_higher = estimate_higher - 1.96 * se_higher
gen max95_higher = estimate_higher + 1.96 * se_higher

local ref_x = 4
local ref_compulsory = estimate_compulsory[`ref_x']
foreach v in estimate_compulsory min95_compulsory max95_compulsory {
    replace `v' = `v' - `ref_compulsory'
}
local ref_secondary = estimate_secondary[`ref_x']
foreach v in estimate_secondary min95_secondary max95_secondary {
    replace `v' = `v' - `ref_secondary'
}
local ref_higher = estimate_higher[`ref_x']
foreach v in estimate_higher min95_higher max95_higher {
    replace `v' = `v' - `ref_higher'
}

replace estimate_compulsory = 0 if x == `ref_x'
replace min95_compulsory = -1.96 * se_compulsory[`ref_x'] if x == `ref_x'
replace max95_compulsory = 1.96 * se_compulsory[`ref_x'] if x == `ref_x'
replace estimate_secondary = 0 if x == `ref_x'
replace min95_secondary = -1.96 * se_secondary[`ref_x'] if x == `ref_x'
replace max95_secondary = 1.96 * se_secondary[`ref_x'] if x == `ref_x'
replace estimate_higher = 0 if x == `ref_x'
replace min95_higher = -1.96 * se_higher[`ref_x'] if x == `ref_x'
replace max95_higher = 1.96 * se_higher[`ref_x'] if x == `ref_x'

graph twoway ///
    (rarea min95_compulsory max95_compulsory x, fcolor("30 144 255%15") lcolor("30 144 255%0") lwidth(0.5)) ///
    (rarea min95_secondary max95_secondary x, fcolor("220 20 60%15") lcolor("220 20 60%0") lwidth(0.5)) ///
    (rarea min95_higher max95_higher x, fcolor("34 139 34%15") lcolor("34 139 34%0") lwidth(0.5)) ///
    (line estimate_compulsory x, lcolor("0 0 205%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_secondary x, lcolor("178 34 34%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_higher x, lcolor("0 100 0%50") lwidth(0.6) lpattern(dash)) ///
    (scatter estimate_compulsory x, mcolor("0 0 205%50") msize(0.8) msymbol(O_hollow) mlwidth(0.8)) ///
    (scatter estimate_secondary x, mcolor("178 34 34%50") msize(0.8) msymbol(D_hollow) mlwidth(0.8)) ///
    (scatter estimate_higher x, mcolor("0 100 0%50") msize(0.8) msymbol(T_hollow) mlwidth(0.8)) ///
    , ///
    xlabel(1 "≤5℃" 2 "5-10℃" 3 "10-15℃" 4 "15-20℃" 5 "20-25℃" 6 "≥25℃", labsize(3.7) noticks) ///
    ylabel(-0.03 "-0.03" -0.02 "-0.02" -0.01 "-0.01" 0 "0" 0.01 "0.01" 0.02 "0.02" 0.03 "0.03" 0.04 "0.04", ///
       labsize(3.4) nogrid glcolor(gs14) glwidth(0.2)) ///
    yline(0, lcolor(black) lpattern(dot) lwidth(0.5)) ///
    xtitle("Temperature Bins", size(medium) margin(small)) ///
    ytitle("Coefficient Estimate (95% CI)", size(medium)) ///
    legend(order(7 "Primary Education" 8 "Secondary Education" 9 "Tertiary Education" ///
                 1 "Primary Education 95% CI" 2 "Secondary Education 95% CI" 3 "Tertiary Education 95% CI") ///
           cols(2) size(small) symxsize(*0.5) keygap(*0.3)) ///
    graphregion(color(white) margin(large)) ///
    plotregion(margin(zero)) ///
    xsize(10) ysize(7) ///
    xscale(range(0.7 6.3))
#delimit cr

graph export "C:\Users\86182\Desktop\Figure3C.png", replace width(6000) height(4200)