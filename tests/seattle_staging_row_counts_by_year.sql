{% set source_tables = ['building_energy', 'peer_benchmarks'] %}

with counts_by_year as (

    {% for table in source_tables %}

        select
            '{{ table }}' as source_table,
            try_cast(datayear as integer) as reporting_year,
            count(*) as row_count
        from {{ source('seattle', table) }}
        group by try_cast(datayear as integer)

        union all

        select
            '{{ table }}' as source_table,
            reporting_year,
            count(*) as row_count
        from {{ ref('staging__stg_seattle_' ~ table) }}
        group by reporting_year

        {% if not loop.last %}union all{% endif %}

    {% endfor %}

)

select
    source_table,
    reporting_year,
    min(row_count) as smallest_row_count,
    max(row_count) as largest_row_count
from counts_by_year
group by source_table, reporting_year
having count(*) <> 2 or min(row_count) <> max(row_count)
