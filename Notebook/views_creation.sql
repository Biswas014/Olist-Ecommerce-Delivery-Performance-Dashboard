
select * from orders
select * from customers
select * from category_english

select table_catalog,
       table_name,
	   table_schema,
	   table_type
from information_schema.tables
where table_schema = 'public'

--checking everthing works before creating order items view
drop view if exists tempo;
create view tempo as(
   select ot.order_id,
		  ot.product_id,
		  ot.seller_id,
		  CAST(ot.shipping_limit_date AS DATE),
		  CAST(o.order_delivered_carrier_date AS DATE),
		  ot.price,
		  ot.freight_value,
		  s.seller_state,
		  c.customer_state,
		  case when s.seller_state != c.customer_state then 'Interstate'
		     else 'Intrastate'
			 end as state_match_type,
		  case when o.order_delivered_carrier_date <= ot.shipping_limit_date then 'On_Time'
		   when o.order_delivered_carrier_date > ot.shipping_limit_date then 'Late'
		   else 'Not_Shipped'
		  end as seller_shipping_status
  from order_items ot
  join orders o on o.order_id = ot.order_id
  join sellers s on s.seller_id = ot.seller_id
  join customers c on c.customer_id = o.customer_id
  order by ot.shipping_limit_date
);


-------
select * from tempo
where state_match_type = 'Intrastate' and (seller_state != customer_state)

select distinct seller_shipping_status
from fact_order_items
where order_delivered_carrier_date is null
--not shipped 

select count(*) from tempo where order_delivered_carrier_date is null

-- drop view if exists tempo;


-- creating order items view
drop view if exists fact_order_items;
create view fact_order_items as(
   select ot.order_id,
		  ot.product_id,
		  ot.seller_id,
		  CAST(ot.shipping_limit_date AS DATE),
		  CAST(o.order_delivered_carrier_date AS DATE),
		  ot.price,
		  ot.freight_value,
		  case when s.seller_state != c.customer_state then 'Interstate'
		     else 'Intrastate'
			 end as state_match_type,
		  case when o.order_delivered_carrier_date <= ot.shipping_limit_date then 'On_Time'
		   when o.order_delivered_carrier_date > ot.shipping_limit_date then 'Late'
		   else 'Not_Shipped'
		  end as seller_shipping_status
  from order_items ot
  join orders o on o.order_id = ot.order_id
  join sellers s on s.seller_id = ot.seller_id
  join customers c on c.customer_id = o.customer_id
  order by ot.shipping_limit_date
);


--creating view for reviews
drop view if exists dim_reviews;
create view dim_reviews as(
   select review_id,
		  order_id,
		  review_score
  from reviews
);
select * from reviews
-- select * from dim_reviews;

--creating view for sellers
drop view if exists dim_sellers;
create view dim_sellers as(
   select seller_id,
		  seller_city,
		  seller_state
  from sellers
);

-- select * from dim_sellers;

--creating view for customers
drop view if exists dim_customers;
create view dim_customers as(
   select customer_id,
          customer_city,
		  customer_state
  from customers
);

-- select * from dim_customers;

--creating view for products
drop view if exists dim_products;
create view dim_products as(
   select p.product_id,
          case when p.product_category_name is null then 'Unknown'
		  else ce.product_category_name_english
		  end as product_category,
		  p.product_weight_g,
		  case when product_weight_g >= 40000 then '>40kg'
		   when p.product_weight_g >= 35000  and p.product_weight_g < 40000 then '35-40kg'
		   when p.product_weight_g >= 30000  and p.product_weight_g < 35000 then '30-35kg'
		   when p.product_weight_g >= 25000  and p.product_weight_g < 30000 then '25-30kg'
		   when p.product_weight_g >= 20000  and p.product_weight_g < 25000 then '20-25kg'
		   when p.product_weight_g >= 15000  and p.product_weight_g < 20000 then '15-20kg'
		   when p.product_weight_g >= 10000  and p.product_weight_g < 15000 then '10-15kg'
		   when p.product_weight_g >= 5000  and p.product_weight_g < 10000 then '5-10kg'
		   when p.product_weight_g >= 1000  and p.product_weight_g < 5000 then '1-5kg'
		   else '<1kg'
		  end as weight_range
  from products p
  left join category_english ce
  on p.product_category_name = ce.product_category_name
);

-- checking whether products having weight between 35 and 40kg exist
select *
from products
where product_weight_g >= 35000  and product_weight_g < 40000
-- no product has weight between this range

-- select * from dim_products where product_category = 'Unknown';

--creating view for transactions
drop view if exists transactions;
create view transactions as(
   select order_id,
          customer_id,
		  order_status,
		  order_date ,
		  order_approved_at,
		  order_delivered_carrier_date,
		  order_delivered_customer_date,
		  order_estimated_delivery_date,
		  (order_delivered_customer_date - order_date) as lead_time,
		  (order_delivered_carrier_date - order_approved_at) as dispatch_time,
		  (order_delivered_customer_date - order_delivered_carrier_date) as transit_time,
		  case when (order_delivered_customer_date - order_estimated_delivery_date) <=0
			   then 'On_Time'
			   when order_delivered_customer_date is null then 'Not_Delivered'
			   else 'Delayed'
		  end as Delivery_status
  from (
    select order_id,
          customer_id,
		  order_status,
		  CAST(order_purchase_timestamp AS DATE) AS order_date,
		  CAST(order_approved_at AS DATE),
		  CAST(order_delivered_carrier_date AS DATE),
		  CAST(order_delivered_customer_date AS DATE),
		  CAST(order_estimated_delivery_date AS DATE),
       case when order_approved_at > order_delivered_carrier_date or
	    order_approved_at > order_delivered_customer_date or
		order_approved_at > order_estimated_delivery_date or
		order_delivered_carrier_date > order_delivered_customer_date or
		order_purchase_timestamp > order_delivered_carrier_date then 'not_possible'
		else 'possible'
		end as dates_overlaping,
       case when (order_approved_at is null or order_delivered_customer_date is null or
	     order_delivered_carrier_date is null) and order_status = 'delivered' then 'unimagined'
		else 'imagined'
	   end as null_possiblity
   from orders
	) where dates_overlaping = 'possible' and null_possiblity = 'imagined' 
	)

-- select date_part('days',(order_delivered_customer_date - order_approved_at)) 
-- from orders

select * from orders
where date_part('days',(order_delivered_customer_date - order_purchase_timestamp)) >30

-- select count(*) from transactions   --98029
-- select count(*) from orders    -- 99441
select 98029 - 99441
-- select * from transactions

-- checking whether the above view is working or not
select order_id,
          customer_id,
		  order_status,
		  order_purchase_timestamp,
		  order_approved_at,
		  order_delivered_carrier_date,
		  order_delivered_customer_date,
		  order_estimated_delivery_date
from transactions
where order_delivered_carrier_date is null and order_status = 'delivered'
------------------
select * from
transactions
where order_approved_at > order_delivered_carrier_date or
      order_approved_at > order_delivered_customer_date or
      order_approved_at > order_estimated_delivery_date or
      order_date > order_delivered_carrier_date or
      order_delivered_carrier_date > order_delivered_customer_date
	  
-- select * from dim_calendar order by date desc

---------
--extra stuff to ensure everything before creating the above  views

--select count( order_status) from orders where order_status = 'canceled'  
--625

-- selecting an approach for getting the exact gap in days between two dates
/*
select order_id,
       order_purchase_timestamp,
       order_delivered_customer_date,
	   date_part('days',order_delivered_customer_date - order_purchase_timestamp) as lead_time,
	   date_part('days',age(order_delivered_customer_date, order_purchase_timestamp)) as lead_time2
from orders
group by order_id, order_purchase_timestamp,
        order_delivered_customer_date
having date_part('days',order_delivered_customer_date - order_purchase_timestamp) !=date_part('days',age(order_delivered_customer_date, order_purchase_timestamp))
*/

-- select * from fact_order_items;

--checking does the dataset have orders where estimated shipping time are less than the actual carrier date
select o.order_id,
       cast(o.order_delivered_carrier_date as date),
	   cast(ot.shipping_limit_date as date),
	   (cast(o.order_delivered_carrier_date as date) - cast(ot.shipping_limit_date as date)) as days_gap
from order_items ot
left join orders o
on o.order_id = ot.order_id
where cast(o.order_delivered_carrier_date as date) > cast(ot.shipping_limit_date as date)
-------------------

select count(*)
 from orders
  where order_approved_at > order_delivered_carrier_date
  
---------
select order_item_id,
       count(distinct order_id)
from order_items
group by order_item_id
order by order_item_id asc

select order_id,
       count(order_item_id) as items,
	   max(order_item_id) as highest_no_items,
	   count(product_id) as no_products
from order_items
group by order_id
having max(order_item_id) != count(product_id)  and count(product_id) != count(order_item_id)
order by order_id asc
/* these all three metrics gave same numbers 
which means order item id was chronologically increased as the an another product got added in that order */
------

select customer_id,
       count(customer_unique_id) as no_of_unqiue_customers
from customers
group by customer_id
having count(customer_unique_id) >1
--no records. that means customer_id and it's unique id are not smiliar but unique for each one
--------
select min(product_weight_g) as lowest_weight,
      max(product_weight_g) as highest_weight
from products
where product_weight_g !=0

select distinct product_weight_g
from products 
where product_weight_g !=0
order by product_weight_g asc
limit 3;

select distinct product_weight_g
from products 
where product_weight_g !=0      -- zero and nulls are being removed 
order by product_weight_g desc

select distinct product_weight_g
from products 
order by product_weight_g desc 

select min(order_purchase_timestamp), max(order_purchase_timestamp) from orders

select * 
from order_items
where freight_value = 0

select p.product_id,
       p.product_weight_g,
	   count(ot.order_id) as no_of_orders
from products p
left join order_items ot
on ot.product_id = p.product_id
where ot.order_id is not null and p.product_weight_g <= 0
group by p.product_id,
       p.product_weight_g

