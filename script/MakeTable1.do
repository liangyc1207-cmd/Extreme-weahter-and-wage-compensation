use "C:\Users\86182\Desktop\combined.dta", clear
 
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)
replace bt15_20_10 = 0
 
global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

* 设置变量标签
label variable below5_10 "# of days below 5°C"
label variable bt5_10_10 "# of days between 5-10°C"
label variable bt10_15_10 "# of days between 10-15°C"
label variable bt20_25_10 "# of days between 20-25°C"
label variable above25_10 "# of days above 25°C"

* 运行回归
reghdfe logyear $temp6 $ctrl, ///
    absorb($fe) cluster(citycode)

* 获取观测值
local obs = e(N)

* 简化版outreg2
outreg2 using "C:\Users\86182\Desktop\Table1.doc", ///
    keep($temp6) ///
    addtext(County FE, Y, Region FE, Y, "Year FE * Province FE", Y, ///
            "Weather controls", Y, "Individual-level controls", Y, "City-level controls", Y) ///
    addstat(Observations, `obs') ///
    dec(5) ///
    replace ///
    label