with source as (

    select * from {{ source('seattle', 'peer_benchmarks') }}

),

renamed as (

    select
        try_cast(datayear as integer) as reporting_year,
        trim(buildingtype) as building_type,
        try_cast(buildings as integer) as benchmark_property_count,
        try_cast(
            median_eui_wn as double
        ) as median_weather_normalized_site_eui_kbtu_per_sqft
    from source

)

select * from renamed
