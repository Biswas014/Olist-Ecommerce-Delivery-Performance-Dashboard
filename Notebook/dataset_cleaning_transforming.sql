--1. nulls & duplicates checking

-- a)for orders tbl
select * from orders

select order_id,
       count(*)
from orders
group by order_id
having count(*) >1

-----------
select * 
from orders
where order_id is null or 
      customer_id is null or
	  order_status is null or 
	  order_purchase_timestamp is null or 
	  order_approved_at is null or
	  order_delivered_carrier_date is null or
	  order_delivered_customer_date is null or
	  order_estimated_delivery_date is null
----------
-- b)for orders items tbl
select * from order_items

select * 
from order_items
where order_id is null or 
      order_item_id is null or
	  product_id is null or
	  seller_id is null or 
	  shipping_limit_date is null or 
	  price is null or
	  freight_value is null

select order_id,order_item_id,product_id,seller_id,shipping_limit_date,price,freight_value
from (
select *,
count(*) over(partition by order_id,order_item_id,product_id,seller_id,shipping_limit_date,price,freight_value 
order by order_id) as rnk
from order_items
)where rnk >1

-------------
-- c)for products tbl
select * from products

select product_id,
       count(*)
from products
group by product_id
having count(*) >1

select * 
from products
where product_id is null or
      product_category_name is null or
	  product_weight_g is null 

--------------
--d)for seller tbl
select seller_id,
       count(*)
from sellers
group by seller_id
having count(*) >1

select * 
from sellers
where seller_id is null or
	  seller_city is null or 
	  seller_state is null 

--------
--e)for reviews tbl

select review_id,
       count(*)
from reviews
group by review_id
having count(*) >1

select review_id,order_id,review_score,review_creation_date,review_answer_timestamp
from (
select *,
count(*) over(partition by review_id,order_id,review_score,review_creation_date,review_answer_timestamp
order by review_id) as rnk
from reviews
)where rnk >1


select * 
from reviews
where review_id is null or
      order_id is null or
	  review_score is null

-----------
--f)for customers tbl

select customer_id,
       count(*)
from customers
group by customer_id
having count(*) >1


select * 
from customers
where customer_id is null or
	  customer_city is null or
	  customer_state is null

--------------
--g)for category_eng tbl
select * from category_english
where product_category_name is null or
      product_category_name_english is null

----------
--2.find patterns for nulls

select order_status,
       count(*)
from orders
where  order_delivered_carrier_date is null
group by order_status
---------

select order_status,
       count(*)
from orders
where order_approved_at is null
group by order_status

------------
select order_status,
       count(*)
from orders
where order_delivered_customer_date is null
group by order_status
---------

-- check problems in products tbl

-- select * from products

select round(count(*) *100.0 / (select count(*)from products),2)
from products
where product_category_name is null

select round(count(*) *100.0 / (select count(*)from products),2)
from products
where product_weight_g is null
--0.01% rows have blank product product weight

--was the product's weight null when category was?
select round(count(*) *100.0 / (select count(*)from products),2)
from products
where product_weight_g is null and product_category_name is null

----------------

--3. checking the existence of unreliable date formats 
-- order purchase timestamp after order approved at
select count(*),
    round(count(*) * 100.0 /(select count(*) from orders),2)
from orders
where order_purchase_timestamp > order_approved_at
--------
-- order purchase timestamp after order delivered carrier
select count(*),
    round(count(*) * 100.0 /(select count(*) from orders),2)
from orders
where order_purchase_timestamp > order_delivered_carrier_date 
------------------
-- order purchase timestamp after order customer delivery
select count(*),
       round(count(*) * 100.0 /(select count(*) from orders),2)
from orders
where order_purchase_timestamp > order_delivered_customer_date
----------
-- order purchase timestamp after order estimated delivery to customer
select  count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2)   
from orders
where order_purchase_timestamp > order_estimated_delivery_date
--------------

-- for approve_at dt
-- order approval after order carrier delivery
select count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2) 
from orders
where order_approved_at > order_delivered_carrier_date
-----------------
-- order approval after order customer delivery
select count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2)  
from orders
where order_approved_at > order_delivered_customer_date 
-------------
-- order approval after customer estimated delivery  
select  count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2)   
from orders
where order_approved_at > order_estimated_delivery_date
------------

-- for order_delivered_carrier_date
-- carrier delivery after customer estimated delivery
select count(*),
       round(count(*) * 100.0 /(select count(*) from orders),2)    
from orders
where order_delivered_carrier_date > order_estimated_delivery_date 
----------

select count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2) 
from orders
where order_delivered_carrier_date > order_delivered_customer_date
----------

--4. checking uncommon date format
select count(*)
from orders
where order_purchase_timestamp :: text !~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
      and order_purchase_timestamp is not null

select * 
from orders
where extract(month from order_purchase_timestamp) >12 

select * 
from orders
where extract(day from order_purchase_timestamp) >31
------------
select count(*)
from orders
where order_approved_at :: text !~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
      and order_approved_at is not null

select * 
from orders
where extract(month from order_approved_at) >12 

select * 
from orders
where extract(day from order_approved_at) >31

---------------
select count(*)
from orders
where order_delivered_carrier_date :: text !~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
      and order_delivered_carrier_date is not null

select * 
from orders
where extract(month from order_delivered_carrier_date) >12 

select * 
from orders
where extract(day from order_delivered_carrier_date) >31
-------------
select count(*)
from orders
where order_estimated_delivery_date :: text !~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
      and order_estimated_delivery_date is not null

select * 
from orders
where extract(month from order_estimated_delivery_date) >12 

select * 
from orders
where extract(day from order_estimated_delivery_date) >31
----------
select count(*)
from orders
where order_delivered_customer_date :: text !~ '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
      and order_delivered_customer_date is not null

select * 
from orders
where extract(month from order_delivered_customer_date) >12 

select * 
from orders
where extract(day from order_delivered_customer_date) >31
------------

-- 5.checking any other type of inconsistencies on other categorical columns
-- distinct order_status
select distinct order_status 
from orders
--------
-- price zero or negative
select order_item_id,
       price
from order_items
where price <= 0 
-----
--freight value zero or negative
select order_item_id,
       freight_value
from order_items
where freight_value <= 0


select count(*),
      round(count(*) * 100.0 /(select count(*) from orders),2)
from order_items
where freight_value <= 0
--0.39% of total
------------
select * from reviews

-- getting review score range
select distinct review_score 
from reviews
----------

select * from sellers

-- seller distinct cities
select distinct seller_city 
from sellers

-- seller distinct states
select distinct seller_state
from sellers

-- cusotmer distinct cities
select distinct customer_city 
from customers
--------
-- leading & trailing spaces check for categorical columns
select *
from sellers
where trim(seller_city) != seller_city

select *
from sellers
where trim(seller_state) != seller_state

---------
select * from customers

select *
from customers
where trim(customer_city) != customer_city

select *
from customers
where trim(customer_state) != customer_state

select *
from products
where trim(product_category_name) != product_category_name

------------
--products with zero or negative weight 
select count(*) 
from products
where product_weight_g <= 0
--4 products (zero weight)

--------------
-- count of distinct order id in order items & orders
select count(distinct order_id),(select count(distinct order_id) from order_items) from orders


-- are there order id's in order items list didn't exist in orders 
select ot.order_id
from order_items ot
left join orders o
on o.order_id = ot.order_id
where o.order_id is null

-- or
select count(distinct order_id)
from order_items
where order_id not in(select distinct order_id 
from orders)
