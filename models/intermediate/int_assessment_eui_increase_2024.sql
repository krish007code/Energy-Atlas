with assessment_eui_change as (

    select
        property_id,
        eui_2023,
        eui_2024,
        annual_eui_change as eui_increase
    from {{ ref('int_assessment_eui_change_2024') }}
    where annual_eui_change > 0

),

ranked_increases as (

    select
        property_id,
        eui_2023,
        eui_2024,
        eui_increase,
        100.0 * eui_increase / nullif(eui_2023, 0) as eui_increase_pct,
        dense_rank() over (order by eui_increase desc) as eui_increase_rank
    from assessment_eui_change

)

select * from ranked_increases
