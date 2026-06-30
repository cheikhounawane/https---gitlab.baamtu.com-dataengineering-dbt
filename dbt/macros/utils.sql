-- ============================================================
-- macros/utils.sql — Macros utilitaires du projet
-- ============================================================

-- Génération de surrogate key
{% macro surrogate_key(field_list) %}
    md5(
        concat_ws('|',
            {% for field in field_list %}
                coalesce(cast({{ field }} as varchar), '__null__')
                {% if not loop.last %}, {% endif %}
            {% endfor %}
        )
    )
{% endmacro %}


-- Date add compatible PostgreSQL
{% macro dateadd_macro(datepart, interval_val, date_expr) %}
    ({{ date_expr }} + interval '{{ interval_val }} {{ datepart }}')
{% endmacro %}


-- Pivot dynamique sur des valeurs
{% macro pivot_sum(column, values, metric='1') %}
    {% for val in values %}
        sum(case when {{ column }} = '{{ val }}' then {{ metric }} else 0 end)
            as {{ val | replace(' ', '_') | replace('-', '_') | lower }}
        {% if not loop.last %},{% endif %}
    {% endfor %}
{% endmacro %}


-- Catégorisation de montant
{% macro amount_bucket(column) %}
    case
        when {{ column }} < 50   then '0-50'
        when {{ column }} < 100  then '50-100'
        when {{ column }} < 250  then '100-250'
        when {{ column }} < 500  then '250-500'
        when {{ column }} < 1000 then '500-1000'
        else '1000+'
    end
{% endmacro %}


-- Log avec niveau
{% macro log_info(message) %}
    {{ log('[INFO] ' ~ message, info=True) }}
{% endmacro %}


-- Générer le nom du schéma selon l'environnement
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif target.name == 'prod' -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
