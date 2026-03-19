use "C:\Users\86182\Desktop\combined.dta", clear


// 生成温度变量
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

replace bt15_20_10 = 0

// 1. 年龄分组回归
* 青年组（age < 45）
reghdfe logyear $temp6 $ctrl if age < 45, absorb($fe) cluster(citycode) 
est store Youth

* 中年组（age > 44 & age < 60）
reghdfe logyear $temp6 $ctrl if age > 44 & age < 60, absorb($fe) cluster(citycode) 
est store Middle_age

* 老年组（age > 59）
reghdfe logyear $temp6 $ctrl if age > 59, absorb($fe) cluster(citycode) 
est store Elderly

// 2. 教育程度分组回归
* 义务教育以下（edu_r == 1）
reghdfe logyear $temp6 $ctrl if edu == 1, absorb($fe) cluster(citycode) 
est store Primary_Education

* 高中及以下（edu_r == 2）
reghdfe logyear $temp6 $ctrl if edu == 2, absorb($fe) cluster(citycode) 
est store Secondary_Education

* 本科及以上（edu_r == 3）
reghdfe logyear $temp6 $ctrl if edu == 3, absorb($fe) cluster(citycode) 
est store Tertiary_Education

// 为每个模型添加固定效应和控制变量标识
foreach model in Youth Middle_age Elderly Primary_Education Secondary_Education Tertiary_Education {
    est restore `model'
    
    estadd local County_FE "Y"
    estadd local Region_FE "Y"
    estadd local Year_Province_FE "Y"
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

// 输出Table S7到Word
esttab Youth Middle_age Elderly Primary_Education Secondary_Education Tertiary_Education ///
    using "C:\Users\86182\Desktop\table_s7.rtf", ///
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
    title("Table S7. Heterogeneity analysis by age and education level") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.)) ///
    mgroups("Youth" "Middle-age" "Elderly" "Primary Education" "Secondary Education" "Tertiary Education", ///
            pattern(1 1 1 1 1 1) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span}))