-- 1) give initial 10 records of dataset
SELECT * 
FROM dataset_here 
LIMIT 10;


-- 2)  Calculates the total value for each metric per year.
SELECT fiscal_year,financial_metric,
SUM(amount_usd_millions) AS total_amount
FROM dataset_here
GROUP BY fiscal_year,financial_metric
ORDER BY fiscal_year,financial_metric
-- Insights drawn:  Net income peaked in 2021 (4209) after a severe loss in 2020 (-1672), reflecting the pandemic shock and recovery. 
-- Debt securities and borrowings contributed mixed results, often amplifying risk rather than providing stability. 
-- Actuarial gains/losses on benefit plans were highly unstable, at times dragging financial health (2016, 2020), and at other times providing strong support (2021–2023). 
-- Overall, the data highlights cycles of crisis, recovery, and stabilization, with recent years (2023–2025) showing moderate but positive income, controlled pension liabilities, and smaller market fluctuations.


-- 3)  Compare how dependent organizations are on borrowings relative to income.     
SELECT fiscal_year,
SUM(CASE WHEN financial_metric ='Net income (loss)' THEN amount_usd_millions ELSE 0 END) AS total_income,
SUM(CASE WHEN financial_metric ='Net unrealized gains (losses) on borrowings' THEN amount_usd_millions ELSE 0 END) AS total_borrowings,
(SUM(CASE WHEN financial_metric ='Net unrealized gains (losses) on borrowings' THEN amount_usd_millions ELSE 0 END)/ NULLIF(SUM(CASE WHEN financial_metric = 'Net income (loss)' THEN amount_usd_millions ELSE 0 END),0)) * 100 AS borrowings_to_income_ratio

FROM dataset_here
GROUP BY fiscal_year
ORDER BY fiscal_year
-- Higher ratio → more risk exposure.


-- 4)  Identify years with high fluctuations in amounts.
SELECT fiscal_year, 
STDDEV(amount_usd_millions) AS Volatility
FROM dataset_here
GROUP BY fiscal_year
ORDER BY Volatility desc
-- Years with higher volatility = financial instability.


-- 5)  Rank organizations by net income across all years.
SELECT organization_name, 
SUM(amount_usd_millions) AS total_income,
RANK() OVER (ORDER BY SUM(amount_usd_millions)DESC) AS rank_position
FROM dataset_here
WHERE financial_metric='Net income (loss)'
GROUP BY organization_name


-- 6)  Calculate year-over-year growth rate.
SELECT fiscal_year,
SUM(amount_usd_millions) AS total_income,
LAG(SUM(amount_usd_millions)) OVER (ORDER BY fiscal_year) AS prev_year,
((SUM(amount_usd_millions)-LAG(SUM(amount_usd_millions))OVER (ORDER BY fiscal_year))/ NULLIF (LAG(SUM(amount_usd_millions))OVER (ORDER BY fiscal_year),0))*100 AS yoy_growth
FROM dataset_here
GROUP BY fiscal_year
ORDER BY fiscal_year
-- The dataset reflects high volatility with cycles of sharp losses and strong rebounds. 
-- Periods like 2016 and 2020 show deep downturns, while 2017 and 2021 demonstrate powerful recoveries. 
-- Recent years (2023–2025) indicate stabilized positive growth, suggesting the organization is regaining consistency after a turbulent decade.

--  7) The company shows steady growth in both revenues and net income, but expenses are also rising — indicating expansion with controlled profitability.
SELECT 
    fiscal_year,
    SUM(CASE 
            WHEN financial_metric = 'Net income (loss)' AND amount_usd_millions >= 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrealized gains%' AND amount_usd_millions >= 0 THEN amount_usd_millions
            ELSE 0 
        END) AS total_revenue,

    SUM(CASE 
            WHEN financial_metric = 'Net income (loss)' AND amount_usd_millions < 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrealized gains%' AND amount_usd_millions < 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrecognized%' THEN amount_usd_millions
            ELSE 0 
        END) AS total_expenses,

    SUM(CASE 
            WHEN financial_metric = 'Net income (loss)' AND amount_usd_millions >= 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrealized gains%' AND amount_usd_millions >= 0 THEN amount_usd_millions
            ELSE 0 
        END)
    -
    SUM(CASE 
            WHEN financial_metric = 'Net income (loss)' AND amount_usd_millions < 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrealized gains%' AND amount_usd_millions < 0 THEN amount_usd_millions
            WHEN financial_metric LIKE 'Net unrecognized%' THEN amount_usd_millions
            ELSE 0 
        END) AS net_income

FROM dataset_here
GROUP BY fiscal_year
ORDER BY fiscal_year;
-- how net income changes across years, whether the company is improving or facing declining profits.
-- How much of the revenue comes from realized vs. unrealized gains — important for investment-heavy industries.
