* 假设数据中的变量：
* year: 年份
* wage: 工资（个体数据）
* 我们只保留2011、2013、2015年的数据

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

use "$temp/combined",clear

sum
* --- 步骤 1 & 3: 分组并生成 0-1 变量 ---
* 计算极端温度天数的中位数
gen below5_10 = below0_10 + bt0_5_10
gen above25_10 = bt25_30_10 + above30_10
gen extreme_days = below5_10 + above25_10
summarize extreme_days, detail
local med_days = r(p50)

* 生成分组变量：高于中位数为 1 (High Exposure), 低于或等于为 0 (Low Exposure)
gen high_exposure = (extreme_days > `med_days')
label define exp_lab 0 "Low Exposure Group" 1 "High Exposure Group"
label values high_exposure exp_lab

* --- 步骤 2: 计算均值、标准误和 95% 置信区间 ---
* 我们使用 statsby 命令将统计量提取到一个新数据集中，或者直接 collapse
* 这里推荐使用 mean 命令配合 postutil，或者更简单的 collapse (mean) (sd) (count)

preserve // 保护原始个体数据

* 计算各年份的统计指标
collapse (mean) mean_income = realincome_year (sd) sd_income = realincome_year (count) n = realincome_year, by(high_exposure)

* 计算标准误 (se) 和 95% 置信区间上下界
gen se_income = sd_income / sqrt(n)
gen ub = mean_income + 1.96 * se_income
gen lb = mean_income - 1.96 * se_income

* --- 步骤 4: 绘图 ---
twoway ///
    (bar mean_income high_exposure if high_exposure == 1, fcolor(blue*0.8) lcolor(blue) barwidth(0.6)) /// // 高暴露组-蓝色
    (bar mean_income high_exposure if high_exposure == 0, fcolor(red*0.8) lcolor(red) barwidth(0.6)) ///   // 低暴露组-红色
    (rcap ub lb high_exposure, lcolor(black) lwidth(medium)) /// // 置信区间线-黑色
    , ///
    xlabel(0 "Low Exposure" 1 "High Exposure", nogrid) ///
    ylabel(, format(%9.0f)) ///
    ytitle("Average Real Income") ///
    xtitle("Extreme Temperature Exposure Level") ///
    legend(order(2 "Low Exposure" 1 "High Exposure")) ///
    graphregion(color(white)) // 设置白色背景，符合 Nature 系列期刊审美

restore // 恢复原始个体数据






