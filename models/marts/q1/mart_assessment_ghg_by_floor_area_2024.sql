with assessment_ghg_by_floor_area as (

    select
        property_id,
        building_type,
        gross_floor_area_sqft,
        floor_area_band,
        ghg_emissions_intensity,
        peer_property_count,
        median_peer_ghg_intensity,
        ghg_gap_pct,
        ghg_gap_rank
    from {{ ref('int_assessment_ghg_by_floor_area_2024') }}

)

select
    property_id,
    building_type,
    gross_floor_area_sqft,
    floor_area_band,
    ghg_emissions_intensity,
    peer_property_count,
    median_peer_ghg_intensity,
    ghg_gap_pct,
    ghg_gap_rank
from assessment_ghg_by_floor_area
order by ghg_gap_rank, property_id
