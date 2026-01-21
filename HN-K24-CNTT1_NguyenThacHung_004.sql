drop database HN_K24_CNTT1_NguyenThacHung_004;
create database HN_K24_CNTT1_NguyenThacHung_004;
use HN_K24_CNTT1_NguyenThacHung_004;

create table Readers (
reader_id int primary key,
full_name varchar(100),
email varchar(100) unique,
phone_number int,
created_at date 
);

create table Membership_Details (
card_number varchar(100) primary key,
reader_id int,
foreign key (reader_id) references Readers(reader_id),
member_rank enum ('Standard', 'VIP'),
expiry_date date ,
citizen_id int unique
);

create table Categories (
category_id int primary key,
category_name varchar(100),
description varchar (100)
);

create table Books (
book_id	int primary key,
category_id int,
title varchar(100), 
author varchar(100),
foreign key (category_id) references Categories(category_id),	
price int,
stock_quantity int
);

create table Loan_Records (
loan_id int	primary key,
reader_id int,
book_id int,
foreign key (reader_id) references Readers(reader_id),
foreign key (book_id) references Books(book_id),	
borrow_date	date, 
due_date date,
return_date date
); 

insert into Readers (reader_id, full_name, email, phone_number, created_at) values
(1,	'Nguyen Van A',	'anv@gmail.com', 901234567, '2022-01-15'),
(2,	'Tran Thi B', 'btt@gmail.com', 912345678, '2022-05-20'),
(3,	'Le Van C',	'cle@yahoo.com', 922334455,	'2023-02-10'),
(4,	'Pham Minh D', 'dpham@hotmail.com', 933445566, '2023-05-11'),
(5,	'Hoang Anh E', 'ehoang@gmail.com', 944556677, '2024-01-12');

insert into Membership_Details (card_number, reader_id, member_rank, expiry_date, citizen_id) values
('CARD-001', 1, 'Standard', '2025-01-15', 123456789),
('CARD-002', 2,	'VIP', '2025-05-20', 234567890),
('CARD-003', 3,	'Standard',	'2024-02-10', 345678901),
('CARD-004', 4,	'VIP',	'2025-11-05', 456789012),
('CARD-005', 5,	'Standard',	'2026-01-12', 567890123);

insert into Categories (category_id, category_name, description) values
(1, 'IT', 'Sách về công nghệ thông tin và lập trình'),
(2,	'Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
(3,	'Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ'),
(4,	'Ngoai Ngu', 'Sách học tiếng Anh, Nhật, Hàn'),
(5,	'Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');

insert into Books (book_id,	title, author, category_id, price, stock_quantity) values
(1, 'Clean Code',	'Robert C. Martin',	1,	450000, 10),
(2, 'Dac Nhan Tam',	'Dale Carnegie',	2,	150000,	50),
(3, 'Harry Potter 1',	'J.K. Rowling',	3,	250000,	5),
(4, 'IELTS Reading',	'Cambridge',	4,	180000,	0),
(5, 'Dai Viet Su Ky',	'Le Van Huu',	5,	300000,	20);

insert into Loan_Records (loan_id, reader_id, book_id, borrow_date, due_date, return_date) values
(101, 1, 1,	'2023-11-15', '2023-11-22',	'2023-11-20'),
(102, 2, 2,	'2023-12-1', '2023-12-08',	'2023-12-5'),
(103, 1, 3,	'2024-01-10', '2024-01-17',	NULL),
(104, 3, 4,	'2023-05-20', '2023-05-27',	NULL),
(105, 4, 1,	'2024-01-18', '2024-01-25',	NULL);

update Loan_Records
set due_date = due_date
where return_date is null;

alter table Loan_Records;

select 
b.book_id, b.title, b.price
from Books b
join Categories c on b.category_id = c.category_id
where c.category_name = 'IT' and b.price >  200000;

select
reader_id, full_name, email
from Readers where email like '%@gmail.com';

select *
from Books
order by price desc
limit 5 offset 3;

select 
l.loan_id, r.full_name, b.title, l.borrow_date, l.return_date
from Loan_Records l
join Readers r on l.reader_id = r.reader_id
join Books b on l.book_id = b.book_id
where return_date is null;

-- select r.full_name
-- from Readers r
-- join Membership_Details m on r.reader_id = m.reader_id
-- join Loan_Records l on r.reader_id = l.reader_id 
-- join Books b on l.books_id = b.books_id
-- where r.reader_id = 'VIP' and b.price < 3000000;

delimiter //

create procedure sp_check_availability(
in p_book_id int,
out p_message varchar(100)
)
begin 
select * 
from Books b
where b.book_id = p_book_id
if b.stock_quantity = 0 then
set p_message = 'Hết hàng'
else b.stock_quantity > 0 and b.stock_quantity <= 5 then
set p_message = 'Sắp hết'
else b.stock_quantity > 5 then
set p_message = 'Còn hàng'
end if
end$$

delimiter ;

delimiter //

create procedure sp_return_book_transaction (in p_loan_id int)
begin 
select * 
from Loan_Records l
join Books on l.book_id = b.book_id
where l.loan_id = p_loan_id
if l.return_date is null then
rollback
else 
set l.return_date = curdate()
set b.stock_quantity = b.stock_quantity + 1 
commit
end if
end$$

delimiter ;
