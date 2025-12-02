{{ config(
    materialized='incremental',
    unique_key='id',
    on_schema_change='sync_all_columns'
) }}

with base as (
    select
        id,
        lower(email) as email,
        initcap(first_name) as first_name,
        initcap(last_name) as last_name,
        status,
        updated_at
    from {{ ref('stg_customer') }}
)

-- Incremental filter based on update timestamp
{% if is_incremental() %}
    select *
    from base
    where updated_at > (
        select coalesce(max(updated_at), '1970-01-01')
        from {{ this }}
    )
{% else %}
    select * from base
{% endif %}
