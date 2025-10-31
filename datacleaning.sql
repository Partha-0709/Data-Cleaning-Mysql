-- Data cleaning

-- 1. Remove Duplicates (take backup)
-- 2. Standardize the Data
-- 3. Handle Null values or Blank Values ( if possible populate)
-- 4. Remove unwanted columns or rows


create table layoffs_stg1 
like layoffs ; 


insert layoffs_stg1
select * 
from layoffs ; 

select * from layoffs_stg1 ;

select count(*) from layoffs_stg1 ; 

/*
select * , row_number() over( partition by company ,location ,industry ,total_laid_off ,percentage_laid_off ,`date` ,stage,country ,funds_raised_millions) as row_num 
from layoff_staging ; */



with duplicate_cte as (
select * , row_number() over( partition by company ,location ,industry ,total_laid_off ,percentage_laid_off ,`date` ,stage,country ,funds_raised_millions) as row_num 
from layoffs_stg1 )

select * from duplicate_cte
where row_num >1 ;   


select count(*) from layoffs_stg1 ;  



CREATE TABLE `layoffs_stg2` (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci; */

insert into layoffs_stg2 
select * , row_number() over( partition by company ,location ,industry ,total_laid_off ,percentage_laid_off ,`date` ,stage,country ,funds_raised_millions) as row_num 
from layoffs_stg1; 

/*
SET SQL_SAFE_UPDATES = 0; */

DELETE FROM layoffs_stg2
WHERE row_num > 1;

/*
SET SQL_SAFE_UPDATES = 1; */

select * from layoffs_stg2 
where row_num > 1 ;

select company ,(trim(company))
from layoffs_stg2 ;

update layoffs_stg2	
set company = trim(company) ;

select *
from layoffs_stg2 
where industry like "crypto%" ;

 
update layoffs_stg2 
set industry ="Crypto" 
where industry like "crypto%" ; 

select distinct country , trim(trailing '.' from country)
from layoffs_stg2 
order by 1 ;

update layoffs_stg2 
set country = trim(trailing '.' from country)
where country like "United States%" ;

select *
from layoffs_stg2 ;

select `date` 
from layoffs_stg2;


update layoffs_stg2
set `date` = str_to_date(`date` , '%m/%d/%Y');


alter table layoffs_stg2 
modify column `date` DATE ;


select * from layoffs_stg2 
where industry is null or industry = "" ;

update layoffs_stg2
set industry = NULL
where industry ='' ;

select * 
from layoffs_stg2 
where company ='Airbnb' ;


select t1.industry , t2.industry 
from layoffs_stg2 t1
join layoffs_stg2 t2 on t1.company =t2.company
and t1.location = t2.location 
where t1.industry is null 
and t2.industry is not null ; 

update layoffs_stg2 t1
join layoffs_stg2 t2 
on t1.company =t2.company 
set t1.industry = t2.industry 
where t1.industry is null 
and t2.industry is not null ;

select *
from layoffs_stg2
where total_laid_off is null 
and percentage_laid_off is null ;

delete 
from layoffs_stg2
where total_laid_off is null 
and percentage_laid_off is null ;

select * from layoffs_stg2 ;

alter table layoffs_stg2
drop column row_num ;

