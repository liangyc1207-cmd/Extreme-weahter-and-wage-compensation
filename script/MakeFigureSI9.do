use "C:\Users\86182\Desktop\replication\combined.dta" , clear
 
gen logyear= log(realincome_year)
 
global temp_bins "below5_rob bt5_7half_rob bt7half_10_rob bt10_12half_rob bt12half_15_rob bt15_17half_rob bt17half_20_rob bt20_22half_rob bt22half_25_rob above25_rob"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district 
 
* 基准回归
reghdfe logyear below5_rob bt5_7half_rob bt7half_10_rob bt10_12half_rob bt12half_15_rob ///
                 bt17half_20_rob bt20_22half_rob bt22half_25_rob above25_rob ///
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
    below5_mean = below5_rob ///
    bt5_7half_mean = bt5_7half_rob ///
    bt7half_10_mean = bt7half_10_rob ///
    bt10_12half_mean = bt10_12half_rob ///
    bt12half_15_mean = bt12half_15_rob ///
    bt15_17half_mean = bt15_17half_rob ///
    bt17half_20_mean = bt17half_20_rob ///
    bt20_22half_mean = bt20_22half_rob ///
    bt22half_25_mean = bt22half_25_rob ///
    above25_mean = above25_rob, ///
    by(citycode)

foreach var in below5 bt5_7half bt7half_10 bt10_12half bt12half_15 ///
                bt15_17half bt17half_20 bt20_22half bt22half_25 above25 {
    sum `var'_mean
    local days_`var' = r(mean)
}
restore

********************************************************************************
* 构造画图数据（10 行）
********************************************************************************
preserve
clear
set obs 10
gen pos = _n
gen coef = .
gen ci_lower = .
gen ci_upper = .
gen day = .

local vars "below5_rob bt5_7half_rob bt7half_10_rob bt10_12half_rob bt12half_15_rob bt17half_20_rob bt20_22half_rob bt22half_25_rob above25_rob"

local ref_pos = 6   // 15–17.5℃ 基准
local posi = 0
foreach var in `vars' {
    local ++posi
    if `posi' >= `ref_pos' local pos_adj = `posi' + 1
    else local pos_adj = `posi'
    
    replace coef = _b[`var'] if pos == `pos_adj'
    
    * 95% CI（正确 cluster 自由度）
    replace ci_lower = _b[`var'] - invttail(`dfc',0.025)*_se[`var'] if pos == `pos_adj'
    replace ci_upper = _b[`var'] + invttail(`dfc',0.025)*_se[`var'] if pos == `pos_adj'
}

* 基准组
replace coef = 0 if pos == `ref_pos'
replace ci_lower = 0 if pos == `ref_pos'
replace ci_upper = 0 if pos == `ref_pos'

* 天数
replace day = `days_below5' if pos == 1
replace day = `days_bt5_7half' if pos == 2
replace day = `days_bt7half_10' if pos == 3
replace day = `days_bt10_12half' if pos == 4
replace day = `days_bt12half_15' if pos == 5
replace day = `days_bt15_17half' if pos == 6
replace day = `days_bt17half_20' if pos == 7
replace day = `days_bt20_22half' if pos == 8
replace day = `days_bt22half_25' if pos == 9
replace day = `days_above25' if pos == 10

********************************************************************************
* 构造 90% CI
********************************************************************************
gen se = (ci_upper - coef) / invttail(`dfc',0.025)

gen ci90_lower = coef - invttail(`dfc',0.05)*se
gen ci90_upper = coef + invttail(`dfc',0.05)*se

list pos coef ci_lower ci_upper ci90_lower ci90_upper day

********************************************************************************
* 画图（和参考代码风格一致）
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
    xlabel(1 "<5℃" 2 "5–7.5℃" 3 "7.5–10℃" 4 "10–12.5℃" 5 "12.5–15℃" ///
           6 "15–17.5℃" 7 "17.5–20℃" 8 "20–22.5℃" 9 "22.5–25℃" 10 ">25℃", nogrid) ///
    ylabel(-0.008 0 0.008 0.016 0.024 , nogrid axis(1)) ///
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

graph export "C:\Users\86182\Desktop\FigureSI9.png", as(png) width(2300) height(1200) replace
restore
