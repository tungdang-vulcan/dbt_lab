{#
  Load the Airbnb raw tables into the `raw` schema of the target DuckDB database.
  DuckDB equivalent of the Snowflake `COPY INTO` script in the course resources.

  Download the CSVs first (paths are relative to the directory you run dbt from):
    mkdir -p data/raw
    for f in hosts listings reviews; do
      curl -sSfo data/raw/$f.csv https://dbt-datasets.s3.amazonaws.com/$f.csv
    done

  Then:
    dbt run-operation load_raw_airbnb
    dbt run-operation load_raw_airbnb --args '{data_dir: "https://dbt-datasets.s3.amazonaws.com"}'

  Column types mirror the Snowflake DDL: string -> VARCHAR, datetime -> TIMESTAMP.
  Re-running drops and recreates the raw tables (CREATE OR REPLACE).
#}
{% macro load_raw_airbnb(data_dir='data/raw', schema='raw') %}

  {% set tables = {
    'raw_listings': {
      'file': 'listings.csv',
      'columns': {
        'id': 'INTEGER',
        'listing_url': 'VARCHAR',
        'name': 'VARCHAR',
        'room_type': 'VARCHAR',
        'minimum_nights': 'INTEGER',
        'host_id': 'INTEGER',
        'price': 'VARCHAR',
        'created_at': 'TIMESTAMP',
        'updated_at': 'TIMESTAMP',
      },
    },
    'raw_reviews': {
      'file': 'reviews.csv',
      'columns': {
        'listing_id': 'INTEGER',
        'date': 'TIMESTAMP',
        'reviewer_name': 'VARCHAR',
        'comments': 'VARCHAR',
        'sentiment': 'VARCHAR',
      },
    },
    'raw_hosts': {
      'file': 'hosts.csv',
      'columns': {
        'id': 'INTEGER',
        'name': 'VARCHAR',
        'is_superhost': 'VARCHAR',
        'created_at': 'TIMESTAMP',
        'updated_at': 'TIMESTAMP',
      },
    },
  } %}

  {% do run_query('CREATE SCHEMA IF NOT EXISTS ' ~ schema) %}

  {% for table_name, spec in tables.items() %}
    {% set columns_struct %}
      { {%- for col, dtype in spec.columns.items() -%}
        '{{ col }}': '{{ dtype }}'{{ ', ' if not loop.last }}
      {%- endfor -%} }
    {% endset %}

    {% set load_sql %}
      CREATE OR REPLACE TABLE {{ schema }}.{{ table_name }} AS
      SELECT *
      FROM read_csv(
        '{{ data_dir }}/{{ spec.file }}',
        header = true,
        delim = ',',
        quote = '"',
        escape = '"',
        columns = {{ columns_struct | trim }}
      )
    {% endset %}

    {% do run_query(load_sql) %}
    {% set row_count = run_query('SELECT count(*) FROM ' ~ schema ~ '.' ~ table_name).columns[0].values()[0] %}
    {{ log('Loaded ' ~ target.database ~ '.' ~ schema ~ '.' ~ table_name ~ ': ' ~ row_count ~ ' rows', info=True) }}
  {% endfor %}

{% endmacro %}
