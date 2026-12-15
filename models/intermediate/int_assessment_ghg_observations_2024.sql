with building_energy as (

    select
        property_id,
        reporting_year,
        building_type,
        gross_floor_area_sqft,
        ghg_emissions_intensity
    from {{ ref('stg_seattle__building_energy') }}

)

select
    property_id,
    building_type,
    gross_floor_area_sqft,
    ghg_emissions_intensity,
    case
        when gross_floor_area_sqft <= 0 then null
        when gross_floor_area_sqft < 25000 then 'Under 25,000'
        when gross_floor_area_sqft < 50000 then '25,000 to under 50,000'
        when gross_floor_area_sqft < 100000 then '50,000 to under 100,000'
        when isfinite(gross_floor_area_sqft) then '100,000 and above'
    end as floor_area_band
from building_energy
where
    reporting_year = 2024
    and isfinite(ghg_emissions_intensity)
    and ghg_emissions_intensity >= 0
