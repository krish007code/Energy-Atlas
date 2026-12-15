with building_energy as (

    select
        property_id,
        reporting_year,
        weather_normalized_site_eui_kbtu_per_sqft
    from {{ ref('stg_seattle__building_energy') }}
    where reporting_year in (2023, 2024)

),

paired_readings as (

    select
        current_year.property_id,
        previous_year.weather_normalized_site_eui_kbtu_per_sqft as eui_2023,
        current_year.weather_normalized_site_eui_kbtu_per_sqft as eui_2024
    from building_energy as current_year
    left join building_energy as previous_year
        on
            current_year.property_id = previous_year.property_id
            and previous_year.reporting_year = 2023
    where current_year.reporting_year = 2024

),

eui_change as (

    select
        property_id,
        eui_2023,
        eui_2024,
        eui_2024 - eui_2023 as annual_eui_change,
        coalesce(
            isfinite(eui_2023) and eui_2023 > 0
            and isfinite(eui_2024) and eui_2024 > 0,
            false
        ) as has_valid_eui_pair
    from paired_readings

)

select * from eui_change
