with reporting_years as (

    select reporting_year
    from (values (2023), (2024)) as years (reporting_year)

),

crosswalk as (

    select * from {{ ref('seattle_multifamily_peer_map') }}

),

benchmarks as (

    select * from {{ ref('staging__stg_seattle_peer_benchmarks') }}

)

select
    crosswalk.benchmark_building_type,
    reporting_years.reporting_year
from crosswalk
cross join reporting_years
left join benchmarks
    on
        crosswalk.benchmark_building_type = benchmarks.building_type
        and reporting_years.reporting_year = benchmarks.reporting_year
group by crosswalk.benchmark_building_type, reporting_years.reporting_year
having count(benchmarks.building_type) <> 1
