-- Separate analytical database: small star-schema example
CREATE DATABASE IF NOT EXISTS library_dw;
USE library_dw;

CREATE TABLE dim_book(
 book_key INT AUTO_INCREMENT PRIMARY KEY,
 source_book_id INT NOT NULL UNIQUE,title VARCHAR(200) NOT NULL,publisher VARCHAR(120)
);
CREATE TABLE dim_member(
 member_key INT AUTO_INCREMENT PRIMARY KEY,
 source_member_id INT NOT NULL UNIQUE,member_name VARCHAR(130) NOT NULL
);
CREATE TABLE dim_date(
 date_key INT PRIMARY KEY,full_date DATE NOT NULL,year_num SMALLINT NOT NULL,month_num TINYINT NOT NULL
);
CREATE TABLE fact_loan(
 loan_key BIGINT AUTO_INCREMENT PRIMARY KEY,source_loan_id INT NOT NULL UNIQUE,
 book_key INT NOT NULL,member_key INT NOT NULL,loan_date_key INT NOT NULL,
 loan_count INT NOT NULL DEFAULT 1,
 FOREIGN KEY(book_key) REFERENCES dim_book(book_key),
 FOREIGN KEY(member_key) REFERENCES dim_member(member_key),
 FOREIGN KEY(loan_date_key) REFERENCES dim_date(date_key)
);

-- ETL: extract from OLTP, transform names/date keys, load dimensions and fact
INSERT IGNORE INTO dim_book(source_book_id,title,publisher)
 SELECT book_id,title,publisher FROM library_db.books;
INSERT IGNORE INTO dim_member(source_member_id,member_name)
 SELECT member_id,CONCAT(first_name,' ',last_name) FROM library_db.members;
INSERT IGNORE INTO dim_date(date_key,full_date,year_num,month_num)
 SELECT DISTINCT DATE_FORMAT(loaned_at,'%Y%m%d')+0,DATE(loaned_at),YEAR(loaned_at),MONTH(loaned_at)
 FROM library_db.loans;
INSERT IGNORE INTO fact_loan(source_loan_id,book_key,member_key,loan_date_key)
 SELECT l.loan_id,db.book_key,dm.member_key,DATE_FORMAT(l.loaned_at,'%Y%m%d')+0
 FROM library_db.loans l
 JOIN library_db.book_copies cp ON cp.copy_id=l.copy_id
 JOIN dim_book db ON db.source_book_id=cp.book_id
 JOIN dim_member dm ON dm.source_member_id=l.member_id;

SELECT db.title,dd.year_num,dd.month_num,SUM(f.loan_count) AS loans
FROM fact_loan f JOIN dim_book db ON db.book_key=f.book_key
JOIN dim_date dd ON dd.date_key=f.loan_date_key
GROUP BY db.title,dd.year_num,dd.month_num;

-- Snowflake schema: normalize dimension details (e.g. publisher) into
-- a separate publisher dimension when publisher attributes need independent analysis.
