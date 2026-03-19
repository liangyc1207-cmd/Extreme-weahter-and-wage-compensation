 use "C:\Users\86182\Desktop\replication\combined.dta" , clear
 
 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10
 gen logyear= log(realincome_year)
 replace bt15_20_10 = 0
 
 global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
 global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
 global fe i.province#i.year county district
	
 reghdfe logyear $temp6 $ctrl , absorb($fe) cluster(citycode) 
est store baseline
	
 reghdfe logyear $temp6 $ctrl if citycode != 110000 & citycode != 310000 &citycode != 440100 &citycode != 440300 &citycode != 500000 , absorb($fe) cluster(citycode) 
 est store exclude_large_cities
	
 reghdfe logyear $temp6 $ctrl if citycode != 110000 , absorb($fe) cluster(citycode)
 est store exclude_beijing
	
 reghdfe logyear $temp6 $ctrl if citycode != 310000 , absorb($fe) cluster(citycode) 
 est store exclude_shanghai

 reghdfe logyear $temp6 $ctrl if citycode != 440100 , absorb($fe) cluster(citycode)
 est store exclude_guangzhou
	
 reghdfe logyear $temp6 $ctrl if citycode != 440300 , absorb($fe) cluster(citycode)
 est store exclude_shenzhen
	
 reghdfe logyear $temp6 $ctrl if citycode != 500000 , absorb($fe) cluster(citycode)
 est store exclude_chongqing
	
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

local models "baseline exclude_large_cities exclude_beijing exclude_shanghai exclude_guangzhou exclude_shenzhen exclude_chongqing"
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
replace x = pos - 0.24 if model=="exclude_large_cities"
replace x = pos - 0.12 if model=="exclude_beijing"
replace x = pos        if model=="exclude_shanghai"
replace x = pos + 0.12 if model=="exclude_guangzhou"
replace x = pos + 0.24 if model=="exclude_shenzhen"
replace x = pos + 0.36 if model=="exclude_chongqing"

* =========================
* twoway 双层 CI 图
* =========================
loc mycolor = "0 102 204"

twoway ///
 (rspike ci95_u ci95_l x if model=="baseline", lc(cranberry%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="baseline", lc(cranberry%80) lw(0.7)) ///
 (scatter coef x if model=="baseline", mc(cranberry%80) ms(O) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_large_cities", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_large_cities", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_large_cities", mc(navy%70) ms(D) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_beijing", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_beijing", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_beijing", mc(navy%70) ms(D_hollow) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_shanghai", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_shanghai", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_shanghai", mc(navy%70) ms(circle_hollow) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_guangzhou", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_guangzhou", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_guangzhou", mc(navy%70) ms(square) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_shenzhen", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_shenzhen", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_shenzhen", mc(navy%70) ms(square_hollow) msize(1.1)) ///
 ///
 (rspike ci95_u ci95_l x if model=="exclude_chongqing", lc(navy%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="exclude_chongqing", lc(navy%70) lw(0.7)) ///
 (scatter coef x if model=="exclude_chongqing", mc(navy%70) ms(plus) msize(1.2)) ///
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
               6  "Exclude Large Cities" ///
               9  "Exclude Beijing" ///
               12 "Exclude Shanghai" ///
               15 "Exclude Guangzhou" ///
               18 "Exclude Shenzhen" ///
               21 "Exclude Chongqing") ///
        cols(4) size(vsmall))

graph export "C:\Users\86182\Desktop\FigureSI6_twoway.png", replace width(3200) height(1900)

restore
