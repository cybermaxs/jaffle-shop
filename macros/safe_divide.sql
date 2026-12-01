{% macro safe_divide(numerator, denominator, precision=2) %}
    case
        when {{ denominator }} = 0 then null
        else round({{ numerator }} / {{ denominator }}, {{ precision }})
    end
{% endmacro %}
