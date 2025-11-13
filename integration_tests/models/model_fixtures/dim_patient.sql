{{
  config(
    materialized='table',
    tags=['fixture']
  )
}}

-- Fixture table for patients - sources from seed data
select *
from {{ ref('seed_patients') }}
