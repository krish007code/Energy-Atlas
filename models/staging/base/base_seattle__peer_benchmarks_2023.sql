{{ config(materialized='ephemeral') }}

with benchmark_seed as (

    select
        reporting_year,
        building_type,
        benchmark_property_count,
        median_weather_normalized_site_eui_kbtu_per_sqft
    from {{ ref('seattle_peer_benchmarks_2023') }}

)

select * from benchmark_seed
