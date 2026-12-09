with expected_types as (

    select
        source_building_type,
        benchmark_building_type
    from (
        values
            ('Multifamily LR (1-4)', 'Low-Rise Multifamily'),
            ('Multifamily MR (5-9)', 'Mid-Rise Multifamily'),
            ('Multifamily HR (10+)', 'High-Rise Multifamily')
    ) as expected (source_building_type, benchmark_building_type)

),

crosswalk as (

    select * from {{ ref('seattle_multifamily_peer_map') }}

)

select expected_types.source_building_type
from expected_types
left join crosswalk
    on expected_types.source_building_type = crosswalk.source_building_type
group by
    expected_types.source_building_type, expected_types.benchmark_building_type
having
    count(crosswalk.source_building_type) <> 1
    or count(*) filter (
        where crosswalk.benchmark_building_type
        = expected_types.benchmark_building_type
    ) <> 1
