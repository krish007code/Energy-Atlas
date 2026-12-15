with assessment_ghg_by_building_type as (

    select
        property_id,
        building_type,
        ghg_emissions_intensity,
        median_peer_ghg_intensity,
        ghg_gap_pct
    from {{ ref('int_assessment_ghg_by_building_type_2024') }}

),

assessment_peer_gap as (

    select
        property_id,
        building_eui,
        seattle_median_eui
    from {{ ref('int_assessment_peer_gap_2024') }}

),

multifamily_peer_map as (

    select source_building_type
    from {{ ref('seattle_multifamily_peer_map') }}

),

building_energy as (

    select
        property_id,
        reporting_year,
        building_type,
        neighborhood,
        ghg_emissions_intensity
    from {{ ref('stg_seattle__building_energy') }}

),

comparisons as (

    select
        ghg.property_id,
        ghg.building_type,
        buildings.neighborhood,
        100.0 * (ghg.ghg_emissions_intensity - ghg.median_peer_ghg_intensity)
        / ghg.median_peer_ghg_intensity as ghg_gap_pct,
        100.0 * (eui.building_eui - eui.seattle_median_eui)
        / eui.seattle_median_eui as eui_gap_pct
    from assessment_ghg_by_building_type as ghg
    inner join assessment_peer_gap as eui
        on ghg.property_id = eui.property_id
    inner join multifamily_peer_map as multifamily
        on ghg.building_type = multifamily.source_building_type
    inner join building_energy as buildings
        on ghg.property_id = buildings.property_id
    where
        buildings.reporting_year = 2024
        and nullif(buildings.neighborhood, '') is not null
        and ghg.median_peer_ghg_intensity > 0
        and isfinite(eui.building_eui) and eui.building_eui > 0
        and isfinite(eui.seattle_median_eui) and eui.seattle_median_eui > 0

),

scored as (

    select
        property_id,
        building_type,
        neighborhood,
        ghg_gap_pct,
        eui_gap_pct,
        case
            when ghg_gap_pct > 0 and eui_gap_pct < 0
                then (ghg_gap_pct - eui_gap_pct) / 2.0
        end as outreach_score
    from comparisons

)

select
    property_id,
    building_type,
    neighborhood,
    ghg_gap_pct,
    eui_gap_pct,
    outreach_score,
    case
        when outreach_score is not null
            then dense_rank() over (order by outreach_score desc nulls last)
    end as property_rank
from scored
