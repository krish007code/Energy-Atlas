with assessment_ghg_by_building_type as (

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
    from {{ ref('int_assessment_ghg_by_building_type_2024') }}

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
from assessment_ghg_by_building_type
order by ghg_gap_rank, property_id
