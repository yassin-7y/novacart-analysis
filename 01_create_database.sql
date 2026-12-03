CREATE DATABASE NovaCart;
use NovaCart ;

CREATE TABLE Customers (
	CustomerID int primary key auto_increment ,
    FullName nvarchar(100) not null ,
    Email varchar(150) not null unique ,
    Phone varchar(20) not null ,
    Address nvarchar(250) not null ,
    Joindate date not null DEFAULT (CURRENT_DATE)
) ;

CREATE TABLE Categories (
	CategoryID int primary key auto_increment ,
	CategoryName nvarchar(100) not null unique
);

CREATE TABLE Products (
	ProductID int primary key auto_increment ,
    CategoryID int not null ,
    productName nvarchar(200) not null ,
	Price decimal(10,2) not null ,
	StockQuantity int not null default 0 ,
constraint fk_categoryID foreign key (CategoryID)
	references Categories (CategoryID) ,
check (price >= 0),
check (StockQuantity >= 0)    
);

CREATE TABLE Orders (
	OrderID int primary key auto_increment ,
    CustomerID int not null ,
    OrderDate Date not null default (CURRENT_DATE) ,
	Status varchar(20) not null default "Pending" ,
constraint fk_customerID foreign key (CustomerID) 
	references Customers (CustomerID),
check(Status IN ('Pending' , 'Shipped' ,'Delivered' , 'Cancelled'))
);

CREATE TABLE Orderitems(
	OrderItemsID int primary key auto_increment,
	OrderID int not null ,
    ProductID int not null ,
    Quantity int not null ,
    UnitPrice decimal(10,2) not null ,
constraint fk_orderId foreign key (OrderID)
	references Orders (OrderID) ,
constraint fk_productID foreign key (ProductID)
	references Products (ProductID) ,
CONSTRAINT uq_order_product UNIQUE (OrderID, ProductID) ,
check(Quantity > 0) ,
check(Unitprice >= 0)
);

CREATE TABLE Payment (
	PaymentID int primary key auto_increment ,
    OrderID int not null unique ,
	paymentDate datetime not null ,
    Amount decimal(10,2) not null ,
    Method varchar(30) not null ,
constraint fk_payment_order foreign key (OrderID)
	references Orders (OrderID) ,
check(Amount >= 0) ,
check(Method in ('Credit Card' , 'PayPal' , 'COD'))
);

CREATE TABLE Reviews (
	ReviewID int primary key auto_increment ,
    CustomerID int not null ,
    ProductID int not null ,
    Rating tinyint not null ,
	Comment nvarchar(500) null ,
    ReviewDAte Date not null default (current_date) ,
constraint fk_customerid_ foreign key (CustomerID)
	references Customers (CustomerID) ,
constraint fk_productid_ foreign key (ProductID)
	references Products (ProductID) ,
constraint uq_customer_product unique (CustomerID , ProductID) ,
check(Rating between 1 and 5)
);

