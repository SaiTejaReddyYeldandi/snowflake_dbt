# Wholesale Supply & Sales Analytics — Snowflake + dbt

An end-to-end analytics engineering project: raw operational data in **Snowflake**
is transformed by **dbt** into a tested, documented dimensional model and a set of
KPI marts, ready for **Power BI**. Built to demonstrate the full modern-data-stack
workflow — modelling, testing, automation and governance — not just a single query.

> **Source data:** Snowflake's built-in `TPC-H` sample dataset (scale factor 1) —
> a wholesale parts supplier with ~6 million order lines. Using built-in sample
> data means zero ingestion setup, so the focus stays on Snowflake + dbt.

---

## What this project demonstrates (mapped to the role)

| Job requirement | Where it lives in this project |
|---|---|
| Design & maintain **automated data pipelines** | dbt DAG + `incremental` models + **GitHub Actions CI** (`.github/workflows/dbt_ci.yml`) |
| **Data quality, validation, cleansing** | Generic tests (`unique`, `not_null`, `relationships`, `accepted_values`, `accepted_range`) + a **singular test** (`tests/`) |
| **Data modelling** | Layered staging → intermediate → marts + a **dimensional model** (facts & dims) |
| **Produce recurring KPIs** | `fct_daily_revenue`, `agg_revenue_by_region` (vs target), `customer_segmentation` |
| **Advanced analysis & storytelling** | RFM customer segmentation (`customer_segmentation.sql`) |
| **Data management / history** | **SCD Type 2 snapshot** (`snapshots/suppliers_snapshot.sql`) |
| **Governance & lineage** | `dbt docs` (descriptions on every model) + **exposures** declaring the BI layer |
| **Reporting & visualisation** | Power BI connected to the marts (see *Power BI* section) |
| **Snowflake / dbt / SQL / Power BI** | the entire stack |

---

## Architecture

```mermaid
flowchart LR
    subgraph SF["Snowflake — SNOWFLAKE_SAMPLE_DATA.TPCH_SF1 (sources)"]
        SRC[(customer / orders / lineitem / part / supplier / nation / region)]
    end

    subgraph STG["staging  (views)"]
        S1[stg_tpch__*  — clean + rename, 1:1 with source]
    end

    subgraph INT["intermediate  (views)"]
        I1[int_line_items__enriched]
        I2[int_orders__enriched]
    end

    subgraph CORE["marts / core  (tables)"]
        D1[dim_customers]
        D2[dim_parts]
        D3[dim_suppliers]
        D4[dim_dates]
        F1[[fct_line_items — incremental]]
        F2[[fct_orders — incremental]]
    end

    subgraph BIZ["marts / finance + marketing  (tables)"]
        K1[fct_daily_revenue]
        K2[agg_revenue_by_region]
        K3[customer_segmentation]
    end

    SEED[/region_targets seed/] --> K2
    SRC --> S1 --> I1 --> F1 --> F2
    S1 --> I2 --> F1
    S1 --> D1 & D2 & D3 & D4
    F1 --> K1 & K2
    F2 --> K3
    D1 --> K3
    K1 & K2 & K3 --> PBI[(Power BI dashboard)]
```

**Why these layers?** Staging gives every source table one clean, renamed model.
Intermediate is where joins and business logic happen. Marts are the
analyst-facing tables — facts (measures, e.g. revenue) and dimensions (context,
e.g. customer/region). KPI marts pre-aggregate the answers a dashboard needs.

---

## Tech stack

- **Snowflake** — cloud data warehouse (free 30-day trial, ~$400 credit).
- **dbt Core** — open-source transformation framework (SQL + Jinja), run from the CLI.
- **dbt_utils** — community macro package (surrogate keys, date spine, extra tests).
- **Power BI Desktop** — the reporting layer (Windows).
- **GitHub Actions** — CI that builds + tests on every push.

---

## Project structure

```
snowflake-dbt-analytics/
├── dbt_project.yml          # project config: paths, materialisations, schemas
├── packages.yml             # dbt_utils dependency
├── profiles.yml.example     # connection template (real one lives in ~/.dbt/)
├── requirements.txt         # pip install dbt-snowflake
├── setup/snowflake_setup.sql# one-time Snowflake role/warehouse/db/grants
├── seeds/                   # region_targets.csv (business reference data in git)
├── models/
│   ├── staging/tpch/        # stg_* models + _sources.yml + tests
│   ├── intermediate/        # int_* models (joins / logic)
│   └── marts/
│       ├── core/            # dims + incremental facts
│       ├── finance/         # revenue KPIs
│       └── marketing/       # RFM segmentation
├── snapshots/               # SCD2 supplier history
├── macros/                  # net_amount(), custom schema naming
├── tests/                   # singular test (custom business rule)
├── analyses/                # ad-hoc compiled queries (not materialised)
└── .github/workflows/       # dbt CI
```

---

## Setup runbook (do this in order)

### 1. Create a Snowflake trial account
Sign up at <https://signup.snowflake.com/>. Pick any cloud/region (e.g. AWS
eu-west-1 Ireland) and the **Standard** edition. Verify your email and log in to
**Snowsight** (the web UI).

> Get your **account identifier** from the bottom-left account menu →
> *Account* → copy *Account Identifier* (looks like `ORGNAME-ACCOUNTNAME`).
> That is the value for `SNOWFLAKE_ACCOUNT`.

### 2. Run the Snowflake setup script
In Snowsight, open a new SQL Worksheet, paste the contents of
`setup/snowflake_setup.sql`, and **Run All**. The last query should return
~6,001,215 rows — that confirms the role can read the sample data.

> If `SNOWFLAKE_SAMPLE_DATA` doesn't exist: in Snowsight go to *Data → Databases
> → Get Data / Marketplace* and add the **Sample Data** share (it's free), then
> re-run the grant line.

### 3. Install dbt locally
```bash
# from the project folder
python -m venv .venv
.venv\Scripts\activate          # Windows
# source .venv/bin/activate     # macOS / Linux / Git Bash
pip install -r requirements.txt
dbt --version                    # confirm dbt-core + snowflake adapter
```

### 4. Configure the connection
```bash
mkdir %USERPROFILE%\.dbt         # Windows  (mkdir -p ~/.dbt on mac/linux)
copy profiles.yml.example %USERPROFILE%\.dbt\profiles.yml
```
Then set your credentials as environment variables (so they never touch git).
Copy `.env.example` to `.env`, fill it in, and load it:
```bash
# Git Bash / macOS / Linux
source .env
# Windows PowerShell:  $env:SNOWFLAKE_ACCOUNT="..."  (repeat per variable)
```

### 5. Test the connection, then build everything
```bash
dbt debug          # should report "All checks passed!"
dbt deps           # download dbt_utils
dbt seed           # load region_targets.csv into Snowflake
dbt run            # build all models (staging -> marts)
dbt test           # run all data-quality tests
dbt snapshot       # build the SCD2 supplier snapshot
dbt docs generate  # build documentation + lineage
dbt docs serve     # open the docs site in your browser
```
Or do the lot in one go: **`dbt build`** runs seeds, models, snapshots and tests
in dependency order (and stops a model's downstream if its tests fail).

---

## dbt command cheat sheet

| Command | What it does |
|---|---|
| `dbt debug` | Validate the connection + config |
| `dbt deps` | Install packages from `packages.yml` |
| `dbt seed` | Load CSVs in `seeds/` into the warehouse |
| `dbt run` | Build models (views/tables) |
| `dbt test` | Run all tests |
| `dbt build` | seed + run + snapshot + test, in DAG order |
| `dbt snapshot` | Capture SCD2 history |
| `dbt run -s fct_line_items+` | Build a model **and everything downstream** |
| `dbt run -s staging` | Build just one folder/layer |
| `dbt run --full-refresh` | Rebuild incremental models from scratch |
| `dbt docs generate && dbt docs serve` | Build + view docs and lineage |

---

## KPIs / marts delivered

- **`fct_daily_revenue`** — orders, units, net revenue, discount, average order value per day.
- **`agg_revenue_by_region`** — net revenue per region vs a seeded target, with attainment %.
- **`customer_segmentation`** — RFM quintile scores → segments (*Champions, Loyal, New / Promising, At Risk, Needs Attention*).
- **`fct_line_items`** / **`fct_orders`** — the granular and order-level facts everything else is built from.

---

## Data quality & testing

Tests are declared in the `_*.yml` files and as standalone SQL in `tests/`.
`dbt test` turns each into a query that must return **zero rows**:

- **Generic tests**: `unique`, `not_null`, `relationships` (referential integrity
  across the DAG), `accepted_values` (e.g. order status ∈ {O, F, P}),
  `dbt_utils.accepted_range` (quantity > 0).
- **Singular test** (`tests/assert_no_negative_revenue.sql`): a bespoke business
  rule — net revenue can never be negative.

This is the project's answer to *"monitor, analyse and audit data, including data
quality, validation and cleansing"*.

---

## Power BI (the reporting layer)

> Day 1 builds the trustworthy data foundation. Power BI sits on top — fine to do
> in a focused second session.

1. Open **Power BI Desktop** → *Get Data* → **Snowflake**.
2. Server = `<your_account>.snowflakecomputing.com`, Warehouse = `TRANSFORMING`.
3. Sign in, then pick `ANALYTICS.MARTS` tables and `ANALYTICS.SEEDS`. Prefer
   **Import** mode for this size; mention you'd use **DirectQuery** for very large
   or near-real-time data.
4. In *Model view*, relate `fct_line_items` to `dim_customers`, `dim_parts`,
   `dim_suppliers` and `dim_dates` (star schema). Mark `dim_dates` as a date table.

**Suggested report pages**
- *Executive*: revenue trend line (from `fct_daily_revenue`), KPI cards (total net
  revenue, AOV, order count).
- *Regional*: map / bar of revenue vs target + attainment % (`agg_revenue_by_region`).
- *Customers*: segment breakdown and value (`customer_segmentation`).

Once published, paste the report URL into the `executive_sales_dashboard` exposure
in `models/marts/_exposures.yml` so it shows in dbt lineage.

---

## CI/CD

`.github/workflows/dbt_ci.yml` runs `dbt build` against Snowflake on every push/PR
to `main`. Add `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PASSWORD` under
*GitHub → Settings → Secrets and variables → Actions*. This is the "automation"
requirement made concrete: nobody can merge a change that breaks the build or a test.

---

## dbt concepts in this repo (and what to say about each)

| Concept | File | One-liner for the interview |
|---|---|---|
| Sources + lineage | `_tpch__sources.yml` | "I declare raw tables as sources so dbt tracks lineage from raw to report." |
| Staging pattern | `models/staging/` | "One cleaned model per source, no logic — a stable interface to raw data." |
| Surrogate keys | `stg_tpch__line_items.sql` | "Built a single-column key so I can test grain uniqueness." |
| Macros (DRY) | `macros/net_amount.sql` | "Revenue is defined once; change it there and everything updates." |
| Incremental models | `fct_line_items.sql` | "After the first load, only new orders are processed — cheaper, faster pipelines." |
| Snapshots (SCD2) | `snapshots/` | "Captures history when source records change in place." |
| Seeds | `seeds/` | "Small business-owned reference data, version-controlled." |
| Generic + singular tests | `_*.yml`, `tests/` | "Referential integrity + bespoke rules enforced on every run." |
| Exposures | `_exposures.yml` | "Declares the Power BI report as a downstream dependency for impact analysis." |
| CI | `.github/workflows/` | "Every change is built and tested automatically before merge." |

---

## Notes / things worth knowing

- **Incremental on static data:** TPC-H never changes, so `fct_line_items` loads
  everything on the first run and 0 rows after. To *see* the incremental logic
  work, `INSERT` a fake recent order in Snowflake, re-run, and watch only that row
  process — or `dbt run --full-refresh` to rebuild.
- **dbt 1.11 deprecation:** newer dbt prefers nesting generic-test arguments under
  an `arguments:` key. I kept the inline form because it also runs on dbt 1.9–1.10;
  it builds fine and only prints a cosmetic warning. (Good to be able to explain.)
- **Snowflake costs:** the warehouse auto-suspends after 60s; the whole project
  costs pennies of trial credit.

---

## Possible next steps

- Add **dbt unit tests** for the RFM scoring logic.
- Add `dbt source freshness` once a source has a load timestamp.
- Schedule production runs (dbt Cloud, Airflow, or "dbt Projects on Snowflake").
- Add a semantic layer / metrics definitions.
