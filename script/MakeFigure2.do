

use "C:\Users\86182\Desktop\replication\combined.dta" , clear
 
* 构造温度分组
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear= log(realincome_year)
 
global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district
 
* 基准回归（cluster 在 citycode）
reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt20_25_10 above25_10 ///
    rain_front10 wind_front10 humidity_front10 sun_front10 ///
    Hukou age edu gender consume elec_year elec_industry, ///
    absorb($fe) cluster(citycode) level(90)
est store baseline

* ============================================================
* 正确的自由度（cluster 数 - 1）
* ============================================================
local G = e(N_clust)
local dfc = `G' - 1
di "Cluster 数 = `G'"
di "正确自由度 = `dfc'"

********************************************************************************
* 计算每个温度区间的平均天数
********************************************************************************
preserve
collapse (mean) ///
    below5_mean = below5_10    ///
    bt5_10_mean = bt5_10_10    ///
    bt10_15_mean = bt10_15_10  ///
    bt15_20_mean = bt15_20_10  ///
    bt20_25_mean = bt20_25_10  ///
    above25_mean = above25_10, ///
    by(citycode)

sum below5_mean
local days_below5 = r(mean)
sum bt5_10_mean
local days_5_10 = r(mean)
sum bt10_15_mean
local days_10_15 = r(mean)
sum bt15_20_mean
local days_15_20 = r(mean)
sum bt20_25_mean
local days_20_25 = r(mean)
sum above25_mean
local days_above25 = r(mean)
restore

********************************************************************************
* 构造画图用数据集（6 行）
********************************************************************************
preserve
clear
set obs 6
gen pos = _n
gen coef = .
gen ci_lower = .
gen ci_upper = .
gen day = .  

local vars "below5_10 bt5_10_10 bt10_15_10 bt20_25_10 above25_10"
local posi = 0
foreach var in `vars' {
    local ++posi
    if "`var'" == "bt20_25_10" local ++posi   // 跳过基准组

    * 系数
    replace coef = _b[`var'] if pos == `posi'
    
    * 95% CI（用 cluster 自由度）
    replace ci_lower = _b[`var'] - invttail(`dfc', 0.025) * _se[`var'] if pos == `posi'
    replace ci_upper = _b[`var'] + invttail(`dfc', 0.025) * _se[`var'] if pos == `posi'
}

* 基准组（15–20℃）
replace coef = 0 if pos == 4
replace ci_lower = 0 if pos == 4
replace ci_upper = 0 if pos == 4

* 天数
replace day = `days_below5' if pos == 1
replace day = `days_5_10' if pos == 2
replace day = `days_10_15' if pos == 3
replace day = `days_15_20' if pos == 4
replace day = `days_20_25' if pos == 5
replace day = `days_above25' if pos == 6

********************************************************************************
* 生成 90% CI（基于正确的 cluster 自由度）
********************************************************************************
gen se = (ci_upper - coef) / invttail(`dfc', 0.025)

gen ci90_lower = coef - invttail(`dfc', 0.05) * se
gen ci90_upper = coef + invttail(`dfc', 0.05) * se

********************************************************************************
* 检查
********************************************************************************
list pos coef ci_lower ci_upper ci90_lower ci90_upper day in 1/6
count if mi(ci_lower) | mi(ci_upper)
count if mi(ci90_lower) | mi(ci90_upper)
sum ci_upper ci_lower ci90_upper ci90_lower

********************************************************************************
* 画图
********************************************************************************
local mycolor "0 102 204"

#delimit ;
twoway ///
    (rspike ci_upper ci_lower pos, ///
        lcolor("`mycolor'%60") lwidth(thick) yaxis(1)) ///
    (rspike ci90_upper ci90_lower pos, ///
        lcolor("`mycolor'") lwidth(thick) yaxis(1)) ///
    (scatter coef pos, ///
        msymbol(O) ///
        mlcolor("`mycolor'") ///
        mfcolor(white) ///
        msize(2.5) ///
        mlwidth(thick) ///
        yaxis(1)) ///
    (bar day pos, ///
        yaxis(2) ///
        fcolor(gs14) ///
        lcolor(gs14) ///
        barwidth(0.4)) , ///
    graphregion(color(white)) ///
    ytitle("Estimated coefficients", axis(1)) ///
    ytitle(" ", axis(2) place(s)) ///
    xtitle("Temperature bins", margin(top=5)) ///
    xlabel(1 "<5℃" 2 "5–10℃" 3 "10–15℃" 4 "15–20℃" 5 "20–25℃" 6 ">25℃", nogrid) ///
    ylabel(-0.005 0 0.005 0.01 0.015 0.02, nogrid axis(1)) ///
    ylabel(none, axis(2)) ///
    yscale(range(0 4000) axis(2)) ///
    yline(0, lcolor(black) lpattern(shortdash)) ///
    legend(order(3 "Point estimate" ///
                 1 "95% CI" ///
                 2 "90% CI" ///
                 4 "Days of temperature bin") ///
           row(1) ///
           size(small) ///
           position(12) ///
           ring(0) ///
		   region(1)) ///
;
#delimit cr

********************************************************************************
* CI 宽度比例检查（理论 ≈ 1.19）
********************************************************************************
gen width_95 = ci_upper - ci_lower
gen width_90 = ci90_upper - ci90_lower
gen width_ratio = width_95 / width_90
list pos width_95 width_90 width_ratio in 1/6

********************************************************************************
* 临界值输出
********************************************************************************
di "自由度 (cluster): `dfc'"
di "95% CI临界值: " invttail(`dfc', 0.025)
di "90% CI临界值: " invttail(`dfc', 0.05)
di "正态近似值: 1.960 和 1.645"

* 保存图
graph export "figure2.png", width(2000) replace
