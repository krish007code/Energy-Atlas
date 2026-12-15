with source_counts as (

    select
        try_cast(datayear as integer) as reporting_year,
        count(*) as row_count
    from {{ source('seattle', 'building_energy') }}
    group by try_cast(datayear as integer)

),

staging_counts as (

    select
        reporting_year,
        count(*) as row_count
    from {{ ref('stg_seattle__building_energy') }}
    group by reporting_year

)

select
    source_counts.row_count as source_row_count,
    staging_counts.row_count as staging_row_count,
    coalesce(source_counts.reporting_year, staging_counts.reporting_year)
        as reporting_year
from source_counts
full outer join staging_counts
    on
        source_counts.reporting_year
        is not distinct from staging_counts.reporting_year
where source_counts.row_count is distinct from staging_counts.row_count
