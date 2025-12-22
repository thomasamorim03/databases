-- WINDOW FUNCTION --
-- ROW_NUMBER - ENUMERATING ROW NUMBER BY CURTOMER --

with base as (
	select 
		c.customer_name,
		sum(s.quantity * s.total_amount) as total_sale
	from wf_study.sales s
	left join wf_study.customers c
	on s.customer_id = c.customer_id
	group by
		c.customer_name
	order by total_sale desc
)

select
	customer_name,
	total_sale,
	row_number() over (order by total_sale desc) as lines
from base


