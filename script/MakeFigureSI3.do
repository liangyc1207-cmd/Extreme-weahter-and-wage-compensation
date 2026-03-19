clear
import excel using "C:\Users\86182\Desktop\replication_nc\data\Housing_Price.xlsx",firstrow
drop from_url F
rename 城市 city
rename 年份 year
rename 区县 county
rename 均价元 price_2
collapse (mean) price_2 , by(city year)
drop in 1
replace city = city + "市"
save "C:\Users\86182\Desktop\replication_nc\data\price_transaction_year_2.dta",replace

use "C:\Users\86182\Desktop\replication_nc\data\price_transaction_year_2.dta",clear
keep if year == 2011 | year == 2013 |year == 2015
save "C:\Users\86182\Desktop\replication_nc\data\price_transaction_2_111315.dta",replace

use "C:\Users\86182\Desktop\replication_nc\data\price_transaction_year_2.dta",clear
keep if year == 2012 | year == 2014 |year == 2016
replace year = year - 1
save "C:\Users\86182\Desktop\replication_nc\data\price_transaction_2_121416.dta",replace


use "C:\Users\86182\Desktop\replication_nc\data\combined.dta",clear
sort city citycode year
duplicates drop city citycode year, force
merge 1:1 city year using "C:\Users\86182\Desktop\replication_nc\data\price_transaction_2_111315.dta",keepusing(price_2) 
gen price_hdfe = exp(hdfe)

/* 计算统计指标 */
qui regress price_hdfe price_2  // 线性回归
scalar r_sq = e(r2)  // 提取R平方
qui correlate price_hdfe price_2   // 相关系数
scalar pearson_r = r(rho)

/* 生成带拟合曲线的散点图 */
#delimit ;
twoway 
    (scatter price_hdfe price_2, 
        mcolor("72 131 193%70")  // 蓝色散点，70%透明度
        msize(1.5)
        msymbol(O)
        mlwidth(0.3)
        mlcolor(white)
    )
    (lfit price_hdfe price_2, 
        lcolor("230 126 34")  // 橙色拟合线
        lwidth(1.0)
        lpattern(dash)
    ),
    
    /* 图形格式设置 */
    xtitle("City-level Housing Price", size(3))
    ytitle("Housing Price Index", size(3))
    legend(off)
    graphregion(color(white))  // 白色背景
    plotregion(margin(large))
    
    
    /* 添加网格线 */
    ylabel(, grid glcolor(gs15) glwidth(0.1))
    xlabel(, grid glcolor(gs15) glwidth(0.1))
;
#delimit cr

graph save "FigureSI3.png"
