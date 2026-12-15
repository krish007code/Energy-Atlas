with assessment_ghg_observations as (

    select
        property_id,
        building_type,
        gross_floor_area_sqft,
        floor_area_band,
        ghg_emissions_intensity
    from {{ ref('int_assessment_ghg_observations_2024') }}

),

peer_comparison as (

    select
        property_id,
        building_type,
        gross_floor_area_sqft,
        floor_area_band,
        ghg_emissions_intensity,
        count(*) over (partition by floor_area_band) as peer_property_count,
        median(ghg_emissions_intensity) over (
            partition by floor_area_band
        ) as median_peer_ghg_intensity
    from assessment_ghg_observations
    where floor_area_band is not null

),

peer_gaps as (

    select
        property_id,
        building_type,
        gross_floor_area_sqft,
        floor_area_band,
        ghg_emissions_intensity,
        peer_property_count,
        median_peer_ghg_intensity,
        100.0 * abs(ghg_emissions_intensity - median_peer_ghg_intensity)
        / nullif(median_peer_ghg_intensity, 0) as ghg_gap_pct
    from peer_comparison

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
    dense_rank() over (order by ghg_gap_pct desc) as ghg_gap_rank
from peer_gaps
where ghg_gap_pct is not null
