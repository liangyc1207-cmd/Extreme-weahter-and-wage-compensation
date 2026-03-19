use "C:\Users\86182\Desktop\combined.dta", clear

gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
gen logyear = log(realincome_year)
replace bt15_20_10 = 0

global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
global fe i.province#i.year county district

* (1) Extra City-level Controls
reghdfe logyear $temp6 $ctrl GDP_capital GDP_rate_2 GDP_rate_3, ///
    absorb($fe) cluster(citycode) 
est store m1

* (2) Extra City-level Amenity Controls
reghdfe logyear $temp6 $ctrl doctor book greenground, ///
    absorb($fe) cluster(citycode) 
est store m2

* (3) Extra City-level Pollution Emission Controls
reghdfe logyear $temp6 $ctrl industrywater so2 dust, ///
    absorb($fe) cluster(citycode)
est store m3

* 为每个模型添加固定效应和控制变量标识
foreach model in m1 m2 m3 {
    est restore `model'
    
    if "`model'" == "m1" {
        estadd local Extra_City_Controls "Y"
        estadd local Extra_Amenity_Controls "N"
        estadd local Extra_Pollution_Controls "N"
    }
    else if "`model'" == "m2" {
        estadd local Extra_City_Controls "N"
        estadd local Extra_Amenity_Controls "Y"
        estadd local Extra_Pollution_Controls "N"
    }
    else if "`model'" == "m3" {
        estadd local Extra_City_Controls "N"
        estadd local Extra_Amenity_Controls "N"
        estadd local Extra_Pollution_Controls "Y"
    }
    
    estadd local County_FE "Y"
    estadd local Region_FE "Y"
    estadd local Year_Province_FE "Y"
    estadd local Weather "Y"
    estadd local Individual "Y"
    estadd local City_Level "Y"
    estadd local Observations = e(N)
}

* 输出Table S3到Word
esttab m1 m2 m3 using "C:\Users\86182\Desktop\table_s3.rtf", ///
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
    stats(County_FE Region_FE Year_Province_FE Weather Individual City_Level Extra_City_Controls Extra_Amenity_Controls Extra_Pollution_Controls Observations, ///
          labels("County FE" "Region FE" "Year FE * Province FE" "Weather controls" "Individual-level controls" "City-level controls" "Extra city-level controls" "Extra city-level amenity controls" "Extra city-level pollution emission controls" "Obs.") ///
          fmt(%9s %9s %9s %9s %9s %9s %9s %9s %9s %9.0fc)) ///
    nonumbers ///
    nomtitle ///
    nonotes ///
    nogaps ///
    noobs ///
    title("Table S3. Robustness checks of controlling extra city-level controls and pollution emission") ///
    addnote("Dependent variable: Log(Real Income)") ///
    alignment(c(.)) ///
    mgroups("City-level controls" "City-level amenity controls" "City-level pollution emission controls", ///
            pattern(1 1 1) prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span}))