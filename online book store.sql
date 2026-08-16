create database OnlineBookstore;

drop table if exists books;
create table books(
	Book_ID	serial primary key,
	Title varchar(100),
	Author varchar(100),
	Genre varchar(50),
	Published_Year int,
	Price numeric (10,2),
	Stock int
);
drop table if exists customers;
create table customers(
	Customer_ID serial primary key,
	Name varchar(100),
	Email varchar(100),
	Phone varchar(15),
	City varchar(50),
	Country varchar(150)
);
drop table if exists orders;
create table orders(
	Order_ID serial primary key,
	Customer_ID int references customers(Customer_ID),
	Book_ID int references books(Book_ID),
	Order_Date date,
	Quantity int,
	Total_Amount numeric(10,2)
);

select * from books;
select * from customers;
select * from orders;

COPY Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock) 
FROM 'D:\sql files\project\Books.csv' 
CSV HEADER;

COPY Customers(Customer_ID, Name, Email, Phone, City, Country) 
FROM 'D:\sql files\project\Customers.csv' 
CSV HEADER;

COPY Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount) 
FROM 'D:\sql files\project\Orders.csv' 
CSV HEADER;


--_-_-_-_-_-_-_-_-_-_-Basic Questions-_-_-_-_-_-_-_-_-_-_-_-_-_
-- 1) Retrieve all books in the "Fiction" genre:
select * from books
where genre = 'Fiction';

-- 2) Find books published after the year 1950:
select * from books
where published_year > 1950;

-- 3) List all customers from the Canada:
select * from customers
where city = 'Canada';

-- 4) Show orders placed in November 2023:
select * from orders
where order_date between '2023-11-01' and '2023-11-30' ;

-- 5) Retrieve the total stock of books available:
select sum(stock) as total_stock
from books;

-- 6) Find the details of the most expensive book:
select *
from books
order by price desc limit 1;

-- 7) Show all customers who ordered more than 1 quantity of a book:
select * from orders
where quantity>1;

-- 8) Retrieve all orders where the total amount exceeds $20:
select * from orders
where total_amount>20;

-- 9) List all genres available in the Books table:
select distinct genre from books;

-- 11) Calculate the total revenue generated from all orders:
select sum(total_amount) as total_revenue
from orders;


--_-_-_-_-_-_-_-_-_-_-Advance Questions-_-_-_-_-_-_-_-_-_-_-_-_-_

-- 1) Retrieve the total number of books sold for each genre:
select * from orders;
select b.genre, sum(o.quantity) as total_books_sold 
from orders o
join books b on o.book_id = b.book_id
group by b.genre;

-- 2) Find the average price of books in the "Fantasy" genre:
select avg(price) as average_price
from books
where genre='Fantasy';

-- 3) List customers who have placed at least 2 orders:
select o.customer_id, c.name, count(o.Order_id) as Order_count
from orders o
join customers  c on o.customer_id=c.customer_id
group by o.customer_id, c.name
having count(Order_id)>=2;

-- 4) Find the most frequently ordered book:
select o.Book_id, b.title, count(o.order_id) as ORDER_COUNT
from orders o
join books b on o.book_id=b.book_id
group by o.book_id, b.title
order by ORDER_COUNT desc limit 1;

-- 5) Show the top 3 most expensive books of 'Fantasy' Genre :
select * from books
where genre ='Fantasy'
order by price desc limit 3;

-- 6) Retrieve the total quantity of books sold by each author:
select b.author, sum(o.quantity) as Total_Books_Sold
from orders o
join books b on o.book_id=b.book_id
group by b.Author;

--7) List the cities where customers who spent over $30 are located:
select distinct c.city, total_amount
from orders o
join customers c on o.customer_id=c.customer_id
where o.total_amount > 30;

-- 8) Find the customer who spent the most on orders:
select c.customer_id, c.name, sum(o.total_amount) as Total_Spent
from orders o
join customers c ON o.customer_id=c.customer_id
group by c.customer_id, c.name
order by Total_spent desc limit 1;

--9) Calculate the stock remaining after fulfilling all orders:

select b.book_id, b.title, b.stock, coalesce (sum(o.quantity),0) as Order_quantity,  
	b.stock- coalesce(sum(o.quantity),0) as Remaining_Quantity
from books b
left join orders o on b.book_id=o.book_id
group by b.book_id order by b.book_id;