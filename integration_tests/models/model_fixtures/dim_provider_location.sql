{{
  config(
    materialized='table',
    tags=['fixture']
  )
}}

-- Fixture table for provider locations - sources from seed data
select *
from {{ ref('seed_provider_locations') }}
