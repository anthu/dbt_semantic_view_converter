{{
  config(
    materialized='table',
    tags=['fixture']
  )
}}

-- Fixture table for claims - sources from seed data
select *
from {{ ref('seed_claims') }}
