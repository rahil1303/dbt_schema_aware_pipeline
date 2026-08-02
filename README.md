# dbt_schema_aware_pipeline

A config-driven dbt package that enforces data quality contracts on **measured and scored datasets** — any dataset where columns have known valid ranges and expected properties.

Define your schema contract once in YAML. The package handles the rest.

---

## What it does

Most dbt projects scatter data quality logic across dozens of hand-written test blocks. This package takes a different approach: you declare what your data *should* look like in a single config block, and the package generates and enforces the appropriate quality tests automatically.

It ships with:
- **Generic tests** — `in_range`, `completeness_above`, `no_sudden_spikes`
- **Adapter dispatch** — works on both Postgres and Snowflake out of the box
- **A reference implementation** — a full Spotify pipeline showing the package in action

---

## Who it's for

Any dbt project working with datasets that have bounded numeric columns:

| Domain | Example columns |
|---|---|
| Music / Media | energy, danceability, tempo, valence |
| Health / Fitness | heart rate, BMI, VO2 max |
| Finance | credit score, risk rating, volatility |
| IoT / Sensors | temperature, humidity, pressure |
| Survey data | Likert scale responses, NPS scores |

---

## Installation

Add to your `packages.yml`:

```yaml
packages:
  - git: "https://github.com/rahil1303/dbt_schema_aware_pipeline.git"
    revision: main
```

Then run:

```bash
dbt deps
```

---

## Usage

### 1. Declare your schema contract

In your `dbt_project.yml`, define the bounds for each column you want to validate:

```yaml
vars:
  dbt_schema_aware_pipeline:
    contracts:
      stg_tracks:
        energy:
          type: bounded_float
          min: 0.0
          max: 1.0
        tempo:
          type: bounded_float
          min: 50.0
          max: 250.0
        track_name:
          type: identifier
          max_length: 500
```

### 2. Apply tests in your schema.yml

```yaml
models:
  - name: stg_tracks
    columns:
      - name: energy
        tests:
          - dbt_schema_aware_pipeline.in_range:
              arguments:
                min_value: 0.0
                max_value: 1.0
      - name: popularity
        tests:
          - dbt_schema_aware_pipeline.completeness_above:
              arguments:
                threshold: 0.99
```

### 3. Run

```bash
dbt test
```

---

## Generic tests

### `in_range`
Fails for any row where the column value falls outside `[min_value, max_value]`.

```yaml
- dbt_schema_aware_pipeline.in_range:
    arguments:
      min_value: 0.0
      max_value: 1.0
```

### `completeness_above`
Fails if the percentage of non-null values drops below `threshold`.

```yaml
- dbt_schema_aware_pipeline.completeness_above:
    arguments:
      threshold: 0.95  # 95% of rows must be non-null
```

### `no_sudden_spikes`
Fails if any value is more than `spike_factor` times the previous value in the partition. Useful for detecting anomalies in time-series data.

```yaml
- dbt_schema_aware_pipeline.no_sudden_spikes:
    arguments:
      partition_by: artist_id
      order_by: snapshot_date
      spike_factor: 2.0
```

---

## Adapter support

The package uses dbt's adapter dispatch pattern, so all macros work on both Postgres and Snowflake with no changes required.

| Macro | Postgres | Snowflake |
|---|---|---|
| `safe_cast_to_float` | `cast(x as double precision)` | `try_cast(x as float)` |
| `current_timestamp_fn` | `now() at time zone 'utc'` | `convert_timezone('UTC', current_timestamp())` |
| `percentile_value` | `percentile_cont` | `percentile_cont` |

---

## Reference implementation: Spotify pipeline

The `integration_tests/spotify_pipeline/` folder contains a full working pipeline built on the [Spotify Tracks Dataset](https://www.kaggle.com/datasets/maharshipandya/-spotify-tracks-dataset), demonstrating the package on 114,000 tracks across 114 genres.

### Pipeline architecture

```
raw_tracks (seed)
    └── stg_tracks (view)
            └── int_tracks_enriched (view)
                    ├── mart_audio_feature_summary (table)
                    └── mart_top_artists (table)
```

![Lineage DAG](docs/lineage.png)

### What it answers
- What do tracks in each mood quadrant (Happy/Energetic, Sad/Melancholic, etc.) actually sound like?
- Which artists have the highest average popularity?
- How do audio features distribute across genres?

### Running it locally

**Prerequisites:** Python 3.8+, Postgres, dbt-core, dbt-postgres

```bash
# 1. Install dependencies
pip install dbt-core dbt-postgres

# 2. Download the Spotify dataset from Kaggle and place it at:
#    integration_tests/spotify_pipeline/seeds/raw_tracks.csv

# 3. Set your Postgres credentials
export POSTGRES_USER=your_username

# 4. From integration_tests/spotify_pipeline/
dbt deps
dbt seed --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
```

### Test results

```
Done. PASS=10 WARN=0 ERROR=0 SKIP=0 NO-OP=0 TOTAL=10
```

---

## Project structure

```
dbt_schema_aware_pipeline/
├── macros/
│   ├── adapters/
│   │   ├── default.sql        # works on both Postgres and Snowflake
│   │   ├── postgres.sql       # Postgres-specific overrides
│   │   └── snowflake.sql      # Snowflake-specific overrides
│   └── quality/
│       └── generate_contract_tests.sql
├── tests/
│   └── generic/
│       ├── in_range.sql
│       ├── completeness_above.sql
│       └── no_sudden_spikes.sql
├── integration_tests/
│   └── spotify_pipeline/      # reference implementation
└── dbt_project.yml
```

---

## Contributing

Issues and PRs welcome. If you're working with a dataset type not covered by the current tests, open an issue describing your use case.
