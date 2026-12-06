insert into silver.erp_cust_az12
  (
  cid,
    bdate,
    gen
    )

select
case when cid like 'nas%' then SUBSTRING(cid,4,len(cid))
else cid
end as cid,
case when bdate>GETDATE() then null
else bdate
end as bdate,
case when upper(trim(gen)) in ('M','MALE') then 'Male'
	 when upper(trim(gen)) in ('F','FEMALE') then 'Female'
     else 'n/a'
end as gen
from bronze.erp_cust_az12
