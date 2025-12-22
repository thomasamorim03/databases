-- Cumulative calculation
with base as (
	select 
		s.sale_date,
		sum(s.quantity * s.total_amount) as total_sale
	from wf_study.sales s
	left join wf_study.customers c on s.customer_id = c.customer_id
	left join wf_study.products p on s.product_id = p.product_id
	group by
		s.sale_date
		
	order by total_sale desc
)

select
	sale_date,
	total_sale,
	sum(total_sale) over ( order by sale_date asc) as t
from base
