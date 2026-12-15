5USE LibraryDB;
INSERT INTO members(first_name,last_name,email,phone) VALUES
('Sara','Andersson','sara@example.com','070-1111111'),
('Ali','Hassan','ali@example.com','070-2222222'),
('Emma','Johansson','emma@example.com','070-3333333'),
('Omar','Khan','omar@example.com','070-4444444');

INSERT INTO authors(first_name,last_name,birth_date) VALUES
('Astrid','Lindgren','1907-11-14'),('George','Orwell','1903-06-25'),
('J.K.','Rowling','1965-07-31'),('Selma','Lagerlof','1858-11-20'),
('Tove','Jansson','1914-08-09');

INSERT INTO categories(category_name) VALUES
('Children'),('Fantasy'),('Classic'),('Fiction'),('Adventure');

INSERT INTO books(isbn,title,publisher,publication_year,language_code) VALUES
('9789129701234','Pippi Longstocking','Raben & Sjogren',1945,'sv'),
('9780451524935','Nineteen Eighty-Four','Signet Classics',1949,'en'),
('9780747532699','Harry Potter and the Philosophers Stone','Bloomsbury',1997,'en'),
('9789113061200','The Wonderful Adventures of Nils','Bonnier',1906,'sv'),
('9780140301694','Comet in Moominland','Puffin',1946,'en');

INSERT INTO book_authors VALUES (1,1),(2,2),(3,3),(4,4),(5,5);
INSERT INTO book_categories VALUES
(1,1),(1,5),(2,3),(2,4),(3,2),(3,5),(4,1),(4,3),(5,1),(5,2),(5,5);

INSERT INTO book_copies(book_id,barcode,shelf_location) VALUES
(1,'BC-0001','A1'),(1,'BC-0002','A1'),(2,'BC-0003','B2'),(2,'BC-0004','B2'),
(3,'BC-0005','C1'),(3,'BC-0006','C1'),(4,'BC-0007','A2'),(5,'BC-0008','C2');

INSERT INTO librarians(full_name,email) VALUES
('Lina Berg','lina@library.local'),('Erik Nilsson','erik@library.local');

INSERT INTO loans(copy_id,member_id,librarian_id,loaned_at,due_at,returned_at) VALUES
(1,1,1,NOW()-INTERVAL 30 DAY,NOW()-INTERVAL 16 DAY,NOW()-INTERVAL 18 DAY),
(3,2,1,NOW()-INTERVAL 20 DAY,NOW()-INTERVAL 6 DAY,NOW()-INTERVAL 5 DAY),
(5,3,2,NOW()-INTERVAL 5 DAY,NOW()+INTERVAL 9 DAY,NULL);
UPDATE book_copies SET copy_status='loaned' WHERE copy_id=5;

INSERT INTO reservations(book_id,member_id) VALUES(3,4),(1,2);
