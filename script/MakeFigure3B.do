
 use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10

 gen logyear= log(realincome_year)
  	
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 replace bt15_20_10 = 0
 
 *Figure3_B
 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if gender == 1, absorb($fe) cluster(citycode) 
 est store Male
 
 reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry if gender == 0, absorb($fe) cluster(citycode) 
 est store Female
 
 * Clear existing data and create the dataset
 clear
 input str10 temp_bin estimate_male se_male estimate_female se_female
"≤5℃"     0.00672 0.00361  0.01239  0.00490
"5-10℃"   0.00677 0.00259  0.01129  0.00366
"10-15℃"  0.00445  0.00250  0.00698 0.00341
"15-20℃"  0  0  0 0
"20-25℃"  0.00497  0.00191  0.00531 0.00271
"≥25℃"     0.00716 0.00242  0.00838 0.00351
 end

* Create x variable
 gen x = _n

* Calculate confidence intervals
 gen min95_male = estimate_male - 1.96 * se_male
 gen max95_male = estimate_male + 1.96 * se_male
 gen min95_female = estimate_female - 1.96 * se_female
 gen max95_female = estimate_female + 1.96 * se_female

* Set 15-20℃ as reference group (x=4)
 local ref_x = 4
 local ref_male = estimate_male[`ref_x']
 local ref_female = estimate_female[`ref_x']

 foreach v in estimate_male min95_male max95_male {
    replace `v' = `v' - `ref_male'
}

 foreach v in estimate_female min95_female max95_female {
    replace `v' = `v' - `ref_female'
}

* Set reference group to zero and adjust CI
 replace estimate_male = 0 if x == `ref_x'
 replace min95_male = -1.96 * se_male[`ref_x'] if x == `ref_x'
 replace max95_male = 1.96 * se_male[`ref_x'] if x == `ref_x'

 replace estimate_female = 0 if x == `ref_x'
 replace min95_female = -1.96 * se_female[`ref_x'] if x == `ref_x'
 replace max95_female = 1.96 * se_female[`ref_x'] if x == `ref_x'

* Create the plot
 graph twoway ///
    (rarea min95_male max95_male x, fcolor("30 144 255%15") lcolor("30 144 255%0") lwidth(0.5)) ///
    (rarea min95_female max95_female x, fcolor("220 20 60%15") lcolor("220 20 60%0") lwidth(0.5)) ///
    (line estimate_male x, lcolor("0 0 205%50") lwidth(0.6) lpattern(dash)) ///
    (line estimate_female x, lcolor("178 34 34%50") lwidth(0.6) lpattern(dash)) ///
    (scatter estimate_male x, mcolor("0 0 205%50") msize(0.8) msymbol(O_hollow) mlwidth(0.8)) ///
    (scatter estimate_female x, mcolor("178 34 34%50") msize(0.8) msymbol(D_hollow) mlwidth(0.8)) ///
    , ///
    xlabel(1 "≤5℃" 2 "5-10℃" 3 "10-15℃" 4 "15-20℃" 5 "20-25℃" 6 "≥25℃", labsize(3.7) noticks) ///
    ylabel(-0.01 "-0.01" 0 "0" 0.01 "0.01" 0.02 "0.02" 0.03 "0.03" 0.04 "0.04", ///
       labsize(3.5) nogrid glcolor(gs14) glwidth(0.2)) ///
    yline(0, lcolor(black) lpattern(dot) lwidth(0.5)) ///
    xtitle("Temperature Bins", size(medium) margin(medium)) ///
    ytitle("Coefficient Estimate (95% CI)", size(medium)) ///
    legend(order(5 "Male" 6 "Female" ///
                 1 "Male 95% CI" 2 "Female 95% CI") ///
           cols(4) size(small) symxsize(*0.5) keygap(*0.3)) ///
    graphregion(color(white) margin(large)) ///
    plotregion(margin(zero)) ///
    xsize(10) ysize(7) ///
    xscale(range(0.7 6.3))
#delimit cr

* Save the graph in high quality
graph export "C:\Users\86182\Desktop\Figure3_B.png", replace width(6000) height(4200)