# Creates clean View with Trimmed Text ,Default Category,Numeric Types,and Proper Date Format

create or replace view ecommerce.v_clean_ecommerce As
select 
Trim(ï»¿User_ID) as used_id,
trim(product_id) as product_id,
case when trim(Category)='' or Category is null then 'Unmkown' else trim(Category) end as category,
cast(price as decimal (10,2)) as price,
cast(Discount as decimal(5,2)) as discount,
cast(Final_Price as decimal(10,2)) as final_price,
trim(Payment_Method) as payment_method,
str_to_date(Purchase_Date,'%d-%m-%y')as purchase_date
from ecommerce.cleanned_e_commerse;

select *from ecommerce.v_clean_ecommerce;

#creates Indexes on Key Columns to improve Query Performance

create index idx_purchase_date
on  cleanned_e_commerse(purchase_date);

create index idx_user_id
on cleanned_e_commerse(user_id);

create index idx_product_id 
on cleanned_e_commerse(product_id);

#Analytics View-Total Sales,Orders Count,and Last Purchase Date per Customer

create or replace view v_customer_sales_summary as 
select 
user_id ,
count(*) as total_orders,
sum(Final_price) as total_sales,
max(purchase_date) as last_purchase_date
from cleanned_e_commerse
group by user_id 
order by total_Sales desc;

select*from v_customer_sales_summary;

#Using CTE to Find Monthly Total Sales

with MonthlySales As (
select 
Date_Format(purchase_date,'%Y-%m') as Month,
sum(final_price) as Total_sales from cleanned_e_commerse
group by date_format (purchase_date,'%Y-%m')
)
select*from MonthlySales
order by Month;

 #  Yearly Sales Trend
SELECT 
    YEAR(purchase_date) AS Year,
    SUM(final_price) AS Total_Sales
FROM cleanned_e_commerse
GROUP BY YEAR(purchase_date)
ORDER BY Year;

#  Sales by Payment Method
SELECT 
    payment_method,
    COUNT(*) AS Total_Orders,
    SUM(final_price) AS Total_Sales
FROM cleanned_e_commerse
GROUP BY payment_method
ORDER BY Total_Sales DESC;

# Customer Lifetime Value (Top 10 Customers)
SELECT 
    user_id,
    COUNT(*) AS Total_Orders,
    SUM(final_price) AS Total_Sales
FROM cleanned_e_commerse
GROUP BY user_id
ORDER BY Total_Sales DESC
LIMIT 10;

#  Category-Wise Sales Performance
SELECT 
    category,
    SUM(final_price) AS Total_Sales,
    COUNT(*) AS Total_Orders
FROM cleanned_e_commerse
GROUP BY category
ORDER BY Total_Sales DESC;

#  Monthly Sales Trend
SELECT 
    DATE_FORMAT(purchase_date, '%Y-%m') AS Month,
    SUM(final_price) AS Total_Sales
FROM cleanned_e_commerse
GROUP BY DATE_FORMAT(purchase_date, '%Y-%m')
ORDER BY Month;

# 7. Average Order Value
SELECT 
    AVG(final_price) AS Average_Order_Value
FROM cleanned_e_commerse;

#  Detect High-Value Orders (Over ₹10,000)
SELECT *
FROM cleanned_e_commerse
WHERE final_price > 10000
ORDER BY final_price DESC;

#  Orders per Customer Segmentation
SELECT 
    user_id,
    CASE 
        WHEN COUNT(*) = 1 THEN 'One-time Buyer'
        WHEN COUNT(*) BETWEEN 2 AND 5 THEN 'Regular Buyer'
        ELSE 'Loyal Buyer'
    END AS Customer_Type,
    COUNT(*) AS Total_Orders
FROM cleanned_e_commerse
GROUP BY user_id
ORDER BY Total_Orders DESC;





