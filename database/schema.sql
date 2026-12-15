CREATE DATABASE IF NOT EXISTS LibraryDB CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE LibraryDB;

CREATE TABLE members (
 member_id INT AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(60) NOT NULL, last_name VARCHAR(60) NOT NULL,
 email VARCHAR(150) NOT NULL UNIQUE, phone VARCHAR(30),
 joined_at DATE NOT NULL DEFAULT (CURRENT_DATE),
 status ENUM('active','suspended','closed') NOT NULL DEFAULT 'active',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE authors (
 author_id INT AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(80) NOT NULL, last_name VARCHAR(80) NOT NULL,
 birth_date DATE
) ENGINE=InnoDB;

CREATE TABLE categories (
 category_id INT AUTO_INCREMENT PRIMARY KEY,
 category_name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE books (
 book_id INT AUTO_INCREMENT PRIMARY KEY,
 isbn CHAR(13) NOT NULL UNIQUE, title VARCHAR(200) NOT NULL,
 publisher VARCHAR(120), publication_year SMALLINT UNSIGNED,
 language_code CHAR(2) NOT NULL DEFAULT 'en',
 CHECK (publication_year IS NULL OR publication_year BETWEEN 1450 AND 2100)
) ENGINE=InnoDB;

CREATE TABLE book_authors (
 book_id INT NOT NULL, author_id INT NOT NULL,
 PRIMARY KEY(book_id,author_id),
 FOREIGN KEY(book_id) REFERENCES books(book_id) ON DELETE CASCADE ON UPDATE CASCADE,
 FOREIGN KEY(author_id) REFERENCES authors(author_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE book_categories (
 book_id INT NOT NULL, category_id INT NOT NULL,
 PRIMARY KEY(book_id,category_id),
 FOREIGN KEY(book_id) REFERENCES books(book_id) ON DELETE CASCADE ON UPDATE CASCADE,
 FOREIGN KEY(category_id) REFERENCES categories(category_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE book_copies (
 copy_id INT AUTO_INCREMENT PRIMARY KEY, book_id INT NOT NULL,
 barcode VARCHAR(40) NOT NULL UNIQUE, shelf_location VARCHAR(30),
 copy_status ENUM('available','loaned','lost','maintenance') NOT NULL DEFAULT 'available',
 FOREIGN KEY(book_id) REFERENCES books(book_id) ON DELETE RESTRICT ON UPDATE CASCADE,
 INDEX idx_copy_book_status(book_id,copy_status)
) ENGINE=InnoDB;

CREATE TABLE librarians (
 librarian_id INT AUTO_INCREMENT PRIMARY KEY,
 full_name VARCHAR(120) NOT NULL, email VARCHAR(150) NOT NULL UNIQUE,
 active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE loans (
 loan_id INT AUTO_INCREMENT PRIMARY KEY, copy_id INT NOT NULL,
 member_id INT NOT NULL, librarian_id INT,
 loaned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 due_at DATETIME NOT NULL, returned_at DATETIME,
 FOREIGN KEY(copy_id) REFERENCES book_copies(copy_id) ON DELETE RESTRICT,
 FOREIGN KEY(member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
 FOREIGN KEY(librarian_id) REFERENCES librarians(librarian_id) ON DELETE SET NULL,
 CHECK(due_at > loaned_at),
 INDEX idx_loan_member(member_id), INDEX idx_loan_due_returned(due_at,returned_at)
) ENGINE=InnoDB;

CREATE TABLE reservations (
 reservation_id INT AUTO_INCREMENT PRIMARY KEY, book_id INT NOT NULL,
 member_id INT NOT NULL, reserved_at DATETIME DEFAULT CURRENT_TIMESTAMP,
 reservation_status ENUM('waiting','fulfilled','cancelled') DEFAULT 'waiting',
 FOREIGN KEY(book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
 FOREIGN KEY(member_id) REFERENCES members(member_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE OR REPLACE VIEW v_book_catalog AS
SELECT b.book_id,b.isbn,b.title,b.publisher,b.publication_year,
 GROUP_CONCAT(DISTINCT CONCAT(a.first_name,' ',a.last_name)) AS authors,
 GROUP_CONCAT(DISTINCT c.category_name) AS categories,
 COUNT(DISTINCT CASE WHEN cp.copy_status='available' THEN cp.copy_id END) AS available_copies,
 COUNT(DISTINCT cp.copy_id) AS total_copies
FROM books b
LEFT JOIN book_authors ba ON ba.book_id=b.book_id
LEFT JOIN authors a ON a.author_id=ba.author_id
LEFT JOIN book_categories bc ON bc.book_id=b.book_id
LEFT JOIN categories c ON c.category_id=bc.category_id
LEFT JOIN book_copies cp ON cp.book_id=b.book_id
GROUP BY b.book_id,b.isbn,b.title,b.publisher,b.publication_year;

DELIMITER &&
CREATE PROCEDURE sp_return_copy(IN p_loan_id INT)
BEGIN
 DECLARE v_copy_id INT DEFAULT NULL;
 START TRANSACTION;
 SELECT copy_id INTO v_copy_id FROM loans
 WHERE loan_id=p_loan_id AND returned_at IS NULL FOR UPDATE;
 IF v_copy_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Loan missing or already returned';
 END IF;
 UPDATE loans SET returned_at=NOW() WHERE loan_id=p_loan_id;
 UPDATE book_copies SET copy_status='available' WHERE copy_id=v_copy_id;
 COMMIT;
END &&
DELIMITER ;
