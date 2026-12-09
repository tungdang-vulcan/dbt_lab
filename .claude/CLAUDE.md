# dbt_lab

A learning lab that follows the "Complete dbt Bootcamp: Zero to Hero" course (Airbnb dataset),
ported from Snowflake to a local DuckDB. The course materials are in
`../complete-dbt-bootcamp-zero-to-hero/`. Use them as a reference only; this repo does not include them.

## Layout

- `pyproject.toml` / `uv.lock`: Python env (dbt-core, dbt-duckdb), managed with `uv`; venv at `.venv/`
- `dbt_airbnb/`: the dbt project (dbt name `dbt_lab`, profile `dbt_lab`)
  - `profiles.yml`: project-local profile; targets `dev` (default) and `prod` both write to `airbnb.duckdb`
  - `models/sources.yml`: source `airbnb` -> schema `raw` (`raw_listings`, `raw_hosts`, `raw_reviews`)
  - `macros/load_raw_airbnb.sql`: loads the raw CSVs from `data/raw/` into the `raw` schema

## Running dbt

Always run from `dbt_airbnb/`, so dbt picks up the local `profiles.yml`:

```sh
cd dbt_airbnb
uv run dbt debug
uv run dbt run-operation load_raw_airbnb   # (re)load raw tables
uv run dbt build                           # run + test
uv run dbt run --target prod
```

## Conventions

- Snowflake SQL from the course must be translated to DuckDB SQL.
- `*.duckdb`, `data/`, `target/`, `logs/` and `.user.yml` are gitignored. Never commit them.
- Git commits: no `Co-Authored-By` trailer.
