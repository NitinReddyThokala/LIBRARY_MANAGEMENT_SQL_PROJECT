-- LIBRARY MANAGEMENT SYSTEM PROJECT

------------------------------------------------
-- CREATE TABLES
------------------------------------------------
create database sqlproject;
USE sqlproject;

create table tbl_publisher (
publisher_name varchar(255) PRIMARY KEY,
publisher_address text,
publisher_phone varchar(15)
);

CREATE TABLE tbl_book (
book_id int primary key,
book_title varchar(255),
book_publishername varchar(255),
foreign key(book_publishername) references
tbl_publisher(publisher_name)
);

create table tbl_bookauthors(
book_authors_authorid int primary key auto_increment,
book_authors_bookid int,
book_authors_name varchar(255),
foreign key(book_authors_bookid)references tbl_book(book_id)
);

create table tbl_library_branch(
library_branchid int primary key auto_increment,
library_branchname varchar(255),
library_branchaddress text
);

create table tbl_book_copies(
book_copies_copiesid int primary key auto_increment,
book_copies_bookid int,
book_copies_branchid int,
book_copies_no_of_copies int,
foreign key(book_copies_bookid)references tbl_book(book_id),
foreign key(book_copies_branchid)references tbl_library_branch(library_branchid)
);

create table tbl_borrower(
borrower_cardno int primary key,
borrower_name varchar(255),
borrower_address text,
borrower_phone varchar(15)
);

create table tbl_book_loans(
book_loans_loansid int primary key auto_increment,
book_loans_bookid int,
book_loans_branchid int,
book_loans_cardno int,
book_loans_dateout date,
book_loans_duedate date,
foreign key(book_loans_bookid)references tbl_book(book_id),
foreign key(book_loans_branchid)references tbl_library_branch(library_branchid),
foreign key(book_loans_cardno)references tbl_borrower(borrower_cardno)
);


------------------------------------------------
-- DATA IMPORT
------------------------------------------------

-- Sample records were imported using MySQL Import Wizard

-------------------------------------------------
-- SQL QUERIES / REPORTS
-------------------------------------------------
-- 1) How many copies of the book “The Lost Tribe” are owned by the library branch whose name is “Sharpstown”?
 
SELECT 
    book_copies_no_of_copies
FROM
    tbl_book_copies bc
        JOIN
    tbl_book b ON bc.book_copies_bookid = b.book_id
        JOIN
    tbl_library_branch lb ON lb.library_branchid = bc.book_copies_branchid
WHERE
    b.book_title = 'The Lost Tribe'
        AND lb.library_branchname = 'Sharpstown';

-- 2)How many copies of the book “The Lost Tribe” are owned by each library branch?

SELECT 
    lb.library_branchname, book_copies_no_of_copies
FROM
    tbl_book_copies bc
        JOIN
    tbl_book b ON bc.book_copies_bookid = b.book_id
        JOIN
    tbl_library_branch lb ON lb.library_branchid = bc.book_copies_branchid
WHERE
    b.book_title = 'The Lost Tribe';

-- 3)Retrieve the names of all borrowers who do not have any books checked out.

SELECT 
    borrower_name
FROM
    tbl_borrower bw
        LEFT JOIN
    tbl_book_loans bl ON bw.borrower_cardno = bl.book_loans_cardno
WHERE
    bl.book_loans_cardno IS NULL;
    
    
-- 4)For each book loaned out from the “Sharpstown” branch whose Due Date is 2/3/18, retrieve the book title, borrower name, and borrower address.

SELECT 
    book_title, borrower_name, borrower_address
FROM
    tbl_borrower bw
        JOIN
    tbl_book_loans bl ON bw.borrower_cardno = bl.book_loans_cardno
        JOIN
    tbl_book b ON b.book_id = bl.book_loans_bookid
        JOIN
    tbl_library_branch lb ON lb.library_branchid = bl.book_loans_branchid
WHERE
    bl.book_loans_duedate = '2/3/18'
        AND lb.library_branchname = 'Sharpstown';
        
-- 5)For each library branch, retrieve the branch name and the total number of books loaned out from that branch.

SELECT 
    library_branchname,
    COUNT(book_loans_branchid) AS total_loaned_books
FROM
    tbl_library_branch lb
        JOIN
    tbl_book_loans bl ON lb.library_branchid = bl.book_loans_branchid
GROUP BY library_branchid;

-- 6)Retrieve the names, addresses, and number of books checked out for all borrowers who have more than 5 books checked out.

SELECT 
    borrower_name,
    borrower_address,
    COUNT(book_loans_cardno) AS people_more_than5books
FROM
    tbl_borrower bw
        JOIN
    tbl_book_loans bl ON bw.borrower_cardno = bl.book_loans_cardno
GROUP BY borrower_cardno
HAVING COUNT(book_loans_cardno) > 5;

-- 7)For each book authored by Stephen King, retrieve the title and the number of copies owned by the Central branch.

SELECT 
    book_authors_name, book_title, book_copies_no_of_copies as no_of_copies,library_branchname
FROM
    tbl_book b
        JOIN
    tbl_book_copies bc ON b.book_id = bc.book_copies_bookid
        JOIN
    tbl_library_branch lb ON lb.library_branchid = bc.book_copies_branchid
        JOIN
    tbl_bookauthors ba ON ba.book_authors_bookid = bc.book_copies_bookid
WHERE
    lb.library_branchname = 'Central'
        AND ba.book_authors_name = 'Stephen King';