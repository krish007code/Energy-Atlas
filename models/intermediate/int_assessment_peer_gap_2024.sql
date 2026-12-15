with building_energy as (

    select
        property_id,
        reporting_year,
        building_type,
        epa_property_type,
        weather_normalized_site_eui_kbtu_per_sqft
    from {{ ref('stg_seattle__building_energy') }}

),

multifamily_peer_map as (

    select
        source_building_type,
        benchmark_building_type
    from {{ ref('seattle_multifamily_peer_map') }}

),

nonresidential_epa_crosswalk as (

    select
        epa_property_type,
        benchmark_building_type
    from {{ ref('seattle_nonresidential_epa_crosswalk') }}

),

peer_benchmarks as (

    select
        reporting_year,
        seattle_category,
        seattle_median_eui
    from {{ ref('stg_seattle__peer_benchmarks') }}

),

properties_2024 as (

    select
        property_id,
        building_type,
        epa_property_type,
        weather_normalized_site_eui_kbtu_per_sqft as building_eui
    from building_energy
    where reporting_year = 2024

),

peer_mapping as (

    select
        properties.property_id,
        properties.building_eui,
        coalesce(
            multifamily.benchmark_building_type,
            epa_map.benchmark_building_type,
            case
                when properties.epa_property_type in (
                    'Hospital (General Medical & Surgical)',
                    'Other/Specialty Hospital'
                ) then 'Hospital'
            end
        ) as peer_category
    from properties_2024 as properties
    left join multifamily_peer_map as multifamily
        on properties.building_type = multifamily.source_building_type
    left join nonresidential_epa_crosswalk as epa_map
        on properties.epa_property_type = epa_map.epa_property_type

),

benchmarks_2024 as (

    select
        seattle_category,
        seattle_median_eui
    from peer_benchmarks
    where reporting_year = 2024

),

matched_properties as (

    select
        mapped.property_id,
        mapped.peer_category,
        mapped.building_eui,
        benchmarks.seattle_median_eui
    from peer_mapping as mapped
    left join benchmarks_2024 as benchmarks
        on mapped.peer_category = benchmarks.seattle_category

),

peer_gap as (

    select
        property_id,
        peer_category,
        building_eui,
        seattle_median_eui,
        100.0 * abs(building_eui - seattle_median_eui)
        / nullif(seattle_median_eui, 0) as peer_gap_pct
    from matched_properties

)

select
    property_id,
    peer_category,
    building_eui,
    seattle_median_eui,
    peer_gap_pct,
    case
        when peer_gap_pct is not null then
            dense_rank() over (order by peer_gap_pct desc nulls last)
    end as peer_gap_rank
from peer_gap
