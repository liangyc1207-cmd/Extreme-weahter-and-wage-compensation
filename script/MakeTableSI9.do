use "C:\Users\86182\Desktop\replication\combined.dta", clear

 gen below5_10 = bt0_5_10 + below0_10
 gen above25_10 = bt25_30_10 + above30_10
 gen logyear= log(realincome_year)
 
 replace bt15_17half_rob = 0

* 定义变量组
global temp_bins "below5_rob bt5_7half_rob bt7half_10_rob bt10_12half_rob bt12half_15_rob bt15_17half_rob bt17half_20_rob bt20_22half_rob bt22half_25_rob above25_rob"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district 

** ---------- 1. Run regression ----------
reghdfe logyear $temp_bins $ctrl, ///
    absorb($fe) cluster(citycode)
est store robustness

* 获取观测值
local obs = e(N)

* 添加固定效应和控制变量标识
estadd local County_FE "Y"
estadd local Region_FE "Y"
estadd local Year_Province_FE "Y"
estadd local Weather "Y"
estadd local Individual "Y"
estadd local City "Y"
estadd local Observations `obs'

* 输出到Word文档
esttab robustness using "C:\Users\86182\Desktop\TableSI9.rtf", ///
    replace ///
    b(5) se(5) ///
    keep($temp_bins) ///
    coeflabels( ///
        below5_rob "# of days below 5°C" ///
        bt5_7half_rob "# of days between 5-7.5°C" ///
        bt7half_10_rob "# of days between 7.5-10°C" ///
        bt10_12half_rob "# of days between 10-12.5°C" ///
        bt12half_15_rob "# of days between 12.5-15°C" ///
        bt15_17half_rob "# of days between 15-17.5°C" ///
        bt17half_20_rob "# of days between 17.5-20°C" ///
        bt20_22half_rob "# of days between 20-22.5°C" ///
        bt22half_25_rob "# of days between 22.5-25°C" ///
        above25_rob "# of days above 25°C" ///
    ) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(County_FE Region_FE Year_Province_FE Weather Individual City Observations, ///
          labels("County FE" "Region FE" "Year FE * Province FE" "Weather controls" "Individual-level controls" "City-level controls" "Obs.") ///
          fmt(%9s %9s %9s %9s %9s %9s %9.0fc)) ///
    nonumbers ///
    nomtitle ///
    nonotes ///
    nogaps ///
    noobs ///
    title("Table S9. Robustness checks of alternative measurement of temperature bins") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.))