# Olist E-Commerce Delivery Performance Dashboard

An SQL and Power BI project exploring the delivery cycle, from order placement and shipping to final delivery, by identifying patterns and factors associated with delivery delays.

## Project Overview

Olist is a Brazilian e-commerce platform that acts as a marketplace aggregator and software service, making it easy for small businesses to connect with external marketplaces.

I explored the movement of their orders by analyzing the possible factors and patterns associated with delivery delays and examining how delivery performance changes across shipping status, delivery scope, and geographical differences over different years, quarters, and months.

## Business Problem

The raw dataset does not provide a structured view of delivery performance, making it difficult to identify how frequently orders are delivered late and what factors may be associated with delivery delays.

Some of the questions answered

1.	Are there specific product categories, cities or product weight ranges with comparatively higher numbers of delayed orders?

2.	Is late dispatch associated with delayed delivery?

3.	Is the difference between customer and seller states associated with delivery delays? How does average delivery time vary between same-state and cross-state orders?

4.	Do customer states with higher order volumes also experience higher delivery delay rates?

5.	Do delivery delays increase during particular months or quarters, and do these periods also have higher average delivery times?

## Key Findings

	Orders dispatched late by the seller were over four times more likely to be delivered late, 25.9% against 5.5% for on-time dispatches.

	21% of the 6,518 delayed orders came from just two cities—Rio de Janeiro and Sao Paulo.

	The Health Beauty and Bed Bath Table categories together accounted for 20% of delayed orders.

	Customers and sellers had similar pattern for their states where higher order volume doesn’t necessarily mean higher delaying ratio.

	Interstate orders took almost twice as long to deliver as intrastate orders, with transit time contributing more to this difference than dispatch time.

	During last and first quarters between 2017 and 18, the delayed ratio was higher than the average late delivery.


## Business Recommendations

•	Seller Dispatch Performance: Identify sellers with frequent late dispatches and investigate whether particular product categories contribute to the delays.

•	Delivery Planning: Use historical order volumes and delay patterns to plan delivery operations and prepare for periods with higher delay rates, particularly Q4 and Q1.


## Data Source

Brazilian Ecommerce Public Dataset by Olist, shared on Kaggle

A real-world dataset with anonymized details, containing approximately 99,441 orders placed between September 2016 and mid-October 2018 through multiple marketplaces in Brazil. 
It includes information about customers, products, orders, order items, payments, sellers, reviews, and English translations of product categories.

## Tools and Tech Stack

•	PostgreSQL: Data importing, exploratory querying, data cleaning and view creation.

•	Power BI Desktop: Data modelling, calculations, data analysis and report development.

•	DAX: Creating measures for order counts, delayed rates and delivery time, along with a calendar table.

•	Power Query: Database connection, managing table loads and merging tables.

## Key Metrics & Terms

1	Lead Time – The time from when an order is placed to when it is delivered to the customer.

2 Dispatch Time – The time from order approval to when the order is handed over to the   carrier.

3	Transit Time – The time taken by the carrier from picking up the order from the seller to delivering it to the customer.

4	Delivery Scope – Orders delivered within the same state are classified as Intrastate, while orders delivered between different states are classified as Interstate.

5	Freight Value – The cost spent by the carrier for delivering an item, excluding orders with zero freight value.

## Project Workflow

1. Understanding the Business: Defined the business context, identified relevant questions and established the key metrics required to evaluate delivery performance.

2. SQL, Data Cleaning & Exploration: Imported the raw dataset into PostgreSQL and explored data quality issues, including missing dates in delivered orders, out-of-sequence dates and orders appearing in order items and reviews but not in the orders table. Created structured SQL views for further analysis without modifying the raw dataset. These views retained necessary and logically consistent transactions, aligned related tables using the cleaned orders, and provided the required fields for analyzing delivery status and seller-customer state differences.

3. Power BI, Data Modeling & Dashboard Design: Loaded the prepared views into Power BI and developed a four-page interactive report. Created additional measures, calculated columns and tables to derive delivery metrics and answer the identified business questions.


## Dashboard Structure

**Home Page**: Project introduction, navigation to the report pages, and a glossary explaining key delivery metrics such as average freight value, average lead time, transit time and dispatch time.

![Dashboard Preview](https://github.com/Biswas014/Olist-Ecommerce-Delivery-Performance-Dashboard/blob/main/Snapshots/Home%20Page.JPG)

**Overview**: : Highlights total orders, average transit and dispatch time, average freight value and review score. Also presents order distribution by delivery status, top five sellers, and delay rates across quarters and months. Filterable by delivery scope, shipping status and date.

![Dashboard Preview](https://github.com/Biswas014/Olist-Ecommerce-Delivery-Performance-Dashboard/blob/main/Snapshots/Overview.JPG)

**Delay Drivers**: Explores delayed orders across the top five cities and product categories, product weight ranges and freight value, along with changes in delay rates over time. Filterable by delivery scope, shipping status and date.

![Dashboard Preview](
https://github.com/Biswas014/Olist-Ecommerce-Delivery-Performance-Dashboard/blob/main/Snapshots/Delay%20Drivers.JPG)

**Shipping Time Analysis**: Examines delivery performance across customer states, the relationship between dispatch time and delivery time, average lead time by delivery scope, and review scores across delivery statuses. Filterable by delivery scope, shipping status and date.

![Dashboard Preview](https://github.com/Biswas014/Olist-Ecommerce-Delivery-Performance-Dashboard/blob/main/Snapshots/Shipping%20Time%20Analysis.JPG)

**Semantic Model**: Designed with 5-dimension tables (products, reviews, customers, sellers, and calendar) and 2 fact tables (orders and order items), connected through one-to-one and one-to-many relationships.

![Dashboard Preview](https://github.com/Biswas014/Olist-Ecommerce-Delivery-Performance-Dashboard/blob/main/Snapshots/Shipping%20Time%20Analysis.JPG)


## Problems Encountered & Approaches

1.Blank Date Dimensions: 

Date-related dimensions showed blank categories in visuals even after converting the columns to date data types. I removed these blank categories using visual-level filters, as they were not required for the analysis.

2.Blank delivery status:

Delivery status also showed a blank category alongside the four defined statuses. I handled it using the same approach by removing the blank category through visual-level filtering.

3.Delayed ratios exceeding 100%: 

Some delivery status categories showed ratios above 100% in delayed trend and product range visuals. I restricted the delivery status slicer from affecting these visuals, as they specifically displayed delayed-order metrics.

## Questions Exploration

I used an AI chatbot in the role of a stakeholder to explore questions that a delivery team might consider important. After understanding the suggestions, I worked on answering them independently and sought assistance when needed.

## Live Report
[Click and View](https://app.powerbi.com/view?r=eyJrIjoiNGRlN2U0OWItMzkxNC00ZTMxLTk0NzgtZTE4NDAxYzc3MzkzIiwidCI6IjVjOTQ0NjRiLTNjYmItNDI1OC1iMTc5LTMxZTYyY2U2YTFlMCJ9)
