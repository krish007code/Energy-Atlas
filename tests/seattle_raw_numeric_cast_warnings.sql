{{ config(severity='warn') }}

{% set numeric_fields = {
    'building_energy': {
        'datayear': 'integer',
        'yearbuilt': 'integer',
        'numberoffloors': 'integer',
        'energystarscore': 'integer',
        'propertygfatotal': 'double',
        'siteeui_kbtu_sf': 'double',
        'siteeuiwn_kbtu_sf': 'double',
        'siteenergyuse_kbtu': 'double',
        'totalghgemissions': 'double',
        'ghgemissionsintensity': 'double'
    },
    'peer_benchmarks': {
        'datayear': 'integer',
        'buildings': 'integer',
        'median_eui_wn': 'double'
    }
} %}

{% for table, fields in numeric_fields.items() %}
    {% set last_table = loop.last %}
    {% for field, data_type in fields.items() %}

        select
            '{{ table }}' as source_table,
            '{{ field }}' as field_name,
            {{ field }} as raw_value
        from {{ source('seattle', table) }}
        where
            nullif(trim({{ field }}), '') is not null
            and try_cast({{ field }} as {{ data_type }}) is null

        {% if not (last_table and loop.last) %}union all{% endif %}
    {% endfor %}
{% endfor %}
