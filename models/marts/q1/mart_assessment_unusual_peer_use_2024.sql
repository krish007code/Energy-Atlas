with assessment_peer_gap as (

    select
        property_id,
        peer_category,
        building_eui,
        seattle_median_eui,
        peer_gap_pct,
        peer_gap_rank
    from {{ ref('int_assessment_peer_gap_2024') }}

)

select
    property_id,
    peer_category,
    building_eui,
    seattle_median_eui,
    peer_gap_pct,
    peer_gap_rank
from assessment_peer_gap
where peer_gap_pct is not null
order by peer_gap_rank, property_id
