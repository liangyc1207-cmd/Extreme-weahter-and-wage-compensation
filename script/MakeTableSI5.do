use "C:\Users\86182\Desktop\combined.dta", clear

gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)
replace bt15_20_10 = 0

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

// 修正第一个回归的条件 - 使用 & 而不是 |
reghdfe logyear $temp6 $ctrl if citycode != 110000 & citycode != 310000 & citycode != 440100 & citycode != 440300 & citycode != 500000, absorb($fe) cluster(citycode) 
est store exclude_megacities

reghdfe logyear $temp6 $ctrl if citycode != 110000, absorb($fe) cluster(citycode)
est store exclude_beijing

reghdfe logyear $temp6 $ctrl if citycode != 310000, absorb($fe) cluster(citycode) 
est store exclude_shanghai

reghdfe logyear $temp6 $ctrl if citycode != 440100, absorb($fe) cluster(citycode)
est store exclude_guangzhou

reghdfe logyear $temp6 $ctrl if citycode != 440300, absorb($fe) cluster(citycode)
est store exclude_shenzhen

reghdfe logyear $temp6 $ctrl if citycode != 500000, absorb($fe) cluster(citycode)
est store exclude_chongqing

// 为每个模型添加固定效应和控制变量标识
foreach model in exclude_megacities exclude_beijing exclude_shanghai exclude_guangzhou exclude_shenzhen exclude_chongqing {
    est restore `model'
    
    estadd local County_FE "Y"
    estadd local Region_FE "Y"
    estadd local Year_Province_FE "Y"
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

// 输出Table S5到Word
esttab exclude_megacities exclude_beijing exclude_shanghai exclude_guangzhou exclude_shenzhen exclude_chongqing ///
    using "C:\Users\86182\Desktop\table_s5.rtf", ///
    replace ///
    b(5) se(5) ///
    keep(below5_10 bt5_10_10 bt10_15_10 bt20_25_10 above25_10) ///
    coeflabels( ///
        below5_10 "# of days below 5°C" ///
        bt5_10_10 "# of days between 5-10°C" ///
        bt10_15_10 "# of days between 10-15°C" ///
        bt20_25_10 "# of days between 20-25°C" ///
        above25_10 "# of days above 25°C" ///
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
    title("Table S5. Robustness checks of excluding big cities") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.)) ///
    mgroups("Exclude Megacities" "Exclude Beijing" "Exclude Shanghai" "Exclude Guangzhou" "Exclude Shenzhen" "Exclude Chongqing", ///
            pattern(1 1 1 1 1 1) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span}))