use "C:\Users\86182\Desktop\replication\combined.dta" , clear
 
* 构造温度分组
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear= log(realincome_year)
 
global temp8 "below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 bt25_30_10 above30_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district
 
* 基准回归
reghdfe logyear below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt20_25_10 bt25_30_10 above30_10 ///
    rain_front10 wind_front10 humidity_front10 sun_front10 ///
    Hukou age edu gender consume elec_year elec_industry, ///
    absorb($fe) cluster(citycode)
est store baseline

* ============================================================
* 正确的 cluster 自由度
* ============================================================
local G = e(N_clust)
local dfc = `G' - 1
di "Cluster 数 = `G'"
di "正确自由度 = `dfc'"

********************************************************************************
* 每个温度区间平均天数
********************************************************************************
preserve
collapse (mean) ///
    below0_mean = below0_10    ///
	bt0_5_mean = bt0_5_10      ///
    bt5_10_mean = bt5_10_10    ///
    bt10_15_mean = bt10_15_10  ///
    bt15_20_mean = bt15_20_10  ///
    bt20_25_mean = bt20_25_10  ///
	bt25_30_mean = bt25_30_10  ///
    above30_mean = above30_10, ///
    by(citycode)

sum below0_mean
local days_below0 = r(mean)
sum bt0_5_mean
local days_0_5 = r(mean)
sum bt5_10_mean
local days_5_10 = r(mean)
sum bt10_15_mean
local days_10_15 = r(mean)
sum bt15_20_mean
local days_15_20 = r(mean)
sum bt20_25_mean
local days_20_25 = r(mean)
sum bt25_30_mean
local days_25_30 = r(mean)
sum above30_mean
local days_above30 = r(mean)
restore

********************************************************************************
* 构造画图数据（8 行）
********************************************************************************
preserve
clear
set obs 8
gen pos = _n
gen coef = .
gen ci_lower = .
gen ci_upper = .
gen day = .

local vars "below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt20_25_10 bt25_30_10 above30_10"
local posi = 0
foreach var in `vars' {
    local ++posi
    if "`var'" == "bt20_25_10" local ++posi   // 跳过 15–20℃ 基准组
    
    replace coef = _b[`var'] if pos == `posi'
    
    * 95% CI（正确 cluster 自由度）
    replace ci_lower = _b[`var'] - invttail(`dfc',0.025)*_se[`var'] if pos == `posi'
    replace ci_upper = _b[`var'] + invttail(`dfc',0.025)*_se[`var'] if pos == `posi'
}

* 基准组：15–20℃
replace coef = 0 if pos == 5
replace ci_lower = 0 if pos == 5
replace ci_upper = 0 if pos == 5 

* 天数
replace day = `days_below0' if pos == 1
replace day = `days_0_5' if pos == 2
replace day = `days_5_10' if pos == 3
replace day = `days_10_15' if pos == 4
replace day = `days_15_20' if pos == 5
replace day = `days_20_25' if pos == 6
replace day = `days_25_30' if pos == 7
replace day = `days_above30' if pos == 8

********************************************************************************
* 构造 90% CI（从 95% 反推出 se）
********************************************************************************
gen se = (ci_upper - coef) / invttail(`dfc',0.025)

gen ci90_lower = coef - invttail(`dfc',0.05)*se
gen ci90_upper = coef + invttail(`dfc',0.05)*se

list pos coef ci_lower ci_upper ci90_lower ci90_upper day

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
    xlabel(1 "<0℃" 2 "0–5℃" 3 "5–10℃" 4 "10–15℃" ///
           5 "15–20℃" 6 "20–25℃" 7 "25–30℃" 8 ">30℃", nogrid) ///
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
           ring(0)) ///
;
#delimit cr

graph export "C:\Users\86182\Desktop\FigureSI8.png", as(png) width(2000) height(1200) replace
restore
