--creating a dummy view just for being confirmed
drop view if exists dummy;
create view dummy as(
with items_dt as(
	select order_id,
	       product_id,
		   seller_id,
		   shipping_limit_date :: date,
		   price,
		   freight_value
	from order_items 
)   select id.order_id,
		  id.product_id,
		  id.seller_id,
		  id.shipping_limit_date ,
		  t.order_delivered_carrier_date,
		  id.price,
		  id.freight_value,
		  s.seller_state,
		  c.customer_state,
		  case when c.customer_state is null or s.seller_state is null then null
		  when s.seller_state = c.customer_state then 'Intrastate'
		 else 'Interstate'
		 end as state_match_type,
		  case when t.order_delivered_carrier_date is null then 'Not_Shipped'
		   when t.order_delivered_carrier_date > id.shipping_limit_date then 'Late'
		   else 'On_Time'
		  end as seller_shipping_status
  from items_dt id
  inner join transactions t on t.order_id = id.order_id
  left join sellers s on s.seller_id = id.seller_id
  left join customers c on c.customer_id = t.customer_id
)  

--Checking whether everything is working or not
select count(distinct order_id)
from fact
where order_id not in(select distinct order_id 
from transactions)
----
--select count(*) from dummy  --111792

select distinct seller_shipping_status from dummy
where order_delivered_carrier_date <= shipping_limit_date

--
select distinct seller_shipping_status from dummy
where order_delivered_carrier_date > shipping_limit_date
-------

select * from dummy
where state_match_type = 'Intrastate' and (seller_state != customer_state)

select distinct seller_shipping_status
from dummy
where order_delivered_carrier_date is null

-- drop view dummy;
------------

-- creating order items view (keeping required columns)
drop view if exists fact_order_items;
create view fact_order_items as(
   with items_dt as(
	select order_id,
	       product_id,
		   seller_id,
		   shipping_limit_date :: date,
		   price,
		   freight_value
	from order_items 
)   select id.order_id,
		  id.product_id,
		  id.seller_id,
		  id.shipping_limit_date ,
		  t.order_delivered_carrier_date,
		  id.price,
		  id.freight_value,
		  case when c.customer_state is null or s.seller_state is null then null
		  when s.seller_state = c.customer_state then 'Intrastate'
		 else 'Interstate'
		 end as state_match_type,
		  case when t.order_delivered_carrier_date is null then 'Not_Shipped'
		   when t.order_delivered_carrier_date > id.shipping_limit_date then 'Late'
		   else 'On_Time'
		  end as seller_shipping_status,
		  (t.order_delivered_carrier_date - id.shipping_limit_date) as dispatch_gap
  from items_dt id
  inner join transactions t on t.order_id = id.order_id
  left join sellers s on s.seller_id = id.seller_id
  left join customers c on c.customer_id = t.customer_id
);

-- select * from fact_order_items

--checking distinct orders before creating view for reviews
select count(distinct order_id)
from review
where order_id not in(select distinct order_id 
from transactions)

select count(order_id) from (
select r.review_id,
      r.order_id,
	  r.review_score
from transactions t	
inner join reviews r
on r.order_id = t.order_id
)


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

--checking the product weights before creating it's range
--smallest 5 weights
select distinct product_weight_g
from products 
where product_weight_g !=0
order by product_weight_g asc
limit 5;

--highest 5 weights
select distinct product_weight_g
from products 
where product_weight_g !=0      
order by product_weight_g desc
limit 5;
-------------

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
from dim_products
where product_weight_g >= 35000  and product_weight_g < 40000
-- no product has weight between this range

-- select count(*) from dim_products where product_category = 'Unknown';

--creating view for transactions
drop view if exists transactions;
create view transactions as(
with segementing_nulls as(
  select *, 
   case when order_status != 'delivered' then 1
    when order_status = 'delivered' and (order_approved_at is not null 
	 and order_delivered_customer_date is not null and order_delivered_carrier_date is not null)then 2
    when order_status = 'delivered' and (order_approved_at is null 
	 or order_delivered_customer_date is null or order_delivered_carrier_date is null )then 3
    else 4
    end as null_seg
  from orders
), nulls_clear as
 ( 
  select order_id,
        customer_id,
		order_status,
     cast(order_purchase_timestamp as date) as order_date,
		cast(order_approved_at as date),
		cast(order_delivered_carrier_date as date),
		cast(order_delivered_customer_date as date),
		cast(order_estimated_delivery_date as date) 
  from segementing_nulls
  where null_seg in(1,2)
), consistencies as(
select *,
case when (order_approved_at > order_delivered_carrier_date or
	    order_approved_at > order_delivered_customer_date or
		order_approved_at > order_estimated_delivery_date or
		order_delivered_carrier_date > order_delivered_customer_date or
		order_date > order_delivered_carrier_date) then 'impossible'
	else 'possible'
	end as date_seg
from nulls_clear
)select order_id,
        customer_id,
		order_status,
       order_date,
		order_approved_at,
		order_delivered_carrier_date,
		order_delivered_customer_date,
		order_estimated_delivery_date,
         (order_delivered_customer_date - order_estimated_delivery_date) as delivery_gap,
         case when order_delivered_customer_date is null or (
		  order_delivered_customer_date is not null and order_status = 'canceled') then 'Not_Delivered'
		  when order_delivered_customer_date <= order_estimated_delivery_date then 'On_Time'
		  when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
		  end as Delivery_Status
 from consistencies
where date_seg = 'possible'
)

-- select count(*) from transactions   98711
-- select count(*) from orders    -- 99441

-- checking whether the above view is working or not
-- 1.whether the date inconsistencies still present or not
select count(*)
from transactions
where  order_approved_at > order_delivered_carrier_date or
	    order_approved_at > order_delivered_customer_date or
		order_approved_at > order_estimated_delivery_date or
		order_delivered_carrier_date > order_delivered_customer_date or
		order_date > order_delivered_carrier_date 

--2.checking whether date columns still contain nulls 
select count(*)
from transactions
where((order_approved_at is null or
	     order_delivered_carrier_date is null or order_delivered_customer_date is null ) and order_status = 'delivered')

------------
--3.whether delivery status filled correctly
--(a). not delivered
select distinct delivery_status from transactions
where (order_status = 'canceled' and order_delivered_customer_date is not null)

select distinct delivery_status from transactions
where order_delivered_customer_date is null

--(b). late
select distinct delivery_status from transactions
where (order_delivered_customer_date > order_estimated_delivery_date) and order_status = 'delivered'

--(c). on time
select distinct delivery_status from transactions
where (order_delivered_customer_date <= order_estimated_delivery_date) and order_status = 'delivered'
---------
--4. distinct delivery and order status
select distinct order_status
from transactions

select distinct delivery_status
from transactions
--------------

select current_database()