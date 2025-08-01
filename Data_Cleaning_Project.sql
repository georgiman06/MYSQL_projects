-- Data Cleaning Project


-- 1. Remove Duplicates

SELECT* 
FROM layoffs;

SELECT* 
FROM layoffs;

CREATE table layoffs_staging_main
LIKE layoffs;

SELECT * 
FROM layoffs_staging_main;

INSERT layoffs_staging_main
SELECT * 
from layoffs;

SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY company, location, industry , total_laid_off,  percentage_laid_off, `date`) AS row_num
FROM layoffs_staging_main;

SELECT * 
FROM layoffs_staging_main;


WITH duplicate_cte AS 
(
SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY company, location, industry , total_laid_off,  percentage_laid_off, `date`) AS row_num
FROM layoffs_staging_main
)
SELECT * 
FROM duplicate_cte
WHERE row_num > 1;


WITH duplicate_cte AS 
(
SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY company, location, industry , total_laid_off,  percentage_laid_off, 
`date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging_main
)
DELETE 
FROM duplicate_cte
WHERE row_num > 1;


CREATE TABLE `layoffs_staging_main2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


SELECT*
FROM layoffs_staging_main2;

INSERT INTO layoffs_staging_main2
SELECT *, 
ROW_NUMBER() OVER (
PARTITION BY company, location, industry , total_laid_off,  percentage_laid_off, 
`date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging_main;

DELETE 
FROM layoffs_staging_main2
WHERE row_num > 1;

SELECT *
FROM layoffs_staging_main2;

-- STANDARDIZING DATA ----------------------------------------------------


SELECT company , TRIM(Company)
FROM layoffs_staging_main2;

UPDATE  layoffs_staging_main2
SET company = TRIM(company);


SELECT DISTINCT industry
FROM layoffs_staging_main2 ;

SELECT *
FROM layoffs_staging_main2
WHERE industry LiKE 'Crypto%';

UPDATE layoffs_staging_main2
SET industry = 'Crypto'
WHERE industry LIKE  'Crypto%';

SELECT DISTINCT country 
FROM layoffs_staging_main2
ORDER BY 1;



SELECT distinct country , TRIM(TRAILING '.' FROM country)
FROM layoffs_staging_main2 date
ORDER BY 1;

UPDATE layoffs_staging_main2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

SELECT `date`
FROM layoffs_staging_main2;

UPDATE layoffs_staging_main2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging_main2
MODIFY COLUMN `date` DATE;

-- 3. Look at Null Values----------------------------------------------------------------------------------


SELECT *
FROM layoffs_staging_main2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

UPDATE layoffs_staging_main2
SET industry = null
WHERE industry = '';


SELECT  *
FROM layoffs_staging_main2 
WHERE industry IS NULL
OR industry = '';


SELECT *
FROM layoffs_staging_main2 
WHERE company = 'Bally% ';

SELECT t1.industry,t2.industry
FROM layoffs_staging_main2 t1
JOIN layoffs_staging_main2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS null OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging_main2 t1
JOIN layoffs_staging_main2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS null OR t1.industry = '')
AND t2.industry IS NOT NULL;

SELECT *
FROM layoffs_staging_main2;

-- 4. Remove any columns and rows-------------------------------------------------------------

SELECT *
FROM layoffs_staging_main2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE
FROM layoffs_staging_main2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT* 
FROM layoffs_staging_main2;

ALTER TABLE layoffs_staging_main2
DROP COLUMN row_num;



