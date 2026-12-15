{{ config(severity='warn') }}

with building_energy as (

    select * from {{ ref('stg_seattle__building_energy') }}

)

select
    property_id,
    reporting_year,
    'positive_site_eui_with_zero_annual_energy' as issue
from building_energy
where site_eui_kbtu_per_sqft > 0 and annual_site_energy_kbtu = 0

union all

select
    property_id,
    reporting_year,
    'unexpected_compliance_status_and_issue' as issue
from building_energy
where
    (
        compliance_status = 'Not Compliant'
        and (compliance_issue is null or compliance_issue in ('', 'No Issue'))
    )
    or (
        compliance_status = 'Compliant'
        and nullif(compliance_issue, '') is not null
        and compliance_issue <> 'No Issue'
    )
