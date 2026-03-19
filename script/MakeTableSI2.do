use "C:\Users\86182\Desktop\combined.dta", clear

gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)
replace bt15_20_10 = 0

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"

* 定义不同的固定效应组合
* (1) Province#Year FE, City FE, County FE, Region FE
global fe1 i.province#i.year citycode county district
reghdfe logyear $temp6 $ctrl, absorb($fe1) cluster(citycode) 
est store m1

* (2) Region#Year FE, City FE, Province FE  
global fe2 i.district#i.year city province
reghdfe logyear $temp6 $ctrl, absorb($fe2) cluster(citycode) 
est store m2

* (3) Region#Year FE, County FE, City FE
global fe4 i.district#i.year county citycode
reghdfe logyear $temp6 $ctrl, absorb($fe4) cluster(citycode)
est store m3

* (4) Province#Year FE, County FE, Region FE, cluster at county level
global fe i.province#i.year county district
reghdfe logyear $temp6 $ctrl, absorb($fe) cluster(county) 
est store m4

* 为每个模型添加固定效应标识
foreach model in m1 m2 m3 m4 {
    est restore `model'
    
    if "`model'" == "m1" {
        estadd local County_FE "Y"
        estadd local City_FE "Y"
        estadd local Region_FE "Y"
        estadd local Province_FE "N"
        estadd local Year_Region_FE "N"
        estadd local Year_Province_FE "Y"
        estadd local Year_FE "N"
    }
    else if "`model'" == "m2" {
        estadd local County_FE "N"
        estadd local City_FE "Y"
        estadd local Region_FE "N"
        estadd local Province_FE "Y"
        estadd local Year_Region_FE "Y"
        estadd local Year_Province_FE "N"
        estadd local Year_FE "N"
    }
    else if "`model'" == "m3" {
        estadd local County_FE "Y"
        estadd local City_FE "Y"
        estadd local Region_FE "N"
        estadd local Province_FE "N"
        estadd local Year_Region_FE "Y"
        estadd local Year_Province_FE "N"
        estadd local Year_FE "N"
    }
    else if "`model'" == "m4" {
        estadd local County_FE "Y"
        estadd local City_FE "N"
        estadd local Region_FE "Y"
        estadd local Province_FE "N"
        estadd local Year_Region_FE "N"
        estadd local Year_Province_FE "Y"
        estadd local Year_FE "N"
    }
    
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

* 输出Table S2到Word
esttab m1 m2 m3 m4 using "C:\Users\86182\Desktop\table_s2.rtf", ///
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
    stats(County_FE City_FE Region_FE Province_FE Year_Region_FE Year_Province_FE Year_FE Weather Individual City_Level Observations, ///
          labels("County FE" "City FE" "Region FE" "Province FE" "Year FE * Region FE" "Year FE * Province FE" "Year FE" "Weather controls" "Individual-level controls" "City-level controls" "Obs.") ///
          fmt(%9s %9s %9s %9s %9s %9s %9s %9s %9s %9s %9.0fc)) ///
    nonumbers ///
    nomtitle ///
    nonotes ///
    nogaps ///
    noobs ///
    title("Table S2. Robustness checks of alternative model specifications") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.))