{{config(
    materialized = 'incremental',
    unique_key = 'id'
)}}

--Pull from RAW source
with src as (
select * from {{ source('raw','customers')}}
)

-- For incremental runs: only load rows that changed since last load
{% if is_incremental() %}
select * 
from src 
where updated_at > (select coalesce(max(updated_at), '1970-01-01') from {{ this }}
)
{% else %}
select * from src
{% endif %}
