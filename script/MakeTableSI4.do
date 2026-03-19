use "C:\Users\86182\Desktop\combined.dta", clear

gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)
replace bt15_20_10 = 0

* 生成不同θ值的实际收入变量
gen realincome_year_1 = income_year_tr / (exp(hdfe) ^ 0.171)
gen realincome_year_2 = income_year_tr / (exp(hdfe) ^ 0.162)
gen realincome_year_3 = income_year_tr / (exp(hdfe) ^ 0.11)	
gen logyear_1 = log(realincome_year_1)
gen logyear_2 = log(realincome_year_2)
gen logyear_3 = log(realincome_year_3)

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

* θ = 0.171
reghdfe logyear_1 $temp6 $ctrl, absorb($fe) cluster(citycode) 
est store Theta_171

* θ = 0.162	
reghdfe logyear_2 $temp6 $ctrl, absorb($fe) cluster(citycode) 
est store Theta_162

* θ = 0.11
reghdfe logyear_3 $temp6 $ctrl, absorb($fe) cluster(citycode) 
est store Theta_11

* 为每个模型添加固定效应和控制变量标识
foreach model in Theta_171 Theta_162 Theta_11 {
    est restore `model'
    
    if "`model'" == "Theta_171" {
        estadd local Theta_Value "θ = 0.171"
    }
    else if "`model'" == "Theta_162" {
        estadd local Theta_Value "θ = 0.162"
    }
    else if "`model'" == "Theta_11" {
        estadd local Theta_Value "θ = 0.11"
    }
    
    estadd local County_FE "Y"
    estadd local Region_FE "Y"
    estadd local Year_Province_FE "Y"
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

* 输出θ值稳健性检验表格到Word
esttab Theta_171 Theta_162 Theta_11 using "C:\Users\86182\Desktop\TableSI4.rtf", ///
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
    title("Robustness checks of different θ values") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.)) ///
    mgroups("(1)" "(2)" "(3)", pattern(1 1 1) prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span})) ///
    collabels("θ = 0.171" "θ = 0.162" "θ = 0.11")