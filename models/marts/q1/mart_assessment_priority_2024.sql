with assessment_priority_factors as (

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
        is_eligible
    from {{ ref('int_assessment_priority_factors_2024') }}

),

percentiles as (

    select
        property_id,
        100 * percent_rank() over (
            order by abs(peer_eui_gap_pct)
        ) as peer_eui_score,
        100 * percent_rank() over (
            order by greatest(annual_eui_change, 0)
        ) as annual_eui_score,
        100 * percent_rank() over (
            order by abs(type_ghg_gap_pct)
        ) as type_ghg_score,
        100 * percent_rank() over (
            order by abs(area_ghg_gap_pct)
        ) as area_ghg_score
    from assessment_priority_factors
    where is_eligible

),

signals as (

    select
        *,
        (type_ghg_score + area_ghg_score) / 2 as ghg_score
    from percentiles

),

scores as (

    select
        *,
        (peer_eui_score + annual_eui_score + ghg_score) / 3 as priority_score,
        (peer_eui_score + 2 * annual_eui_score + ghg_score) / 4
            as double_increase_score,
        case greatest(peer_eui_score, annual_eui_score, ghg_score)
            when peer_eui_score then 'Peer EUI gap'
            when annual_eui_score then 'Annual EUI increase'
            else 'GHG peer gaps'
        end as strongest_signal
    from signals

),

ranked as (

    select
        *,
        row_number() over (
            order by priority_score desc, property_id asc
        ) as priority_rank,
        row_number() over (
            order by double_increase_score desc, property_id asc
        ) as double_increase_rank
    from scores

)

select
    factors.property_id,
    factors.building_type,
    factors.neighborhood,
    factors.eui_2024,
    factors.eui_2023,
    factors.seattle_median_eui,
    factors.ghg_emissions_intensity,
    factors.type_median_ghgi,
    factors.area_median_ghgi,
    factors.peer_eui_gap_pct,
    factors.annual_eui_change,
    factors.type_ghg_gap_pct,
    factors.area_ghg_gap_pct,
    factors.is_eligible,
    ranked.peer_eui_score,
    ranked.annual_eui_score,
    ranked.type_ghg_score,
    ranked.area_ghg_score,
    ranked.ghg_score,
    ranked.priority_score,
    ranked.double_increase_score,
    ranked.strongest_signal,
    ranked.priority_rank,
    ranked.double_increase_rank
from assessment_priority_factors as factors
left join ranked
    on factors.property_id = ranked.property_id
order by ranked.priority_rank nulls last, factors.property_id
