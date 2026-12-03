use novacart ;

-- Display all customers
select * from customers ;

-- Display the names, categories, and prices of all products
select 
	p.productName ,
    p.Price ,
    p.CategoryID,
    c.CategoryName
from products p 
left join categories as c on p.CategoryID = c.CategoryID ;

-- Display all products whose price is greater than 5000
select * from products
where price > 5000 ;

-- Display all delivered orders
select * from orders 
where status = 'Delivered' ;

-- Display all customers ordered by their join date (newest first)
select * from customers 
order by Joindate DESC ;

-- Display the total number of customers
select count(*) as NumberOfCustomers from customers ;

-- Display the average product price
select round(avg(Price),2) as AVGP_PRICE from products ;

-- Display the highest and lowest product prices
select 
	max(Price) as HighestPrice ,
    min(Price) as LowestPrice 
from products ;

-- Display the total stock quantity available
select 
coalesce(sum(StockQuantity),0) as TotalQuantity 
from products ;

-- Display the total amount received from all payments
select
coalesce(sum(Amount),0) as TotalAmount
from payment ;

-- Display the number of orders for each order status
select 
status,
count(OrderID) as NumbersOfOrders
from orders
group by status ;

-- Display the total payment amount for each payment method
select 
Method ,
sum(Amount) as TotalAmount 
from payment
group by Method ;

-- Display the total sales amount for each order
select 
OrderID ,
sum(Quantity * UnitPrice) as TotalSales
from orderitems
group by OrderID ;

-- Display orders whose total sales exceed 5000
select
OrderID ,
sum(Quantity * UnitPrice) as TotalSales 
from orderitems
group by OrderID
having sum(Quantity * UnitPrice) > 5000 ;

-- Display the number of reviews for each product
select 
r.ProductID ,
p.productName ,
count(r.ReviewID) as NumberOfReviews 
from reviews r 
left join products as p on r.ProductID = p.ProductID
group by r.ProductID , p.productName ;

-- Display each customer's name with their orders
select 
c.FullName ,
o.OrderID
from customers c
inner join orders as o on c.CustomerID = o.CustomerID ;

-- Display each order with the customer's name
select 
o.OrderID ,
c.FullName
from orders o
inner join customers as c on o.CustomerID = c.CustomerID ;

-- Display each order with its products and purchased quantities
select 
o.OrderID ,
o.Quantity ,
p.productName
from orderitems o
inner join products as p on o.ProductID = p.ProductID ;

-- Display all reviews with the customer name and product name
select 
r.ReviewID ,
r.Rating ,
r.Comment ,
r.ReviewDAte,
c.FullName ,
p.productName 
from reviews r
inner join customers as c on r.CustomerID = c.CustomerID
inner join products as p on r.ProductID = p.ProductID ;

-- Display the total amount spent by each customer
select 
c.CustomerID , 
c.FullName ,
coalesce(sum(p.Amount),0) as TotalAmount 
from customers c
left join orders as o on c.CustomerID = o.CustomerID
left join payment as p on o.OrderID = p.OrderID
group by c.CustomerID , c.FullName ;

-- Display customers who have placed at least one order
select CustomerID, FullName
from customers
where CustomerID in (
    select distinct CustomerID
    from orders) ;
    
-- Display products that have never been ordered    
select ProductID , productName
from products 
where ProductID not in (
	select distinct ProductID
	from orderitems ) ;
    
-- Display products that have never received a review
select ProductID , productName
from products 
where ProductID not in (
	select distinct ProductID
    from reviews ) ;

-- Display customers who placed more orders than the average number of orders per customer
select
c.CustomerID ,
c.FullName ,
count(o.OrderID) as TotalOrders
from customers c
left join orders as o on c.CustomerID = o.CustomerID
group by c.CustomerID , c.FullName
having count(o.OrderID) > (
    select avg(order_count)
    from (
        select count(OrderID) as order_count
        from orders
        group by CustomerID ) as sub
);

-- Display products whose price is above the average product price
select 
ProductID ,
productName 
from products 
where Price > (
	select avg(Price)
	from products
);

-- the monthly revenue Using a CTE
with MonthlyRevenue as (
select coalesce(sum(Amount),0) as Revenue ,
month(paymentDate) as Month
from payment
group by month(paymentDate)
)
select * from MonthlyRevenue ;

-- display the total amount spent by each customer using CTE
with AmountSpent as (
select 
	c.CustomerID ,
    c.FullName ,
	coalesce(sum(p.Amount),0) as AmountSpent
    from customers c
left join orders as o on c.CustomerID = o.CustomerID
left join payment as p on o.OrderID = p.OrderID
group by c.CustomerID , c.FullName
having coalesce(sum(p.Amount),0) > 10000
)
select * from AmountSpent ;

-- Rank customers based on their total spending 
select 
	c.CustomerID ,
    c.FullName ,
	coalesce(sum(p.Amount),0) as AmountSpent ,
    RANK() over(order by coalesce(sum(p.Amount),0) DESC) AS RANK_
    from customers c
left join orders as o on c.CustomerID = o.CustomerID
left join payment as p on o.OrderID = p.OrderID
group by c.CustomerID , c.FullName ;

-- Rank products based on the total quantity sold 
select
	p.ProductID ,
    p.productName ,
    coalesce(sum(o.Quantity),0) as TotalQuantity ,
    DENSE_RANK() over (order by coalesce(sum(o.Quantity),0) DESC) as RANK_
from products p 
left join orderitems as o on p.ProductID = o.ProductID
group by p.ProductID , p.productName ; 

-- Display the previous payment amount 
select 
	Amount,
    paymentDate,
    LAG(Amount) over (order by paymentDate ASC) as PreviousPayment 
from payment ;

-- Display a running total of revenue ordered by payment_date
select 
	paymentDate ,
    coalesce(sum(Amount),0) as TotalRevenue ,
    SUM(COALESCE(SUM(Amount), 0)) over (order by paymentDate ASC) as RunningTotal
from payment
group by paymentDate ;


-- views
create view vw_revenue_by_month as(
select 
	month(paymentDate) as Month ,
    coalesce(sum(Amount),0) as totalRevenue 
    from payment
    group by month(paymentDate)
);
select * from vw_revenue_by_month ;


create view vw_best_selling_products as (
select 
	pr.productName ,
	coalesce(sum(oi.Quantity),0) as TotalQuantity ,
    coalesce(sum(oi.Quantity * pr.Price),0) as TotalRevenue 
from products pr
left join orderitems as oi on pr.ProductID = oi.ProductID
group by pr.productName 
);
select * from vw_best_selling_products ;


create view vw_customer_summary as (
select
	c.FullName ,
    count(distinct o.OrderID) as TotalOrders ,
    coalesce(sum(Amount),0) as Totalrevenue
from customers c 
left join orders as o on c.CustomerID = o.CustomerID
left join payment as p on o.OrderID = p.OrderID
group by c.FullName
);
select * from vw_customer_summary ;


create view vw_revenue_by_category as (
select 
	c.CategoryName ,
    coalesce(sum(oi.Quantity),0) as TotalQuantitySold ,
    coalesce(sum(oi.Quantity * p.Price),0) as TotalRevenue 
from categories c
left join products as p on c.CategoryID = p.CategoryID
left join orderitems as oi on p.ProductID = oi.ProductID
group by c.CategoryName
);
select * from vw_revenue_by_category;

create view vw_order_status_overview as (
select
	o.Status,
    count(distinct o.OrderID) as OrdersCount ,
    coalesce(sum(p.Amount),0) as TotalPaymentAmount
from orders o
left join payment as p on o.OrderID = p.OrderID
group by o.Status
);
select * from vw_order_status_overview ;

CREATE OR REPLACE VIEW vw_product_ratings_summary AS
WITH ProductSales AS (
    SELECT
        ProductID,
        COALESCE(SUM(Quantity * (SELECT Price FROM products WHERE products.ProductID = orderitems.ProductID)), 0) AS TotalRevenue
    FROM orderitems
    GROUP BY ProductID
),
ProductReviews AS (
    SELECT
        ProductID,
        ROUND(AVG(Rating), 2) AS AvgRating,
        COUNT(DISTINCT ReviewID) AS ReviewsCount
    FROM reviews
    GROUP BY ProductID
)
SELECT
    p.productName,
    COALESCE(pr.AvgRating, 0) AS AvgRating,
    COALESCE(pr.ReviewsCount, 0) AS ReviewsCount,
    COALESCE(ps.TotalRevenue, 0) AS TotalRevenue
FROM products p
LEFT JOIN ProductReviews pr
    ON p.ProductID = pr.ProductID
LEFT JOIN ProductSales ps
    ON p.ProductID = ps.ProductID;

SELECT * FROM vw_product_ratings_summary;

-- END --