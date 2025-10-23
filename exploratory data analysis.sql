-- exploratory data analysis

use world_layoffs;

select * from layoffs_staging2;

select max(total_laid_off),max(percentage_laid_off) from layoffs_staging2;

select * from layoffs_staging2
where percentage_laid_off= '100%'
order by total_laid_off desc; 

select * from layoffs_staging2
where percentage_laid_off= '100%'
order by funds_raised desc; 

-- companys with most layoffs
select company,sum(total_laid_off) sum
 from layoffs_staging2
 group by company
 order by 2 desc;
 
 -- trying to figure out the range in whihc this data is from and appears to be from 2023-2025
select min(date),max(date) from layoffs_staging2;

-- which industry have most layoffs
select industry,sum(total_laid_off) sum
 from layoffs_staging2
 group by industry
 order by 2 desc;
 
 -- countries with most layoffs
 select country,sum(total_laid_off) sum
 from layoffs_staging2
 group by country
 order by 2 desc;
 
 -- by year
 select year(`date`),sum(total_laid_off) sum
 from layoffs_staging2
 group by year(`date`)
 order by 2 desc;
 -- 2024 have most layoffs
 
 -- by stage of company 
 -- post ipo have most layoff which contains big companies 
 select stage,sum(total_laid_off) sum
 from layoffs_staging2
 group by stage
 order by 2 desc;
 
 -- percentage laidoff isnt relvent due to no of mention of total no.of ppl in the company 
 select company,sum(percentage_laid_off) sum
 from layoffs_staging2
 group by company
 order by 2 desc;
 
 select *
 from layoffs_staging2;
 
 -- here we can see which month of which year have how many laid offs
 -- it is ordered in ascending order of year and month
 select year(`date`) year,substring(`date`,6,2) month,sum(total_laid_off) sum
 from layoffs_staging2
 group by year(`date`),substring(`date`,6,2)
 order by 1,2;
 
 select substring(`date`,1,7) month,sum(total_laid_off) sum
 from layoffs_staging2
 group by month
 order by 1;
 
 
 -- rolling total 
 with rolling_total as (
 select substring(`date`,1,7) `month`,sum(total_laid_off) sum_laid
 from layoffs_staging2
 group by month
 order by 1
 )
 select `month`,sum_laid,sum(sum_laid) over(order by `month`)
 from rolling_total
 order by month;
 
 
 with rolling_total as (
 select substring(`date`,1,7) `month`,sum(total_laid_off) sum_laid
 from layoffs_staging2
 group by month
 order by 1
 )
 select `month`,sum_laid,sum(sum_laid) over(order by `month`)
 from rolling_total
 order by month;
 
 
 -- by year
 with rolling_total as (
 select substring(`date`,1,7) `month`,sum(total_laid_off) sum_laid
 from layoffs_staging2
 where year(`date`)=2023
 group by month
 order by 1
 )
 select `month`,sum_laid,sum(sum_laid) over(order by `month`)
 from rolling_total
 order by month;
 
 
 -- by country
 
 -- Step 1: Create a Common Table Expression (CTE) to calculate 
-- the total percentage of layoffs per company for each year
WITH rolling_total AS (
  SELECT 
    company,
    YEAR(`date`) AS layoff_year,                     -- Extract the year from the date column
    SUM(percentage_laid_off) AS sum_laid             -- Sum of layoffs (in percentage) per company per year
  FROM layoffs_staging2
  GROUP BY company, YEAR(`date`)                     -- Group by company and year to get yearly totals
)

-- Step 2: Select from the CTE and calculate a running (cumulative) total
SELECT 
  company,
  layoff_year,
  sum_laid,                                          -- Yearly layoffs per company
  SUM(sum_laid) OVER (PARTITION BY company 
                      ORDER BY layoff_year) AS rolling_total  -- Cumulative layoffs up to that year per company
FROM rolling_total
ORDER BY company, layoff_year;                       -- Final output sorted by company and year




-- top 5 companies with most layoffs in a year in descending order
with company_year(company,years,sum_laid) as
(
select 
company,YEAR(`date`),SUM(total_laid_off)
from layoffs_staging2
group by company,YEAR(`date`)
),
company_year_rank as
(
select * , dense_rank() over(partition by years order by sum_laid desc) as ranking
from company_year
)
select * from company_year_rank
where ranking<6;



