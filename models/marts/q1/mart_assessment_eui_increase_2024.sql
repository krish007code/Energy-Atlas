with assessment_eui_increase as (

    select
        property_id,
        eui_2023,
        eui_2024,
        eui_increase,
        eui_increase_pct,
        eui_increase_rank
    from {{ ref('int_assessment_eui_increase_2024') }}

)

select
    property_id,
    eui_2023,
    eui_2024,
    eui_increase,
    eui_increase_pct,
    eui_increase_rank
from assessment_eui_increase
order by eui_increase_rank, property_id
