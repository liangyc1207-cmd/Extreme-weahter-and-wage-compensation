clear all
clear matrix
set more off

adopath + "D:\STATA17\ado\plus"
sysdir set PLUS "D:\Stata\ado\plus"
sysdir set PERSONAL "D:\Stata\ado\personal"

*Set working directory*
global root "D:\AAAgo"
global raw "$root/Raw_data"
global res "$root/Result_data"
global temp "$root/Temp_data"
global work "$root/working_data"

global clds2012 "$root/Raw_data/2012"
global clds2014 "$root/Raw_data/2014"
global clds2016 "$root/Raw_data/2016"
global clds2018 "$root/Raw_data/2018"
global city "$root/Raw_data/city/city"

//Generate temperature box data for the period 1978-2012 required for plotting
use "$city/1978年中国各城市平均气温日度数据",clear
forvalues i = 1979/2012 {
	append using "$city/`i'年中国各城市平均气温日度数据"
}
save "$temp/1978_2012_plot",replace

use "$temp/1978_2012_plot", clear
 gen box1 = 0
gen box2 = 0
gen box3 = 0
gen box4 = 0
gen box5 = 0
gen box6 = 0
gen box7 = 0
gen box8 = 0
foreach i in "平均气温"{
	replace box1 = 1 if `i'<0 
	replace box2 = 1 if `i'>=0 & `i'<5
	replace box3 = 1 if `i'>=5 & `i'<10
	replace box4 = 1 if `i'>=10 & `i'<15
	replace box5 = 1 if `i'>=15 & `i'<20
	replace box6 = 1 if `i'>=20 & `i'<25
	replace box7 = 1 if `i'>=25 & `i'<30
	replace box8 = 1 if `i'>=30
}
	*calculate TBin
	collapse (sum) box1 box2 box3 box4 box5 box6 box7 box8 , by("市代码" "年份")
	rename 市代码 citycode
	rename 年份 year
	rename box1 below0
	rename box2 bt0_5
	rename box3 bt5_10
	rename box4 bt10_15
	rename box5 bt15_20
	rename box6 bt20_25
	rename box7 bt25_30
	rename box8 above30

	gen all = below0 + bt0_5 + bt5_10 + bt10_15 + bt15_20 + bt20_25 + bt25_30 + above30
	drop if citycode == 156400
	drop if above30 == 365

	gen below5 = below0 + bt0_5
	gen above25 = above30 + bt25_30
	 
	collapse (mean) bt15_20_mean = bt15_20 ///
					below5_mean = below5 ///
					above25_mean = above25, ///
			 by(year)
		 
//Calculate statistical indicators
qui regress below5_mean year 
scalar r_sq1 = e(r2) 
qui correlate below5_mean year  
scalar pearson_r1 = r(rho)

qui regress above25_mean year  
scalar r_sq2 = e(r2)  
qui correlate above25_mean year 
scalar pearson_r2 = r(rho)

//Generate a scatter plot with a fitted curve
#delimit ;
twoway 
	// 添加折线连接相邻年份的散点
    (line below5_mean year, 
        lcolor("72 131 193%50")  // 设置50%透明度
        lwidth(0.8)
        lpattern(solid)
    )
    (scatter below5_mean year, 
        mcolor("72 131 193%70") 
        msize(1.5)
        msymbol(O)
        mlwidth(0.3)
        mlcolor(white)
    )
    (lfit below5_mean year, 
        lcolor("72 131 193")  
        lwidth(1.0)
        lpattern(dash)
    )
	 // 添加折线连接相邻年份的散点
    (line above25_mean year, 
        lcolor("red%50")  // 设置50%透明度
        lwidth(0.8)
        lpattern(solid)
    )
    (scatter above25_mean year, 
        mcolor("red%70")  
        msize(1.5)
        msymbol(O)
        mlwidth(0.3)
        mlcolor(white)
    )
    (lfit above25_mean year, 
        lcolor("red")
        lwidth(1.0)
        lpattern(dash)
    )
	,
    xtitle("Year", size(2))
    ytitle("Days of Temperature Bin", size(2))
    legend(off)
    graphregion(color(white)) 
    plotregion(margin(large))
	xlabel(,noticks)
	ylabel(,noticks)
	xlabel(,labsize(2))
    ylabel(,labsize(2))
    ylabel(, grid glcolor(gs15) glwidth(0.1))
    xlabel(, grid glcolor(gs15) glwidth(0.1))
;
#delimit cr

	*Export the graph
	graph export "$temp/Fig1 C.png", width(2000) replace