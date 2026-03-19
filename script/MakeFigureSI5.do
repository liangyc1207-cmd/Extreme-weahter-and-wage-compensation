use "C:\Users\86182\Desktop\replication\combined.dta" , clear
 
 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10
 gen logyear= log(realincome_year)
 replace bt15_20_10 = 0
 
 gen realincome_year_1 = income_year_tr / (exp(hdfe) ^ 0.171)
 gen realincome_year_2 = income_year_tr / (exp(hdfe) ^ 0.162)
 gen realincome_year_3 = income_year_tr / (exp(hdfe) ^ 0.11)	
 gen logyear_1 = log(realincome_year_1)
 gen logyear_2 = log(realincome_year_2)
 gen logyear_3 = log(realincome_year_3)
 
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
 
 * baseline
reghdfe logyear $temp6 $ctrl, absorb($fe) cluster(citycode) 
est store baseline

 *Add Extra City-level Controls
	
	reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry GDP_capital GDP_rate_2 GDP_rate_3, absorb($fe) cluster(citycode) 
	est store add_city_control

 *Extra City-level Amenity Controls
	
	reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry doctor book greenground , absorb($fe) cluster(citycode) 
	est store add_amedity_control
	
 *Extra City-level Pollution Emission Controls
 
	reghdfe logyear $temp6 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry industrywater so2 dust, absorb($fe) cluster(citycode)
	est store add_emission_control
	
 *theta = 0.171
 reghdfe logyear_1 $temp6 $ctrl, absorb($fe) cluster(citycode) 
 est store Theta_171
	
 *theta = 0.162	
 reghdfe logyear_2 $temp6 $ctrl, absorb($fe) cluster(citycode) 
 est store Theta_162
	
 *theta = 0.11
 reghdfe logyear_3 $temp6 $ctrl, absorb($fe) cluster(citycode) 
 est store Theta_11
 
 * =========================
* 正确的 cluster 自由度
* =========================
local G = e(N_clust)
local dfc = `G' - 1
di "Cluster 数 = `G'"
di "正确自由度 = `dfc'"

* =========================
* 抽系数为长表
* =========================
preserve
clear
set obs 42   // 6 个温度箱 × 7 个模型

gen model = ""
gen pos = .
gen coef = .
gen se = .

local models "baseline add_city_control add_amedity_control add_emission_control Theta_171 Theta_162 Theta_11"
local temps  "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"

local i = 0
foreach m in `models' {
    estimates restore `m'
    local p = 0
    foreach v in `temps' {
        local ++i
        local ++p
        replace model = "`m'" in `i'
        replace pos   = `p' in `i'
        replace coef  = _b[`v'] in `i'
        replace se    = _se[`v'] in `i'
    }
}

* =========================
* 算 95% & 90% CI（cluster df）
* =========================
gen ci95_l = coef - invttail(`dfc',0.025)*se
gen ci95_u = coef + invttail(`dfc',0.025)*se

gen ci90_l = coef - invttail(`dfc',0.05)*se
gen ci90_u = coef + invttail(`dfc',0.05)*se

* =========================
* 横向偏移（7 个模型）
* =========================
gen x = pos
replace x = pos - 0.36 if model=="baseline"
replace x = pos - 0.24 if model=="add_city_control"
replace x = pos - 0.12 if model=="add_amedity_control"
replace x = pos        if model=="add_emission_control"
replace x = pos + 0.12 if model=="Theta_171"
replace x = pos + 0.24 if model=="Theta_162"
replace x = pos + 0.36 if model=="Theta_11"

* =========================
* twoway 双层 CI 图
* =========================
loc mycolor = "0 102 204"

twoway ///
 (rspike ci95_u ci95_l x if model=="baseline", lc(cranberry%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="baseline", lc(cranberry%80) lw(0.7)) ///
 (scatter coef x if model=="baseline", mc(cranberry%80) ms(O) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="add_city_control", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="add_city_control", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="add_city_control", mc(eltgreen) ms(D) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="add_amedity_control", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="add_amedity_control", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="add_amedity_control", mc(eltgreen) ms(T) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="add_emission_control", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="add_emission_control", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="add_emission_control", mc(eltgreen) ms(S) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="Theta_171", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="Theta_171", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="Theta_171", mc(eltgreen) ms(square) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="Theta_162", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="Theta_162", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="Theta_162", mc(eltgreen) ms(square_hollow) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="Theta_11", lc(eltgreen%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="Theta_11", lc(eltgreen) lw(0.7)) ///
 (scatter coef x if model=="Theta_11", mc(eltgreen) ms(plus) msize(1.2)) ///
 , yline(0,lp(solid) lcolor(black)) ///
 graphregion(color(white)) ///
 ytitle("Estimated coefficients") ///
 xtitle("Temperature bins", margin(top=3)) ///
 xlabel(1 "<5℃" 2 "5 - 10℃" 3 "10 - 15℃" 4 "15 - 20℃" 5 "20 - 25℃" 6 ">25℃", nogrid) ///
 xscale(range(0.5 6.5)) ///
 ylabel(-0.005 0 0.005 0.01 0.015 0.02 0.025,nogrid) ///
 xline(1.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 xline(2.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 xline(3.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 xline(4.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 xline(5.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 legend( order(3  "Baseline Estimate" ///
               6  "Extra City-level Controls" ///
               9  "Extra City-level Amenity Controls" ///
               12 "Extra City-level Pollution Controls" ///
               15 "θ = 0.171" ///
               18 "θ = 0.162" ///
               21 "θ = 0.11") ///
        cols(3) size(vsmall))

graph export "C:\Users\86182\Desktop\FigureSI5_twoway.png", replace width(3200) height(1900)

restore
