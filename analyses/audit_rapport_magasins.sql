{#
    le modèle dbt produit-il exactement la table du
    script legacy ? Lancez d'abord le script legacy dans Snowsight, puis :

        dbt compile --select audit_rapport_magasins

    et exécutez le SQL compilé (target/compiled/…), ou :

        dbt show --select audit_rapport_magasins

    Attendu : une seule ligne, in_a = true et in_b = true, 100 % des lignes.
    Toute autre ligne : des enregistrements diffèrent — à expliquer.
#}

{% set legacy %}
    select * from {{ target.database }}.{{ target.schema }}.legacy_rapport_magasins
{% endset %}

{% set refactored %}
    select * from {{ ref('rapport_magasins_mensuel') }}
{% endset %}

{{ audit_helper.compare_queries(
    a_query=legacy,
    b_query=refactored) }}
