use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10

 gen logyear= log(realincome_year)
  	
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 replace bt15_20_10 = 0
 
 * （age < 45）
 reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if age < 45, absorb($fe) cluster(citycode) 
 est store Youth

 *（age > 44 & age < 60）
 reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if age > 44 & age < 60, absorb($fe) cluster(citycode) 
 est store Middle_age

 * （age > 59）
 reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if age > 59, absorb($fe) cluster(citycode)  
 est store Elderly

clear
input str10 temp_bin estimate_youth se_youth estimate_middle se_middle estimate_elderly se_elderly
"≤5℃"     0.01227 0.00371  0.00679  0.00354  0.02064  0.00983  
"5-10℃"   0.01139 0.00215  0.00659  0.00313  0.01471  0.00681
"10-15℃"  0.00703 0.00220  0.00507  0.00279  0.01501  0.00716
"15-20℃"  0  0        0  0        0  0        
"20-25℃"  0.00555 0.00198  0.00160  0.00188  0.00566  0.00524
"≥25℃"    0.00896 0.00245  0.00435  0.00277  0.00044  0.00686
end

gen x = _n

gen min95_youth = estimate_youth - 1.96 * se_youth
gen max95_youth = estimate_youth + 1.96 * se_youth
gen min95_middle = estimate_middle - 1.96 * se_middle
gen max95_middle = estimate_middle + 1.96 * se_middle
gen min95_elderly = estimate_elderly - 1.96 * se_elderly
gen max95_elderly = estimate_elderly + 1.96 * se_elderly

local ref_x = 4
local ref_youth = estimate_youth[`ref_x']
foreach v in estimate_youth min95_youth max95_youth {
    replace `v' = `v' - `ref_youth'
}
local ref_middle = estimate_middle[`ref_x']
foreach v in estimate_middle min95_middle max95_middle {
    replace `v' = `v' - `ref_middle'
}
local ref_elderly = estimate_elderly[`ref_x']
foreach v in estimate_elderly min95_elderly max95_elderly {
    replace `v' = `v' - `ref_elderly'
}

replace estimate_youth = 0 if x == `ref_x'
replace min95_youth = -1.96 * se_youth[`ref_x'] if x == `ref_x'
replace max95_youth = 1.96 * se_youth[`ref_x'] if x == `ref_x'
replace estimate_middle = 0 if x == `ref_x'
replace min95_middle = -1.96 * se_middle[`ref_x'] if x == `ref_x'
replace max95_middle = 1.96 * se_middle[`ref_x'] if x == `ref_x'
replace estimate_elderly = 0 if x == `ref_x'
replace min95_elderly = -1.96 * se_elderly[`ref_x'] if x == `ref_x'
replace max95_elderly = 1.96 * se_elderly[`ref_x'] if x == `ref_x'

graph twoway ///
    (rarea min95_youth max95_youth x, fcolor("30 144 255%15") lcolor("30 144 255%0") lwidth(0.5)) ///
    (rarea min95_middle max95_middle x, fcolor("220 20 60%15") lcolor("220 20 60%0") lwidth(0.5)) ///
    (rarea min95_elderly max95_elderly x, fcolor("34 139 34%15") lcolor("34 139 34%0") lwidth(0.5)) ///
    (line estimate_youth x, lcolor("0 0 205%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_middle x, lcolor("178 34 34%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_elderly x, lcolor("0 100 0%50") lwidth(0.6) lpattern(dash)) ///
    (scatter estimate_youth x, mcolor("0 0 205%50") msize(0.8) msymbol(O_hollow) mlwidth(0.8)) ///
    (scatter estimate_middle x, mcolor("178 34 34%50") msize(0.8) msymbol(D_hollow) mlwidth(0.8)) ///
    (scatter estimate_elderly x, mcolor("0 100 0%50") msize(0.8) msymbol(T_hollow) mlwidth(0.8)) ///
    , ///
    xlabel(1 "≤5℃" 2 "5-10℃" 3 "10-15℃" 4 "15-20℃" 5 "20-25℃" 6 "≥25℃", labsize(3.7) noticks) ///
    ylabel(-0.02 "-0.02" -0.01 "-0.01" 0 "0" 0.01 "0.01" 0.02 "0.02" 0.03 "0.03" 0.04 "0.04" 0.05 "0.05", ///
       labsize(3.5) nogrid glcolor(gs14) glwidth(0.2)) ///
    yline(0, lcolor(black) lpattern(dot) lwidth(0.5)) ///
    xtitle("Temperature Bins", size(medium) margin(medium)) ///
    ytitle("Coefficient Estimate (95% CI)", size(medium)) ///
    legend(order(7 "Youth" 8 "Middle Age" 9 "Elderly" ///
                 1 "Youth 95% CI" 2 "Middle Age 95% CI" 3 "Elderly 95% CI") ///
           cols(3) size(small) symxsize(*0.5) keygap(*0.3)) ///
    graphregion(color(white) margin(large)) ///
    plotregion(margin(zero)) ///
    xsize(10) ysize(7) ///
    xscale(range(0.7 6.3))
#delimit cr

graph export "C:\Users\86182\Desktop\Figure3A.png", replace width(6000) height(4200)
 
 