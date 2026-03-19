use "C:\Users\86182\Desktop\combined.dta", clear

gen logyear = log(realincome_year)

global temp8 "below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 bt25_30_10 above30_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

* 运行8个温度区间的回归，排除15-20°C作为基准组
reghdfe logyear below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt20_25_10 bt25_30_10 above30_10 $ctrl, ///
    absorb($fe) cluster(citycode)
est store temp8_bins

* 获取观测值
local obs = e(N)

* 添加固定效应和控制变量标识
estadd local County_FE "Y"
estadd local Region_FE "Y"
estadd local Year_Province_FE "Y"
estadd local Weather "Y"
estadd local Individual "Y"
estadd local City_Level "Y"
estadd local Observations `obs'

* 输出Table S8到Word - 排除15-20°C区间
esttab temp8_bins using "C:\Users\86182\Desktop\table_s8.rtf", ///
    replace ///
    b(5) se(5) ///
    keep(below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt20_25_10 bt25_30_10 above30_10) ///
    coeflabels( ///
        below0_10 "# of days below 0°C" ///
        bt0_5_10 "# of days between 0-5°C" ///
        bt5_10_10 "# of days between 5-10°C" ///
        bt10_15_10 "# of days between 10-15°C" ///
        bt20_25_10 "# of days between 20-25°C" ///
        bt25_30_10 "# of days between 25-30°C" ///
        above30_10 "# of days above 30°C" ///
    ) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(County_FE Region_FE Year_Province_FE Weather Individual City_Level Observations, ///
          labels("County FE" "Region FE" "Year FE * Province FE" "Weather controls" "Individual-level controls" "City-level controls" "Obs.") ///
          fmt(%9s %9s %9s %9s %9s %9s %9.0fc)) ///
    nonumbers ///
    nomtitle ///
    nonotes ///
    nogaps ///
    noobs ///
    title("Table S8. Robustness checks of 8 temperature bins") ///
    addnote("Dependent variable: Log(Real Income). Note: 15-20°C temperature bin is omitted as the reference category.") ///
    alignment(c(.))