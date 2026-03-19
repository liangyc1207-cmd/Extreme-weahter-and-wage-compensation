use "C:\Users\86182\Desktop\combined.dta", clear

// 生成温度变量
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

replace bt15_20_10 = 0

// 1. 冷偏好移民分组
reghdfe logyear $temp6 $ctrl if coldward == 1, absorb($fe) cluster(citycode) 
est store Coldward_migrants

reghdfe logyear $temp6 $ctrl if coldward == 0, absorb($fe) cluster(citycode) 
est store Non_coldward_migrants

// 2. 热偏好移民分组
reghdfe logyear $temp6 $ctrl if hotward == 1, absorb($fe) cluster(citycode) 
est store Hotward_migrants

reghdfe logyear $temp6 $ctrl if hotward == 0, absorb($fe) cluster(citycode) 
est store Non_hotward_migrants

// 3. 性别分组
reghdfe logyear $temp6 $ctrl if gender == 1, absorb($fe) cluster(citycode) 
est store Male

reghdfe logyear $temp6 $ctrl if gender == 0, absorb($fe) cluster(citycode) 
est store Female

// 为每个模型添加固定效应和控制变量标识
foreach model in Coldward_migrants Non_coldward_migrants Hotward_migrants Non_hotward_migrants Male Female {
    est restore `model'
    
    estadd local County_FE "Y"
    estadd local Region_FE "Y"
    estadd local Year_Province_FE "Y"
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

// 输出异质性分析表格到Word
esttab Coldward_migrants Non_coldward_migrants Hotward_migrants Non_hotward_migrants Male Female ///
    using "C:\Users\86182\Desktop\table_s6.rtf", ///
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
    title("Heterogeneity Analysis: Temperature Effects by Migration Preference and Gender") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.)) ///
    mgroups("Coldward migrants=1" "Coldward migrants=0" "Hotward migrants=1" "Hotward migrants=0" "Male" "Female", ///
            pattern(1 1 1 1 1 1) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span}))