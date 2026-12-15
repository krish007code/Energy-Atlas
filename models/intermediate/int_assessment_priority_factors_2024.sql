with building_energy as (

    select
        property_id,
        building_type,
        neighborhood
    from {{ ref('stg_seattle__building_energy') }}
    where reporting_year = 2024

),

assessment_eui_change as (

    select
        property_id,
        eui_2023,
        eui_2024,
        annual_eui_change,
        has_valid_eui_pair
    from {{ ref('int_assessment_eui_change_2024') }}

),

assessment_peer_gap as (

    select
        property_id,
        seattle_median_eui
    from {{ ref('int_assessment_peer_gap_2024') }}

),

assessment_ghg_by_building_type as (

    select
        property_id,
        ghg_emissions_intensity,
        median_peer_ghg_intensity
    from {{ ref('int_assessment_ghg_by_building_type_2024') }}

),

assessment_ghg_by_floor_area as (

    select
        property_id,
        median_peer_ghg_intensity
    from {{ ref('int_assessment_ghg_by_floor_area_2024') }}

),

properties as (

    select
        current_year.property_id,
        current_year.building_type,
        current_year.neighborhood,
        eui.eui_2024,
        eui.eui_2023,
        peer.seattle_median_eui,
        ghg_type.ghg_emissions_intensity,
        ghg_type.median_peer_ghg_intensity as type_median_ghgi,
        ghg_area.median_peer_ghg_intensity as area_median_ghgi,
        case when eui.has_valid_eui_pair then eui.annual_eui_change end
            as annual_eui_change
    from building_energy as current_year
    left join assessment_eui_change as eui
        on current_year.property_id = eui.property_id
    left join assessment_peer_gap as peer
        on current_year.property_id = peer.property_id
    left join assessment_ghg_by_building_type as ghg_type
        on current_year.property_id = ghg_type.property_id
    left join assessment_ghg_by_floor_area as ghg_area
        on current_year.property_id = ghg_area.property_id

),

gaps as (

    select
        property_id,
        building_type,
        neighborhood,
        eui_2024,
        eui_2023,
        seattle_median_eui,
        ghg_emissions_intensity,
        type_median_ghgi,
        area_median_ghgi,
        annual_eui_change,
        case
            when isfinite(eui_2024) and eui_2024 > 0 and seattle_median_eui > 0
                then
                    100.0 * (eui_2024 - seattle_median_eui) / seattle_median_eui
        end as peer_eui_gap_pct,
        100.0 * (ghg_emissions_intensity - type_median_ghgi)
        / nullif(type_median_ghgi, 0) as type_ghg_gap_pct,
        100.0 * (ghg_emissions_intensity - area_median_ghgi)
        / nullif(area_median_ghgi, 0) as area_ghg_gap_pct
    from properties

),

eligibility as (

    select
        property_id,
        building_type,
        neighborhood,
        eui_2024,
        eui_2023,
        seattle_median_eui,
        ghg_emissions_intensity,
        type_median_ghgi,
        area_median_ghgi,
        peer_eui_gap_pct,
        annual_eui_change,
        type_ghg_gap_pct,
        area_ghg_gap_pct,
        (
            peer_eui_gap_pct is not null and annual_eui_change is not null
            and type_ghg_gap_pct is not null and area_ghg_gap_pct is not null
        ) as is_eligible
    from gaps

)

select * from eligibility
