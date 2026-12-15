with multifamily_retrofit_outreach as (

    select
        building_type,
        neighborhood,
        outreach_score
    from {{ ref('int_multifamily_retrofit_outreach_2024') }}

),

cohorts as (

    select
        neighborhood,
        building_type,
        count(*) as comparable_properties,
        count(outreach_score) as qualifying_properties,
        100.0 * count(outreach_score) / count(*) as qualifying_share_pct,
        median(outreach_score) as median_outreach_score
    from multifamily_retrofit_outreach
    group by neighborhood, building_type
    having count(outreach_score) > 0

)

select
    neighborhood,
    building_type,
    comparable_properties,
    qualifying_properties,
    qualifying_share_pct,
    median_outreach_score,
    dense_rank() over (
        order by qualifying_properties desc, median_outreach_score desc
    ) as outreach_priority_rank
from cohorts
order by outreach_priority_rank, neighborhood, building_type
