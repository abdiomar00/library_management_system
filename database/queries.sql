USE LibraryDB;

-- CRUD
INSERT INTO members(first_name,last_name,email) VALUES('Noah','Svensson','noah@example.com');
SELECT * FROM members;
UPDATE members SET phone='070-9999999' WHERE member_id=1;
DELETE FROM reservations WHERE reservation_id=99999;

-- WHERE, LIKE, ORDER BY and pagination
SELECT book_id,title FROM books WHERE title LIKE '%Harry%'
ORDER BY title LIMIT 5 OFFSET 0;

-- JOIN: loans with member, copy and book details
SELECT l.loan_id,m.first_name,m.last_name,b.title,l.loaned_at,l.due_at,l.returned_at
FROM loans l JOIN members m ON m.member_id=l.member_id
JOIN book_copies cp ON cp.copy_id=l.copy_id
JOIN books b ON b.book_id=cp.book_id ORDER BY l.loaned_at DESC;

-- GROUP BY, HAVING and aggregate function
SELECT b.title,COUNT(l.loan_id) AS times_borrowed
FROM books b JOIN book_copies cp ON cp.book_id=b.book_id
JOIN loans l ON l.copy_id=cp.copy_id
GROUP BY b.book_id,b.title HAVING COUNT(l.loan_id)>=1
ORDER BY times_borrowed DESC;

-- COUNT, SUM, AVG, CASE and date functions
SELECT COUNT(*) AS all_loans,
 SUM(returned_at IS NULL) AS active_loans,
 AVG(DATEDIFF(COALESCE(returned_at,NOW()),loaned_at)) AS average_days,
 SUM(CASE WHEN due_at<NOW() AND returned_at IS NULL THEN 1 ELSE 0 END) AS overdue
FROM loans;

-- Subquery: titles borrowed more than once
SELECT title FROM books WHERE book_id IN
 (SELECT cp.book_id FROM book_copies cp JOIN loans l ON l.copy_id=cp.copy_id
  GROUP BY cp.book_id HAVING COUNT(*)>1);

-- CTE
WITH overdue AS (
 SELECT loan_id,member_id,copy_id,due_at FROM loans
 WHERE returned_at IS NULL AND due_at<NOW()
)
SELECT * FROM overdue;

-- Window function: rank titles by borrowing count
WITH totals AS (
 SELECT b.book_id,b.title,COUNT(l.loan_id) AS loan_count
 FROM books b LEFT JOIN book_copies cp ON cp.book_id=b.book_id
 LEFT JOIN loans l ON l.copy_id=cp.copy_id GROUP BY b.book_id,b.title
)
SELECT title,loan_count,DENSE_RANK() OVER(ORDER BY loan_count DESC) AS popularity_rank
FROM totals;

-- VIEW
SELECT * FROM v_book_catalog ORDER BY title;

-- INDEX and query plan
CREATE INDEX idx_books_title ON books(title);
EXPLAIN ANALYZE SELECT * FROM books WHERE title LIKE 'Harry%';

-- Stored procedure
CALL sp_return_copy(3);

-- Transaction practice: run separately, verify affected rows before COMMIT.
START TRANSACTION;
SELECT copy_status FROM book_copies WHERE copy_id=2 FOR UPDATE;
UPDATE book_copies SET copy_status='loaned'
 WHERE copy_id=2 AND copy_status='available';
-- Insert loan only after confirming the update affected exactly one row.
INSERT INTO loans(copy_id,member_id,librarian_id,due_at)
 VALUES(2,1,1,NOW()+INTERVAL 14 DAY);
COMMIT;
-- Use ROLLBACK instead of COMMIT if any validation/statement fails.
