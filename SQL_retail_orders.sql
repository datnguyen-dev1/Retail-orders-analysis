
-- Phần 1 : Xử lý dữ liệu khi đưa từ python qua
--Bước 1: Xem bảng
--select *
--from df_orders

-- Bước2:  Drop table này đi, vì kiểu dữ liệu không phù hợp => Vì đã load vào rồi, nê drop đi và add lại cái mới
--drop table df_orders

--Bước 3: Định dạng lại dữ liệu, tạo format table => Chạy cái này trước rồi mới qua Python chạy lại. Ctrl + c (khóa), ctrl+k (mở)
--create table df_orders(
--	[order_id] int primary key,
--	[order_date] date,
--	[ship_mode] varchar(20),
--	[segment] varchar(20),
--	[country]  varchar(20),
--	[city]  varchar(20),
--	[state]  varchar(20),
--	[postal_code]  varchar(20),
--	[region]  varchar(20),
--	[category]  varchar(20),
--	[sub_category]  varchar(20),
--	[product_id]  varchar(20),
--	[quantity]  int,
--	[discount] decimal(7,2),
--	[sale_price] decimal (7,2),
--	[profit] decimal (7,2)) ;
	
	
	--$$$$$------------------------------------------------------------------------------------------------------
	--$$ Phần phân tích yêu cầu

	

	--RE1: Find top 10 highest revenue generating products 
	--select Top 10 
	--	product_id,
	--	sum(sale_price) as sales
	--from df_orders
	--group by product_id
	--order by sales desc;



	--RE2: Top 5 highest selling products in each region
	--with cte_top5 as(
	--	select 
	--		region,
	--		product_id,
	--		sum(sale_price) as Sales
	--from df_orders
	--group by region, product_id 
	--), 
	--rn_sale as(
	--select
	--	region,
	--	product_id,
	--	Sales,
	--	row_number () over (partition by region order by sales desc) as rn
	--from cte_top5)
	--select *
	--from rn_sale
	--where rn <= 5; 


	--RE3: find month over month growth comparison for 2022 and 2023 sales: jan 2022 vs jan 2023
	with cte as(
		select
			year(order_date) as order_year,
			month(order_date) as order_month,
			sum(sale_price) as Sales
		from df_orders
		group by year(order_date) ,month(order_date)
	)
	select
		order_month,
	
		sum(case when order_year=2022 then Sales else 0 end) as sales_2022,
		sum(case when order_year=2023 then Sales else 0 end) as sales_2023
	from cte
	group by order_month
	order by order_month
	


	--RE4: For each category which month had highest sales
	with highest_month_category as(
		select
			Year(order_date) as Year,
			month(order_date) as Month,
			category,
			sum(sale_price) as Sales
		from df_orders
		group by category,	month(order_date),Year(order_date) 
	), 
	rn_category as (
		select *,
			row_number () over (partition by category order by Sales desc) As RN
		from highest_month_category
	)
	select *
	from rn_category
	where RN=1;




	--RE5: Which sub category had highest growth by profit in 2023 compare to 2022
with cte as(
	select
		sub_category,
		sum(profit) as Profit,
		year(order_date) as Year
	from df_orders
	group by sub_category,year(order_date)
	), 
	cte_2 as (
		select
			sub_category,
			sum(case when Year= 2022 then Profit else 0 end) as Profit_2022,
			sum(case when Year= 2023 then Profit else 0 end) as Profit_2023
		from cte
		group by sub_category
	)
	select Top 1 *,
		(Profit_2023 - Profit_2022)*100/NULLIF(Profit_2022,0) as Growth_rate
	from cte_2
	order by Growth_rate Desc
