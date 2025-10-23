# SQL Exploratory Data Analysis (EDA) – Company Layoffs Dataset

This project explores global company layoff data using **MySQL Workbench**.  
The goal is to identify trends, patterns, and outliers related to layoffs across different companies, industries, and time periods.

## Objective
To perform initial **Exploratory Data Analysis (EDA)** on the layoffs dataset, understand its structure, and uncover meaningful insights such as:
- Which companies and industries were most affected  
- How layoffs changed over time  
- Any interesting patterns or anomalies in the data  

## Dataset
- **Source:** Kaggle – Global Layoffs Dataset  
- **Format:** CSV imported into MySQL Workbench  
- **Contents:** Company names, dates, locations, industries, and layoff percentages  

## Tools Used
- MySQL 8.0  
- MySQL Workbench  
- SQL  

## Analysis Performed
1. Explored the dataset to understand structure and column types  
2. Looked for trends and patterns by **company**, **industry**, and **year**  
3. Identified **outliers** or unusual layoff trends  
4. Used aggregate functions and window functions for deeper insight  
   - Example: Calculating yearly layoffs and cumulative (rolling) totals per company  

## Example Query (Rolling Total by Company)
```sql
WITH rolling_total AS (
  SELECT 
    company,
    YEAR(`date`) AS layoff_year,
    SUM(percentage_laid_off) AS sum_laid
  FROM layoffs_staging2
  GROUP BY company, YEAR(`date`)
)
SELECT 
  company,
  layoff_year,
  sum_laid,
  SUM(sum_laid) OVER (PARTITION BY company ORDER BY layoff_year) AS rolling_total
FROM rolling_total
ORDER BY company, layoff_year;
