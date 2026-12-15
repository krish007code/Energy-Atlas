with source as (

    select * from {{ source('seattle', 'building_energy') }}

),

renamed as (

    select
        trim(osebuildingid) as property_id,
        try_cast(datayear as integer) as reporting_year,
        trim(buildingtype) as building_type,
        case
            when lower(trim(epapropertytype)) in ('', 'na', 'n/a') then null
            else trim(epapropertytype)
        end as epa_property_type,
        trim(neighborhood) as neighborhood,
        try_cast(yearbuilt as integer) as year_built,
        try_cast(numberoffloors as integer) as floor_count,
        try_cast(propertygfatotal as double) as gross_floor_area_sqft,
        nullif(try_cast(energystarscore as integer), 0) as energy_star_score,
        try_cast(siteeui_kbtu_sf as double) as site_eui_kbtu_per_sqft,
        try_cast(
            siteeuiwn_kbtu_sf as double
        ) as weather_normalized_site_eui_kbtu_per_sqft,
        try_cast(siteenergyuse_kbtu as double) as annual_site_energy_kbtu,
        try_cast(totalghgemissions as double) as total_ghg_emissions,
        try_cast(ghgemissionsintensity as double) as ghg_emissions_intensity,
        case
            when lower(trim(compliancestatus)) = 'exempt' then 'Exempt'
            else trim(compliancestatus)
        end as compliance_status,
        trim(complianceissue) as compliance_issue
    from source

)

select * from renamed
