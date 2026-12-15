with benchmarks_2023 as (

    select
        reporting_year,
        building_type,
        benchmark_property_count,
        median_weather_normalized_site_eui_kbtu_per_sqft
    from {{ ref('base_seattle__peer_benchmarks_2023') }}

),

benchmarks_2024 as (

    select
        reporting_year,
        building_type,
        benchmark_property_count,
        median_weather_normalized_site_eui_kbtu_per_sqft
    from {{ ref('base_seattle__peer_benchmarks_2024') }}

),

benchmarks as (

    select
        reporting_year,
        building_type,
        benchmark_property_count,
        median_weather_normalized_site_eui_kbtu_per_sqft
    from benchmarks_2023

    union all by name

    select
        reporting_year,
        building_type,
        benchmark_property_count,
        median_weather_normalized_site_eui_kbtu_per_sqft
    from benchmarks_2024

)

select
    reporting_year,
    building_type,
    benchmark_property_count,
    median_weather_normalized_site_eui_kbtu_per_sqft,
    building_type as seattle_category,
    benchmark_property_count as seattle_buildings,
    median_weather_normalized_site_eui_kbtu_per_sqft as seattle_median_eui
from benchmarks
