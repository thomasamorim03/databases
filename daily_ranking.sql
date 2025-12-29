with ranking as (
	select
		s.sale_date,
		p.product_id,
		p.product_name,
		sum(s.total_amount * s.quantity) as total_amount,
		row_number() over (partition by s.sale_date order by s.product_id desc) as rank
	from wf_study.sales s
	left join wf_study.products p
	on s.product_id = p.product_id
	group by
		s.sale_date,
		p.product_id,
		p.product_name,
		s.product_id
)

select 
	sale_date,
	product_name,
	total_amount
from ranking
where rank = 1
	
	