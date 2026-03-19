clear all



	*合并上滞后一年的城市特征变量(有问题，这个用的和孙不一样))
	use "C:\Users\86182\Desktop\replication\data\1998～2020年中国城市统计年鉴地级市面板数据.dta",clear
	rename 年份 year
	replace year = year - 1
	rename 市代码 citycode
	rename 市 city
	rename 人均地区生产总值_元_全市 GDP_capital_lag
	rename 第二产业占地区生产总值的比重_全市 GDP_rate_2_lag
	rename 社会消费品零售总额_万元_全市 consume_lag
	rename 工业用电_万千瓦时_全市 elec_industry_lag
	rename 全社会用电量_万千瓦时_全市 elec_year_lag
	rename 执业或助理医师数_人_全市 doctor_lag
	rename 公共图书馆图书藏量_千册_全市 book_lag
	rename 绿地面积_公顷_市辖区 greenground_lag
	rename 工业废水排放量_万吨_全市 industrywater_lag
	rename 工业二氧化硫排放量_吨_全市 so2_lag
	rename 工业烟粉尘排放量_吨_全市 dust_lag
	save "controls_lag1year.dta",replace
	*按照孙给的数据（8.1）对控制变量进行滞后一年的操作
	use "C:\Users\86182\Desktop\replication\data\control.dta",clear
	replace year = year - 1
	rename GDP_capital GDP_capital_lag
	rename consume consume_lag
	rename elec_year elec_year_lag
	rename elec_industry elec_industry_lag
	save "C:\Users\86182\Desktop\replication\data\citycontrol_lag1year.dta",replace
	
	use "C:\Users\86182\Desktop\replication\data\citycontrol.dta",clear
	replace year = year - 1
	rename GDP_rate_2 GDP_rate_2_lag
	rename doctor doctor_lag
	rename book book_lag
	rename greenground greenground_lag
	rename industrywater industrywater_lag
	rename so2 so2_lag
	rename dust dust_lag
	save "C:\Users\86182\Desktop\replication\data\citycontrol_lag1year",replace
	
	
	
	
//热力图——影响因子——参考Gao做回归Fig2（不同城市10年间温度与人口、GDP和经济结构无关，以温度箱为自变量；同时注意去重，每个城市近保留一条数据，固定效应为city fe，pro#year fe；同时聚类为city）
use "C:\Users\86182\Desktop\replication\combined.dta",clear
sort city citycode year
duplicates drop city citycode year, force
merge 1:1 year citycode using "C:\Users\86182\Desktop\replication\data\control_lag1year.dta" ,keepusing(GDP_capital_lag consume_lag elec_year_lag elec_industry_lag)
drop if _merge == 2
drop _merge

merge 1:1 year citycode using "C:\Users\86182\Desktop\replication\data\citycontrol_lag1year.dta" ,keepusing(GDP_rate_2_lag doctor_lag book_lag greenground_lag industrywater_lag so2_lag dust_lag)
drop if _merge == 2
drop _merge
	
	gen below5_10 = bt0_5_10 + below0_10
	gen above25_10 = bt25_30_10 + above30_10
	replace bt15_20_10 = 0
 
	gen logyear= log(realincome_year)
  	
	global temp6 "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
	global temp8 "below0_10 bt0_5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 bt25_30_10 above30_10"
	global ctrl "rain_front10 wind_front10 humidity_front10 sun_front10 Hukou age edu gender consume elec_year elec_industry"
		global fe i.province#i.year county district

		
		
*1
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgGDP_capital_lag = ln(GDP_capital_lag)
 
reghdfe lgGDP_capital_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ1
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*2
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgGDP_rate_2_lag = ln(GDP_rate_2_lag)
reghdfe lgGDP_rate_2_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ2
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*3
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgconsume_lag = ln(consume_lag)
reghdfe lgconsume_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ3
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*4
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgelec_industry_lag = ln(elec_industry_lag)
reghdfe lgelec_industry_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ4
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")

*5
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgelec_year_lag = ln(elec_year_lag)
reghdfe lgelec_year_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ5
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")

*doctor book greenground
*industrywater so2 dust
*6
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgdoctor_lag = ln(doctor_lag)
reghdfe lgdoctor_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ6
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*7
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgbook_lag = ln(book_lag)
reghdfe lgbook_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ7
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*8
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lggreenground_lag = ln(greenground_lag)
reghdfe lggreenground_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ8
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*9
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgindustrywater_lag = ln(industrywater_lag)
reghdfe lgindustrywater_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ9
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*10
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgso2_lag = ln(so2_lag)
reghdfe lgso2_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10  , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ10
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
*11
		local outreg = "append excel label auto(2) dec(6) rdec(2) noobs nor2 nocons nonotes"
		local var = "below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10"
		local addstat = "Obs., e(N), Adjusted R-Square, e(r2_a)" 
		local addtext "City FE, Y, Year FE * Province FE, Y"	
		local addnote = "Notes: "
		local title = "Table S correlation"
 gen lgdust_lag = ln(dust_lag)
reghdfe lgdust_lag below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 , absorb(city i.province#i.year) cluster(citycode) 
	
	est store influ11
	
	outreg2 using "C:\Users\86182\Desktop\check\TableS10.doc", `outreg' keep(below5_10 bt5_10_10 bt10_15_10 bt15_20_10 bt20_25_10 above25_10 ) addtext(`addtext') addstat(`addstat') addnote("`addnote'") title("`title'")
