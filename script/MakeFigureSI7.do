
*below
use "C:\Users\86182\Desktop\combine.dta",clear
gen logyear = ln(realincome_year)

gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
replace bt15_20_10 = 0

permute below5_10 beta=_b[below5_10] se=_se[below5_10] df=e(df_r), reps(1000) seed(123) saving("C:\Users\86182\Desktop\anweiji_6box_below0.dta", replace): 	reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry, absorb(i.province#i.year i.district city) cluster(city)
use "C:\Users\86182\Desktop\anweiji_6box_below0.dta", clear

*above
use "C:\Users\86182\Desktop\combine.dta",clear
gen logyear = ln(realincome_year)
//生成6个温度箱
gen below5_10 = bt0_5_10 + below0_10
gen above25_10 = bt25_30_10 + above30_10
replace bt15_20_10 = 0

permute above25_10 beta=_b[above25_10] se=_se[above25_10] df=e(df_r), reps(1000) seed(123) saving("C:\Users\86182\Desktop\anweiji_6box_above25.dta", replace): 	reghdfe logyear below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry, absorb(i.province#i.year i.district city) cluster(city)
use "C:\Users\86182\Desktop\anweiji_6box_above25.dta", clear
