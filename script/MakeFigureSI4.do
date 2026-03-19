
 use "C:\Users\86182\Desktop\replication\combined.dta" , clear

 
* 构造温度分组
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear= log(realincome_year)
replace bt15_20_10 = 0
 
global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district
 
* =========================
* 跑回归
* =========================

* baseline
reghdfe logyear $temp6 $ctrl, absorb($fe) cluster(citycode) 
est store baseline

* FE1
global fe1 i.province#i.year citycode county district
reghdfe logyear $temp6 $ctrl, absorb($fe1) cluster(citycode) 
est store fe1

* FE2
global fe2 i.district#i.year city province
reghdfe logyear $temp6 $ctrl, absorb($fe2) cluster(citycode) 
est store fe2

* FE4
global fe4 i.district#i.year county citycode
reghdfe logyear $temp6 $ctrl, absorb($fe4) cluster(citycode)
est store fe4

* cluster county
reghdfe logyear $temp6 $ctrl, absorb($fe) cluster(county) 
est store cluster_county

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
set obs 30   // 6 个温度箱 × 5 个模型

gen model = ""
gen pos = .
gen coef = .
gen se = .

local models "baseline fe1 fe2 fe4 cluster_county"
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
* 横向偏移（避免模型重叠）
* =========================
gen x = pos
replace x = pos - 0.3 if model=="baseline"
replace x = pos - 0.15 if model=="fe1"
replace x = pos        if model=="fe2"
replace x = pos + 0.15 if model=="fe4"
replace x = pos + 0.3 if model=="cluster_county"

* =========================
* twoway 双层 CI 图
* =========================
loc mycolor = "0 102 204" //"167 203 226"
twoway ///
 (rspike ci95_u ci95_l x if model=="baseline", lc(cranberry%40) lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="baseline", lc(cranberry%80) lw(0.7)) ///
 (scatter coef x if model=="baseline", mc(cranberry%80) ms(O) msize(1.2)) ///
 (rspike ci95_u ci95_l x if model=="fe1", lc("`mycolor'%40") lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="fe1", lc("`mycolor'%80") lw(0.7)) ///
 (scatter coef x if model=="fe1", mc("`mycolor'%80") ms(D) msize(1.2)) ///
 (rspike ci95_u ci95_l x if model=="fe2", lc("`mycolor'%40") lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="fe2", lc("`mycolor'%80") lw(0.7)) ///
 (scatter coef x if model=="fe2", mc("`mycolor'%80") ms(T) msize(1.2)) ///
 (rspike ci95_u ci95_l x if model=="fe4", lc("`mycolor'%40") lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="fe4", lc("`mycolor'%80") lw(0.7)) ///
 (scatter coef x if model=="fe4", mc("`mycolor'%80") ms(S) msize(1.2)) ///
 (rspike ci95_u ci95_l x if model=="cluster_county", lc("`mycolor'%40") lw(0.7)) ///
 (rspike ci90_u ci90_l x if model=="cluster_county", lc("`mycolor'%80") lw(0.7)) ///
 (scatter coef x if model=="cluster_county", mc("`mycolor'%80") ms(X) msize(1.4)) ///
 , yline(0,lp(solid) lcolor(black)) ///
 graphregion(color(white)) ///
 ytitle("Estimated coefficients", margin(right=8)) ///
 xtitle("Temperature bins", margin(top=3)) ///
 xlabel(1 "<5℃" 2 "5 - 10℃" 3 "10 - 15℃" 4 "15 - 20℃" 5 "20 - 25℃" 6 ">25℃", nogrid) ///
 xline(0, lcolor(white) lp(dash)) ///
 xscale(range(0.5 6.5)) ///
  ylabel(-0.005 0 0.005 0.01 0.015 0.02 0.025,nogrid) ///
 xline(1.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
         xline(2.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
         xline(3.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
         xline(4.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
         xline(5.5, lcolor(black) lp(dot) lwidth(0.2)) /// 
 legend( order(3 "Baseline Estimate" ///
              6 "Province#Year FE, City FE, County FE, Region FE" ///
              9 "Region#Year FE, City FE, Province FE" ///
              12 "Region#Year FE, County FE, City FE" ///
              15 "SE clustered in county level") ///
        cols(3) size(vsmall)) 



graph export "C:\Users\86182\Desktop\FigureSI4_twoway.png", replace width(3200) height(1900)

restore

